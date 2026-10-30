"""One persistent model per child process. JSON lines are the private control channel."""
import json
import os
from pathlib import Path
import socket
import subprocess
import sys
import time
import urllib.request


def emit(message):
    print(json.dumps(message, ensure_ascii=False), flush=True)


def request(base, path, payload=None, timeout=30):
    data = None if payload is None else json.dumps(payload).encode("utf-8")
    req = urllib.request.Request(base + path, data=data,
                                 headers={"Content-Type": "application/json"})
    # Never use proxy environment variables for the loopback inference connection.
    with urllib.request.build_opener(urllib.request.ProxyHandler({})).open(req, timeout=timeout) as response:
        return json.load(response)


def main():
    config = json.loads(sys.stdin.readline())
    backend = config["backend"]
    started = time.perf_counter()
    server = None
    log = None
    try:
        runtime = {}
        if backend == "ct2":
            import ctranslate2
            import transformers
            from transformers import MarianTokenizer
            device, compute = config["device"], config["compute_type"]
            supported = sorted(ctranslate2.get_supported_compute_types(device, 0))
            if compute not in supported:
                raise ValueError(f"Requested compute type {compute} unsupported: {supported}")
            tokenizer = MarianTokenizer.from_pretrained(config["tokenizer"], local_files_only=True)
            translator = ctranslate2.Translator(
                config["model"], device=device, compute_type=compute,
                inter_threads=1, intra_threads=config["threads"], max_queued_batches=1)
            runtime = {"ctranslate2": ctranslate2.__version__, "transformers": transformers.__version__,
                       "supported_compute_types": supported, "actual_compute_type": translator.compute_type,
                       "device": translator.device}
        elif backend == "llama":
            from jinja2.sandbox import ImmutableSandboxedEnvironment
            environment = ImmutableSandboxedEnvironment(trim_blocks=True, lstrip_blocks=True)
            def reject(message):
                raise ValueError(message)
            environment.globals["raise_exception"] = reject
            template = environment.from_string(Path(config["template"]).read_text(encoding="utf-8"))
            with socket.socket() as sock:
                sock.bind(("127.0.0.1", 0))
                port = sock.getsockname()[1]
            base = f"http://127.0.0.1:{port}"
            argv = [config["llama_server"], "--model", config["model"], "--host", "127.0.0.1",
                    "--port", str(port), "--n-gpu-layers", str(config["gpu_layers"]),
                    "--ctx-size", "2048", "--batch-size", "128", "--ubatch-size", "128",
                    "--parallel", "1", "--threads", str(config["threads"])]
            # Server chat templating is bypassed: canonical Jinja is rendered here and
            # passed as token IDs to native /completion. No OpenAI schema conversion.
            log = Path(config["server_log"]).open("x", encoding="utf-8")
            server = subprocess.Popen(argv, stdout=log, stderr=log)
            while True:
                if server.poll() is not None:
                    raise RuntimeError(f"llama-server exited {server.returncode}; see server.log")
                try:
                    request(base, "/health", timeout=1)
                    break
                except (OSError, ValueError):
                    time.sleep(.2)
            runtime = {"argv": argv, "props": request(base, "/props")}
        elif backend != "smoke":
            raise ValueError("Unknown backend")
        emit({"event": "ready", "model_load_ms": (time.perf_counter()-started)*1000,
              "runtime": runtime})
        for line in sys.stdin:
            row = json.loads(line)
            begin = time.perf_counter()
            if backend == "smoke":
                output = {"raw_output": "[SMOKE ONLY: no translation model]", "output_tokens": None,
                          "generation_tokens_per_second": None, "truncated": False}
            elif backend == "ct2":
                tokens = tokenizer.convert_ids_to_tokens(tokenizer.encode(row["source"]))
                result = translator.translate_batch([tokens], beam_size=1, max_decoding_length=128)[0]
                target = result.hypotheses[0]
                output = {"raw_output": tokenizer.decode(tokenizer.convert_tokens_to_ids(target), skip_special_tokens=True),
                          "output_tokens": len(target), "generation_tokens_per_second": None,
                          "truncated": len(target) >= 128}
            else:
                source, target = row["direction"].split("-")
                messages = [{"role": "user", "content": [{"type": "text", "source_lang_code": source,
                            "target_lang_code": target, "text": row["source"]}]}]
                prompt = template.render(messages=messages, bos_token="<bos>", eos_token="<eos>",
                                         add_generation_prompt=True)
                if not prompt.startswith("<bos>") or not prompt.rstrip().endswith("<start_of_turn>model"):
                    raise ValueError("Unexpected canonical template output; stop for compatibility review")
                tokens = request(base, "/tokenize", {"content": prompt, "add_special": False,
                                                    "parse_special": True})["tokens"]
                response = request(base, "/completion", {"prompt": tokens, "n_predict": 128,
                    "temperature": 0, "seed": 42, "cache_prompt": False, "stream": False,
                    "stop": ["<end_of_turn>", "<eos>"]}, timeout=config["request_timeout"])
                output = {"raw_output": response["content"], "output_tokens": response.get("tokens_predicted"),
                          "generation_tokens_per_second": response.get("timings", {}).get("predicted_per_second"),
                          "truncated": response.get("truncated", False) or response.get("stop_type") == "limit",
                          "prompt": prompt, "native_response": response}
            output.update(event="translation", elapsed_ms=(time.perf_counter()-begin)*1000)
            emit(output)
    except Exception as exc:
        emit({"event": "error", "error_type": type(exc).__name__, "error": str(exc)})
        sys.exit(1)
    finally:
        if server is not None and server.poll() is None:
            server.terminate()
            try:
                server.wait(timeout=5)
            except subprocess.TimeoutExpired:
                server.kill()
                server.wait(timeout=5)
        if log:
            log.close()


if __name__ == "__main__":
    os.environ["HF_HUB_OFFLINE"] = "1"
    os.environ["TRANSFORMERS_OFFLINE"] = "1"
    main()
