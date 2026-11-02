package com.traversation.traversation_model_lab

import android.app.Activity
import android.app.ActivityManager
import android.content.Intent
import android.content.IntentFilter
import android.content.Context
import android.content.ContextWrapper
import android.content.ServiceConnection
import android.os.BatteryManager
import android.os.Build
import android.os.Bundle
import android.os.Debug
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.os.StatFs
import android.speech.tts.TextToSpeech
import android.speech.tts.UtteranceProgressListener
import android.view.WindowManager
import android.media.MediaPlayer
import android.media.AudioAttributes
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.RandomAccessFile
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.security.MessageDigest
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private class BindingContext(base: Context) : ContextWrapper(base) {
        var boundPackage: String? = null
        override fun bindService(intent: Intent, connection: ServiceConnection, flags: Int): Boolean {
            val accepted = super.bindService(intent, connection, flags)
            if (accepted) boundPackage = intent.component?.packageName ?: intent.`package`
            return accepted
        }
    }
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (BuildConfig.DEBUG) window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
    }
    private val handler = Handler(Looper.getMainLooper())
    private val io = Executors.newSingleThreadExecutor()
    private val root get() = File(filesDir, "model-lab").apply { mkdirs() }
    private val bergamot by lazy { BergamotWebView(this) }
    private var speech: TextToSpeech? = null
    private var requestedEngine: String? = null
    private var speechReady = false
    private var successfulSpeechRuns = 0
    private var lastSpeechVoice: String? = null
    private var epoch = 0
    private var initialization: MethodChannel.Result? = null
    private var utterance: SpeechRun? = null
    private var exportResult: MethodChannel.Result? = null
    private var exportFile: File? = null
    private var player: MediaPlayer? = null
    private var playbackResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "traversation/model_lab")
            .setMethodCallHandler { call, result ->
                if (!BuildConfig.DEBUG) {
                    result.error("DEBUG_ONLY", "Model Lab is disabled outside debug builds.", null)
                } else {
                    try { dispatch(call, result) }
                    catch (error: Exception) { result.error("LAB_ERROR", error.message, null) }
                }
            }
    }

    private fun dispatch(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "storage" -> {
                val am = getSystemService(ACTIVITY_SERVICE) as ActivityManager
                val memory = ActivityManager.MemoryInfo().also { am.getMemoryInfo(it) }
                result.success(mapOf("directory" to root.canonicalPath,
                    "freeBytes" to StatFs(root.path).availableBytes,
                    "device" to mapOf("model" to Build.MODEL, "manufacturer" to Build.MANUFACTURER,
                        "android" to Build.VERSION.RELEASE, "sdk" to Build.VERSION.SDK_INT,
                        "abis" to Build.SUPPORTED_ABIS.toList(), "totalRamBytes" to memory.totalMem,
                        "soc" to if (Build.VERSION.SDK_INT >= 31) Build.SOC_MODEL else null,
                        "labVersion" to BuildConfig.VERSION_NAME, "labVersionCode" to BuildConfig.VERSION_CODE)))
            }
            "snapshot" -> result.success(snapshot())
            "mozillaLoad" -> {
                val direction = call.argument<String>("direction")!!
                require(direction == "en-ko" || direction == "ko-en")
                bergamot.load(File(root,"bundles/mozilla"), call.argument<String>("manifest")!!, direction, result)
            }
            "mozillaTranslate" -> bergamot.translate(call.argument<String>("text")!!, result)
            "mozillaUnload" -> { bergamot.unload(); result.success(mapOf("released" to true)) }
            "inspectWav" -> {
                val source = privateAudio(call.argument<String>("path")!!)
                io.execute {
                    try {val data = wavInfo(source);handler.post {result.success(data)}}
                    catch(failure: Exception) {handler.post {result.error("WAV_INVALID",failure.message,null)}}
                }
            }
            "playWav" -> playWav(privateAudio(call.argument<String>("path")!!),result)
            "engines" -> {
                val services = packageManager.queryIntentServices(
                    Intent(TextToSpeech.Engine.INTENT_ACTION_TTS_SERVICE), 0)
                result.success(mapOf("engines" to services.map {
                    val pkg = it.serviceInfo.packageName
                    val info = packageManager.getPackageInfo(pkg, 0)
                    mapOf("package" to pkg, "label" to it.loadLabel(packageManager).toString(),
                        "version" to info.versionName)
                }.distinctBy { it["package"] }))
            }
            "voices" -> prepareSpeech(call.argument<String>("engine")!!, result)
            "speak", "synthesize" -> startSpeech(call, result)
            "stop" -> { stopSpeech(); result.success(mapOf("stopped" to true)) }
            "releaseSpeech" -> {
                stopSpeech(); speech?.shutdown(); speech = null; speechReady = false
                requestedEngine = null; result.success(mapOf("released" to true))
            }
            "export" -> export(call, result)
            else -> result.notImplemented()
        }
    }

    private fun snapshot(): Map<String, Any?> {
        val info = Debug.MemoryInfo().also { Debug.getMemoryInfo(it) }
        val battery = registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
        val temperature = battery?.getIntExtra(BatteryManager.EXTRA_TEMPERATURE, -1) ?: -1
        val power = getSystemService(POWER_SERVICE) as PowerManager
        val connectivity = getSystemService(CONNECTIVITY_SERVICE) as ConnectivityManager
        val network = connectivity.activeNetwork
        val capabilities = connectivity.getNetworkCapabilities(network)
        return mapOf("appPssKiB" to info.totalPss, "nativePssKiB" to info.nativePss,
            "activeNetworkPresent" to (network != null),
            "networkValidated" to capabilities?.hasCapability(NetworkCapabilities.NET_CAPABILITY_VALIDATED),
            "batteryTemperatureC" to if (temperature >= 0) temperature / 10.0 else null,
            "thermalStatus" to if (Build.VERSION.SDK_INT >= 29) power.currentThermalStatus else null,
            "powerSave" to power.isPowerSaveMode,
            "freeStorageBytes" to StatFs(root.path).availableBytes,
            "scope" to "app-process-only; system TTS process excluded")
    }

    private fun privateAudio(path: String): File {
        val source = File(path).canonicalFile
        require(source.path.startsWith(File(root,"audio").canonicalPath+File.separator) && source.extension=="wav" && source.isFile)
        return source
    }
    private fun stopAudio() {
        val previous=player;player=null
        val pending=playbackResult;playbackResult=null
        previous?.release();pending?.error("CANCELLED","Audio playback stopped",null)
    }
    private fun playWav(source: File, result: MethodChannel.Result) {
        stopAudio();val started=System.nanoTime()
        val media=MediaPlayer();player=media;playbackResult=result
        media.setAudioAttributes(AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_MEDIA)
            .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH).build())
        media.setDataSource(source.path)
        media.setOnPreparedListener {if(player === it) it.start()}
        media.setOnCompletionListener { completed ->
            if(player === completed) {
                playbackResult?.success(mapOf("playbackMs" to (System.nanoTime()-started)/1e6))
                playbackResult=null;player=null;completed.release()
            }
        }
        media.setOnErrorListener {failed,what,extra ->
            if(player === failed) {
                playbackResult?.error("AUDIO_PLAY_FAILED","MediaPlayer $what/$extra",null)
                playbackResult=null;player=null;failed.release()
            }
            true
        }
        media.prepareAsync()
    }

    private fun prepareSpeech(engine: String, result: MethodChannel.Result) {
        if (utterance != null || initialization != null) {
            result.error("BUSY", "Stop the current speech operation first.", null); return
        }
        val installed = packageManager.queryIntentServices(
            Intent(TextToSpeech.Engine.INTENT_ACTION_TTS_SERVICE).setPackage(engine), 0)
        if (installed.isEmpty()) {
            result.error("NOT_INSTALLED", "Requested TTS engine is not installed.", null); return
        }
        speech?.shutdown()
        speechReady = false
        requestedEngine = engine
        successfulSpeechRuns = 0; lastSpeechVoice = null
        initialization = result
        val ticket = ++epoch
        val started = System.nanoTime()
        val bindingContext = BindingContext(this)
        speech = TextToSpeech(bindingContext, { status -> handler.post {
            if (ticket != epoch) return@post
            val pending = initialization ?: return@post
            initialization = null
            if (status != TextToSpeech.SUCCESS) {
                speech?.shutdown(); speech = null
                pending.error("TTS_INIT", "Requested engine could not initialize.", null)
            } else if (bindingContext.boundPackage != engine && !(
                engine == "com.google.android.tts" && speech!!.defaultEngine == engine &&
                speech!!.voices.orEmpty().any { it.name.startsWith("ko-kr-x-") }
            )) {
                val actual = bindingContext.boundPackage
                speech?.shutdown(); speech = null; speechReady = false
                pending.error("ENGINE_FALLBACK", "Cannot confirm the requested engine $engine (observed bindService package: $actual). No voice will be labelled as the requested engine.",
                    mapOf("requestedEngine" to engine, "boundEngine" to actual))
            } else {
                speechReady = true
                speech!!.setOnUtteranceProgressListener(listener)
                val voices = speech!!.voices.orEmpty().filter { it.locale.language == "ko" }
                    .sortedBy { it.name }.map { voice ->
                        mapOf("name" to voice.name, "locale" to voice.locale.toLanguageTag(),
                            "quality" to voice.quality, "latency" to voice.latency,
                            "networkRequired" to voice.isNetworkConnectionRequired,
                            "notInstalled" to voice.features.contains("notInstalled"))
                    }
                pending.success(mapOf("requestedEngine" to engine, "boundEngine" to bindingContext.boundPackage, "voices" to voices,
                    "initMs" to (System.nanoTime() - started) / 1e6,
                    "systemDefaultEngine" to speech!!.defaultEngine,
                    "engineIdentityScope" to if(bindingContext.boundPackage == engine)
                        "successful Context.bindService package" else
                        "Google public default plus Google offline voice IDs; system-session Binder identity unavailable"))
            }
        } }, engine)
        handler.postDelayed({
            if (ticket == epoch && initialization != null) {
                val pending = initialization; initialization = null; ++epoch
                speech?.shutdown(); speech = null; speechReady = false
                pending?.error("TTS_INIT_TIMEOUT", "TTS initialization exceeded 20 seconds.", null)
            }
        }, 20_000)
    }

    private data class SpeechRun(val id: String, val result: MethodChannel.Result,
        val started: Long, val mode: String, val engine: String, val voice: String,
        val rate: Double, val output: File?, val warm: Boolean = false, var firstStartMs: Double? = null,
        var firstAudioMs: Double? = null, var beginMs: Double? = null)

    private fun startSpeech(call: MethodCall, result: MethodChannel.Result) {
        val tts = speech
        if (initialization != null || utterance != null) {
            result.error("BUSY", "Another speech operation is pending.", null); return
        }
        val engine = call.argument<String>("engine")!!
        if (!speechReady || tts == null || requestedEngine != engine) {
            result.error("NOT_READY", "Load voices for the selected engine first.", null); return
        }
        val name = call.argument<String>("voice")!!
        val voice = tts.voices.orEmpty().firstOrNull { it.name == name }
        if (voice == null || voice.locale.language != "ko" || voice.isNetworkConnectionRequired ||
            voice.features.contains("notInstalled")) {
            result.error("OFFLINE_VOICE_REQUIRED", "Choose an installed offline Korean voice.", null); return
        }
        val text = call.argument<String>("text")!!.trim()
        val rate = (call.argument<Number>("rate")!!).toDouble()
        if (text.isEmpty() || text.length > 1000 || rate !in 0.2..1.5) {
            result.error("INVALID_INPUT", "Text or speech rate is out of range.", null); return
        }
        if (tts.setVoice(voice) != TextToSpeech.SUCCESS ||
            tts.setSpeechRate(rate.toFloat()) != TextToSpeech.SUCCESS) {
            result.error("VOICE_REJECTED", "Engine rejected the requested voice or rate.", null); return
        }
        val id = "lab-${System.nanoTime()}"
        val output = if (call.method == "synthesize") File(root, "audio/$id.wav").also {
            it.parentFile!!.mkdirs()
        } else null
        utterance = SpeechRun(id, result, System.nanoTime(), call.method, engine, name, rate, output,
            warm = successfulSpeechRuns > 0 && lastSpeechVoice == name)
        val rc = if (output == null) tts.speak(text, TextToSpeech.QUEUE_FLUSH, null, id)
            else tts.synthesizeToFile(text, null, output, id)
        if (rc != TextToSpeech.SUCCESS) finishSpeech(id, "Speech request was rejected.")
        handler.postDelayed({ if (utterance?.id == id) {
            tts.stop(); finishSpeech(id, "Speech operation exceeded 90 seconds.")
        } }, 90_000)
    }

    private val listener = object : UtteranceProgressListener() {
        override fun onStart(id: String) { val received = System.nanoTime(); handler.post {
            utterance?.takeIf { it.id == id }?.let {
                if (it.firstStartMs == null) it.firstStartMs = (received - it.started) / 1e6
            }
        } }
        override fun onBeginSynthesis(id: String, sampleRate: Int, format: Int, channels: Int) {
            val received = System.nanoTime()
            handler.post { utterance?.takeIf { it.id == id }?.let {
                if (it.beginMs == null) it.beginMs = (received - it.started) / 1e6
            } }
        }
        override fun onAudioAvailable(id: String, audio: ByteArray) {
            if (audio.isEmpty()) return
            val received = System.nanoTime()
            handler.post { utterance?.takeIf { it.id == id }?.let {
                if (it.firstAudioMs == null) it.firstAudioMs = (received - it.started) / 1e6
            } }
        }
        override fun onDone(id: String) { handler.post { finishSpeech(id, null) } }
        @Deprecated("Android legacy callback")
        override fun onError(id: String) { handler.post { finishSpeech(id, "TTS engine reported an error.") } }
        override fun onError(id: String, code: Int) { handler.post { finishSpeech(id, "TTS engine error $code.") } }
        override fun onStop(id: String, interrupted: Boolean) {
            handler.post { finishSpeech(id, "Speech stopped.") }
        }
    }

    private fun finishSpeech(id: String, error: String?) {
        val current = utterance?.takeIf { it.id == id } ?: return
        utterance = null
        val elapsed = (System.nanoTime() - current.started) / 1e6
        if (error != null) {
            current.output?.delete()
            current.result.error("SPEECH_FAILED", error, null); return
        }
        io.execute {
            try {
                val wav = current.output?.let { wavInfo(it) }
                val value = mutableMapOf<String, Any?>("requestedEngine" to current.engine,
                    "voice" to current.voice, "rate" to current.rate, "mode" to current.mode,
                    "nativeOperationMs" to elapsed, "onStartMs" to current.firstStartMs,
                    "warm" to current.warm, "warmScope" to "same system TTS client and selected voice; internal cache opaque",
                    "firstAudioCallbackMs" to current.firstAudioMs, "beginSynthesisMs" to current.beginMs,
                    "audibleFirstSoundMs" to null, "audioPath" to current.output?.path,
                    "engineIdentityScope" to "requested package; service Binder identity not exposed by public TTS API")
                if (wav != null) value.putAll(wav)
                handler.post { successfulSpeechRuns++;lastSpeechVoice=current.voice;current.result.success(value) }
            } catch (failure: Exception) {
                current.output?.delete()
                handler.post { current.result.error("WAV_INVALID", failure.message, null) }
            }
        }
    }

    private fun wavInfo(file: File): Map<String, Any> {
        var byteRate = 0L
        var dataBytes = 0L
        RandomAccessFile(file, "r").use { input ->
            val header = ByteArray(12); input.readFully(header)
            require(String(header, 0, 4, Charsets.US_ASCII) == "RIFF" &&
                String(header, 8, 4, Charsets.US_ASCII) == "WAVE") { "Output is not a RIFF/WAVE file." }
            while (input.filePointer + 8 <= input.length()) {
                val chunk = ByteArray(8); input.readFully(chunk)
                val kind = String(chunk, 0, 4, Charsets.US_ASCII)
                val size = ByteBuffer.wrap(chunk, 4, 4).order(ByteOrder.LITTLE_ENDIAN).int.toLong() and 0xffffffffL
                val start = input.filePointer
                require(start + size <= input.length()) { "Truncated WAV chunk." }
                if (kind == "fmt " && size >= 16) {
                    val format = ByteArray(16); input.readFully(format)
                    val buffer = ByteBuffer.wrap(format).order(ByteOrder.LITTLE_ENDIAN)
                    val encoding = buffer.short.toInt()
                    require(encoding == 1 || encoding == 3) { "Unsupported WAV encoding." }
                    byteRate = buffer.getInt(8).toLong() and 0xffffffffL
                }
                if (kind == "data") dataBytes += size
                input.seek(start + size + (size % 2))
            }
        }
        require(byteRate > 0 && dataBytes > 0) { "WAV contains no readable PCM audio." }
        val hash = MessageDigest.getInstance("SHA-256")
        file.inputStream().use { stream ->
            val buffer = ByteArray(65536)
            while (true) { val size = stream.read(buffer); if (size < 0) break; hash.update(buffer, 0, size) }
        }
        return mapOf("audioSeconds" to dataBytes.toDouble() / byteRate,
            "audioBytes" to file.length(), "audioSha256" to hash.digest().joinToString("") { "%02x".format(it) })
    }

    private fun stopSpeech() {
        stopAudio()
        ++epoch
        initialization?.error("CANCELLED", "TTS initialization cancelled.", null)
        initialization = null
        speech?.stop()
        utterance?.let { finishSpeech(it.id, "Speech stopped by the user.") }
    }

    private fun export(call: MethodCall, result: MethodChannel.Result) {
        if (exportResult != null) { result.error("BUSY", "Finish the open file picker first.", null); return }
        val source = File(call.argument<String>("path")!!).canonicalFile
        require(source.path.startsWith(root.canonicalPath + File.separator) && source.isFile) {
            "Only Model Lab's own files may be exported."
        }
        exportResult = result; exportFile = source
        try {
            startActivityForResult(Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                addCategory(Intent.CATEGORY_OPENABLE)
                type = if (source.extension == "wav") "audio/wav" else "application/octet-stream"
                putExtra(Intent.EXTRA_TITLE, source.name)
            }, 9001)
        } catch (failure: Exception) {
            exportResult = null; exportFile = null; throw failure
        }
    }

    @Deprecated("Legacy activity result bridge for FlutterActivity")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != 9001) return
        val result = exportResult ?: return
        val source = exportFile!!
        exportResult = null; exportFile = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            result.success(mapOf("exported" to false)); return
        }
        io.execute {
            try {
                contentResolver.openOutputStream(uri, "wt")!!.use { output ->
                    source.inputStream().use { it.copyTo(output) }
                }
                handler.post { result.success(mapOf("exported" to true)) }
            } catch (failure: Exception) {
                handler.post { result.error("EXPORT_FAILED", failure.message, null) }
            }
        }
    }

    override fun onDestroy() {
        bergamot.unload()
        stopSpeech(); speech?.shutdown(); speech = null
        exportResult?.error("CANCELLED", "Activity closed.", null); exportResult = null
        io.shutdown()
        super.onDestroy()
    }
}
