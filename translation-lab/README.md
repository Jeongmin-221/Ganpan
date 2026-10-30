# 자체 번역 서버 Phase 1 실험 도구

**현재 홈서버 실측은 NOT RUN.** 이 폴더는 Flutter 실행 코드와 독립적이다. 진단·벤치마크·변환 감시 외에 앱 통합이나 서비스 배포를 하지 않는다. 저장소를 복제하지 말고, 서버의 기존 체크아웃에서 실행하거나 이 폴더와 원본 `flutter_app/test/fixtures/d13_travel_cases.json`만 동일한 상대 경로로 전달한다. 다른 경로의 원본 코퍼스는 `--fixture`로 지정한다.

## 1. 서버에서 진단만 먼저 실행

현재 작업 PC를 홈서버라고 표시하면 안 된다. 아래 명령은 **사용자가 실제 홈서버에서** 실행한다. Python 3.10 이상을 권장하며 진단 자체는 표준 라이브러리만 쓴다. 출력 파일은 덮어쓰지 않는다.

```text
python translation-lab/diagnose.py --scope home-server --output translation-lab/results/hardware.json
```

CPU 모델·물리 코어·논리 스레드, OS, RAM 여유, 실행 위치 디스크, NVIDIA 모델·VRAM·드라이버·사용률, `nvcc`, Docker 클라이언트/데몬, CMake, Python을 기록한다. 프로그램이 없거나 권한이 부족하면 `UNAVAILABLE`을 남긴다. `nvidia-smi`의 CUDA Version은 드라이버가 지원하는 최대 버전 표시이며 **CUDA 라이브러리 설치/추론 성공의 증거가 아니다**. 진단은 설정·드라이버·서비스를 바꾸지 않는다. 원격 접속이나 네트워크 탐색도 하지 않는다.

## 2. 격리된 최소 실행 환경

기존 환경 대신 이 폴더의 venv를 사용한다. 모델·로그·venv는 이 폴더의 `.gitignore`에 포함되어 있다. 아래 두 셸 중 하나를 사용한다.

Linux:

```bash
python3 -m venv translation-lab/.venv
source translation-lab/.venv/bin/activate
python -m pip install -r translation-lab/requirements-benchmark.txt
```

Windows PowerShell:

```powershell
python -m venv translation-lab/.venv
# activate 스크립트 정책을 바꾸지 않고 실행 경로를 지정할 수도 있다.
$benchPython = (Resolve-Path 'translation-lab/.venv/Scripts/python.exe').Path
& $benchPython -m pip install -r translation-lab/requirements-benchmark.txt
```

이후 예시의 `python`은 해당 venv의 Python이다. PowerShell에서 활성화하지 않았다면 `python` 자리를 `& $benchPython`으로 바꾼다. 서버 진단 결과가 충분한 여유 메모리·디스크와 호환성을 보일 때만 아래 모델 준비를 진행한다. 전체 실험 폴더에 **최소 8 GiB 여유 권장**(보장값 아님), 별도 pip 캐시/전환 산출물 공간도 확인한다. 선택한 모델을 하나씩 준비하고 실행·해제한다.

## 3. 다운로드 계획과 출처

`model_catalog.json`에 2026-10-30 확인한 원본/변환본 revision, 가중치 크기·SHA-256을 보존했다. 계획 도구는 공개 메타데이터 JSON만 조회한다. 번역 문장이나 토큰은 외부로 보내지 않는다.

```text
python translation-lab/plan_download.py --candidate llama --destination translation-lab/models --output translation-lab/results/download-plan-llama.json
python translation-lab/plan_download.py --candidate en-ko --destination translation-lab/models --output translation-lab/results/download-plan-en-ko.json
python translation-lab/plan_download.py --candidate ko-en --destination translation-lab/models --output translation-lab/results/download-plan-ko-en.json
```

출력의 `space_check`와 실제 파일 목록을 확인한다. 중단 상태면 다운로드하지 않는다. 계획의 2 GiB 여유분은 PyTorch 설치 전체를 보장하지 않는다. 원본 4B FP16/BF16 체크포인트, 12B/27B, 다른 양자화 여러 개, 이미지용 mmproj, 중복 PyTorch/TF 가중치는 받지 않는다. 여기서는 텍스트 번역만 시험한다.

다운로드 도구가 없다면 **호환성이 확인된 서버 venv에서만** 설치한다. HF 이용 조건 동의·인증은 사용자가 자신의 계정으로 수행하며 토큰을 파일/명령 인자/커밋에 넣지 않는다.

```text
python -m pip install huggingface-hub==0.36.2
```

### TranslateGemma 4B

[공식 모델](https://huggingface.co/google/translategemma-4b-it)의 [Gemma 조건](https://ai.google.dev/gemma/terms)을 검토하고 gated 접근을 허용받은 다음, **먼저 공식 템플릿을 받아야 한다**. 이 단계가 실패하면 GGUF 다운로드/실행을 중단한다. 아래는 서버에서 조건 충족 후 실행할 명령이며, 이번 작업에서는 실행하지 않았다.

```text
hf download google/translategemma-4b-it chat_template.jinja --revision 10042cb0e6e7fdce748996a71dc3dc432a4e0c89 --local-dir translation-lab/models/translategemma-official
hf download mradermacher/translategemma-4b-it-GGUF translategemma-4b-it.Q4_K_M.gguf README.md --revision d37868f759d2f817a43d28dd80cf9f982ffa62fd --local-dir translation-lab/models/translategemma-q4
```

Q4_K_M은 커뮤니티 변환본이며 Google 원본 가중치와 구분한다. 가중치 크기는 2,489,909,760 bytes(약 2.32 GiB)이며 전체 VRAM 요구량이 아니다. KV 캐시·연산 버퍼·화면 사용량이 추가된다.

llama.cpp는 공식 배포/소스만 사용하고 `llama-server --version`과 CUDA 빌드 정보를 보관한다. 검토한 소스 revision은 `e0f142d5ddc1461ce721644d92af33db23545105`; 이 revision의 서버/템플릿 코드를 읽었으며 로컬 컴파일·추론은 NOT RUN이다. 기존에 CUDA 개발 환경이 있는 경우 해당 소스의 `GGML_CUDA=ON`, CUDA 아키텍처/드라이버 호환성을 검토하여 별도 빌드 디렉터리에 구성할 수 있다. **CUDA/드라이버가 없으면 설치·교체하지 말고 CPU만 시험**한다. 구형 바이너리에 TranslateGemma 호환성을 추정하지 않는다. [템플릿 파서 수정](https://github.com/ggml-org/llama.cpp/pull/30096)은 2026-10-07 병합됐다.

실제 바이너리 버전을 확인하고 다음 명령의 `ACTUAL_LLAMA_BUILD`를 실제 값으로 바꾼다. `--hardware-compatibility-reviewed`는 진단과 빌드 전제 조건을 사람이 검토했다는 기록이다. 추론 성공을 선언하는 옵션이 아니다.

```text
python translation-lab/seal_manifest.py --backend llama --model translation-lab/models/translategemma-q4/translategemma-4b-it.Q4_K_M.gguf --template translation-lab/models/translategemma-official/chat_template.jinja --runtime-build ACTUAL_LLAMA_BUILD --hardware-report translation-lab/results/hardware.json --license-reviewed --hardware-compatibility-reviewed --output translation-lab/models/llama-manifest.json
```

벤치마크는 원본 파일 SHA, 공식 템플릿 SHA와 GGUF `tokenizer.chat_template`의 **바이트 단위 일치**를 확인한다. 누락/차이는 실행 전에 중단하고 별도로 검토한다. 무조건 일반 Gemma 채팅 프롬프트로 바꾸지 않는다. 공식 템플릿은 사용자 content의 한 항목에 `type`, `source_lang_code`, `target_lang_code`, `text`를 요구한다. 워커는 매 요청마다 해당 템플릿을 Jinja로 렌더링하고 `/tokenize`에 `add_special=false`, `parse_special=true`를 사용한 뒤 정수 토큰 배열을 `/completion`으로 보낸다. 이는 BOS 중복과 채팅 API의 커스텀 언어 필드 손실을 피하기 위한 구성이다. **이 실제 런타임 경로는 아직 검증되지 않았다.** 원본과 템플릿이 다르면 강제로 진행하지 않는다.

### OPUS-MT 두 방향

다음은 서버에서 진단/라이선스 검토 후 실행한다. EN→KO는 [CC BY 4.0 모델](https://huggingface.co/Helsinki-NLP/opus-mt-tc-big-en-ko), KO→EN은 [Apache 2.0 모델](https://huggingface.co/Helsinki-NLP/opus-mt-ko-en)이다. 두 방향은 서로 다른 가중치다.

```text
hf download Helsinki-NLP/opus-mt-tc-big-en-ko --revision ae8606b7b29a495f31ce679cee2007f536a3a5ce --include model.safetensors "*.json" "*.spm" README.md "LICENSE*" --local-dir translation-lab/models/opus-en-ko-source
hf download Helsinki-NLP/opus-mt-ko-en --revision e42d1f41b66194e6d10512f8a27bebc1f4f5097e --include pytorch_model.bin "*.json" "*.spm" README.md "LICENSE*" --local-dir translation-lab/models/opus-ko-en-source
python -m pip install -r translation-lab/requirements-ct2.txt
```

CT2변환에는 PyTorch가 추가로 필요하다. 기존 서버 Python을 건드리지 말고, OS/Python에 맞는 **공식 CPU wheel**과 패키지 용량을 먼저 확인한 뒤 venv에만 설치한다. 이 폴더에서는 PyTorch 버전·설치 성공을 검증하지 않았다. 구형 `.bin` 원본을 로드하는 KO→EN은 Transformers 보안 제약을 충족하는 PyTorch(2.6 이상)를 사용한다. CUDA PyTorch는 이 변환에 필요하지 않다. 변환은 아래 감시 도구 안에서 하나씩 실행한다.

PowerShell에서 venv를 활성화하지 않은 경우 아래 `ct2-transformers-converter` 자리를 `translation-lab/.venv/Scripts/ct2-transformers-converter.exe`의 실제 전체 경로로 바꾼다. 공백을 포함한 경로는 따옴표로 감싼다. 전역 환경의 변환기를 대신 사용하지 않는다.

```text
python translation-lab/guard_command.py --output translation-lab/results/convert-en-ko -- ct2-transformers-converter --model translation-lab/models/opus-en-ko-source --output_dir translation-lab/models/opus-en-ko-int8 --quantization int8
python translation-lab/guard_command.py --output translation-lab/results/convert-ko-en -- ct2-transformers-converter --model translation-lab/models/opus-ko-en-source --output_dir translation-lab/models/opus-ko-en-int8 --quantization int8
```

변환/로컬 tokenizer에서 실패하면 중단하고 로그를 남긴다. 이 모델 카드의 다국어 태그 관련 상용구는 빈 항목을 포함한다. 임의의 `>>ko<<`를 추가하지 않으며, 체크포인트 tokenizer/config와 실제 변환·번역 결과로 확인해야 한다. `pip freeze`와 변환 버전을 `ACTUAL_CT2_CONVERSION_BUILD` 대신 기록한다.

```text
python translation-lab/seal_manifest.py --backend ct2 --direction en-ko --model translation-lab/models/opus-en-ko-int8 --tokenizer translation-lab/models/opus-en-ko-source --runtime-build ACTUAL_CT2_CONVERSION_BUILD --hardware-report translation-lab/results/hardware.json --license-reviewed --hardware-compatibility-reviewed --output translation-lab/models/opus-en-ko-manifest.json
python translation-lab/seal_manifest.py --backend ct2 --direction ko-en --model translation-lab/models/opus-ko-en-int8 --tokenizer translation-lab/models/opus-ko-en-source --runtime-build ACTUAL_CT2_CONVERSION_BUILD --hardware-report translation-lab/results/hardware.json --license-reviewed --hardware-compatibility-reviewed --output translation-lab/models/opus-ko-en-manifest.json
```

## 4. 단일 요청으로 비교

아래 명령도 이번 작업에서 **NOT RUN**이다. `LLAMA_SERVER_PATH`는 실제 로컬 실행 파일 경로로 바꾼다. 새 결과 디렉터리를 사용한다. 기본 반복은 3회(11문장일 때 33요청)이며 순차 실행한다. CPU 물리 코어 수/다른 작업을 확인하고 `--threads`를 정한다(기본 최대 4). `Ctrl+C`는 이번 도구가 만든 자식 프로세스만 종료한다.

```text
python translation-lab/benchmark.py --backend llama --model translation-lab/models/translategemma-q4/translategemma-4b-it.Q4_K_M.gguf --template translation-lab/models/translategemma-official/chat_template.jinja --manifest translation-lab/models/llama-manifest.json --llama-server LLAMA_SERVER_PATH --gpu-layers 0 --output translation-lab/results/llama-cpu
```

같은 명령에서 `--gpu-layers 0`을 **8 → 16 → 24 → 99**로 하나씩 변경하고 출력 디렉터리도 각각 바꾼다. 이는 계획일 뿐 전부 실행하라는 부하 테스트가 아니다. 각 실행이 끝나고 RAM/VRAM이 돌아온 것을 확인한 뒤 다음을 실행한다. 99는 가능한 전체 오프로드 요청이며 **실제로 전체가 올라갔다는 뜻이 아니다**. `summary.json`의 `offload_log_evidence`와 `server.log`에서 실제 층 수/버퍼를 확인한다. OOM·지연·감시 중단이 있으면 더 높은 층 수를 시도하지 않는다. 지원하지 않는 바이너리라면 해당 모드를 `UNSUPPORTED`로 기록한다. CPU+GPU 혼합이 더 빠르다는 전제는 두지 않는다.

```text
python translation-lab/benchmark.py --backend ct2 --direction en-ko --model translation-lab/models/opus-en-ko-int8 --tokenizer translation-lab/models/opus-en-ko-source --manifest translation-lab/models/opus-en-ko-manifest.json --device cpu --compute-type int8 --output translation-lab/results/opus-en-ko-cpu
python translation-lab/benchmark.py --backend ct2 --direction ko-en --model translation-lab/models/opus-ko-en-int8 --tokenizer translation-lab/models/opus-ko-en-source --manifest translation-lab/models/opus-ko-en-manifest.json --device cpu --compute-type int8 --output translation-lab/results/opus-ko-en-cpu
```

CUDA 12 계열의 **기존** cuBLAS 등과 드라이버 호환성이 확인됐을 때만 CT2 GPU를 별도 시험한다. 동일 명령에서 `--device cuda --compute-type int8_float32`를 사용하고 출력 경로를 새로 정한다. 런타임의 `get_supported_compute_types`가 요청 타입을 지원하지 않으면 중단한다. 자동 precision fallback을 성공으로 보고하지 말고 `actual_compute_type`도 대조한다. cuDNN은 CT2 일반 텍스트 Marian에 무조건 필요한 의존성으로 설치하지 않는다. CTranslate2에는 이 도구에서 지원하는 CPU/GPU 레이어 혼합 모드가 없다. CPU INT8과 GPU 모드만 비교한다.

기본 중단 기준: 프로세스 트리 RSS 8 GiB 초과, 시스템 가용 RAM 2 GiB 미만, GPU 실행 중 VRAM 여유 256 MiB 미만, 요청 30초 초과, 초기화 180초 초과, 실행 오류/출력 잘림. **감시 간격 사이의 순간 할당을 막는 OS hard cap은 아니다.** 심각한 시스템 지연이 보이면 즉시 Ctrl+C로 중단한다. 감시 오류로 GPU 사용량을 읽지 못해도 GPU 실험을 중단한다. GPU 표본은 장치 0 전체(기존 화면/다른 프로세스 포함)이며 프로세스별 VRAM으로 해석하지 않는다.

## 5. 산출물과 수동 의미 검토

- `summary.json`: 실제 버전/출처, 설정, 초기화·첫 완성 응답·전체/첫 요청 제외 평균·p50·p95, 방향별 집계, 표본 최대 RAM/장치 VRAM, CPU/GPU 사용률, 오류.
- `translations.jsonl`: ID, 원문, 방향, 의미 기준, 실제 원출력, 반복 번호, 워커 지연·왕복 지연, 출력 토큰 수, llama native 응답/렌더링 프롬프트. 통계는 왕복 지연을 기준으로 한다.
- `resources.jsonl`: RAM/CPU 약 250 ms, GPU 약 1초 간격 표본. 측정 오버헤드가 왕복 지연에 포함된다.
- `server.log`, `worker.stderr.log`: 오프로드·버퍼·호환성·실패 원인. 실패 전 결과도 flush하여 남긴다.

모델 로딩은 런타임 import부터 ready까지이며 체크섬 검사는 포함하지 않는다. llama-server 기본 warmup이 포함될 수 있고 OS 페이지 캐시를 비우지 않으므로 완전한 cold-boot 수치가 아니다. 첫 번역은 ready 후 첫 요청의 **전체 완성 응답 시간**, TTFT는 NOT RUN이다. llama 출력 토큰/초는 native generation 지표다. CT2는 출력 토큰 수를 남기되 순수 생성 토큰/초는 측정하지 않는다. 두 모델의 토크나이저 속도를 같은 단위 품질 지표로 비교하지 않는다. 3초 달성 건수는 품질 합격 건수가 아니다. 특히 KO→EN은 D13-I 한 문장뿐이며 반복 3회의 p95로 일반화할 수 없다.

각 **실제 출력**에 `human_verdict`와 `human_notes`를 별도 검토본에 기록한다. 포장 의미, 명의/물리적 위치, 계산서/법안/지폐, Kim/Park/서울역, 수량, 정중함, 자연스러움을 확인한다. 번역 대신 설명하거나 요청에 답변하면 실패다. 빈 출력·원문 그대로 반복·출력 잘림도 검토하며 자동 PASS는 없다. 기존 ML Kit 자료는 [D13 조사](../docs/D13_TRANSLATION_STABILIZATION_2026-10-29.md)의 과거 실측과 대조하며 이번 서버 실측으로 섞지 않는다.

## 6. 도구만 최소 검증

```text
python -m unittest discover -s translation-lab -p test_tools.py -v
python translation-lab/benchmark.py --backend smoke --repeats 1 --output translation-lab/results/smoke
```

`smoke`는 모델·번역·포트를 사용하지 않고 명확한 가짜 표식만 반환한다. 도구 검증 성공을 번역 품질/서버 성능 PASS로 해석하지 않는다. 실제 모델 경로와 Linux 경로는 아직 NOT RUN이다. 동시 처리·장시간 발열/안정성·여러 사용자 대기열도 NOT RUN이며, 이번 실험으로 처리 가능한 동시 사용자 수를 선언하지 않는다.
