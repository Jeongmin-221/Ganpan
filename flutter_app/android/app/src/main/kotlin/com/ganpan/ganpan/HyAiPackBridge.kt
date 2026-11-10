package com.ganpan.ganpan

import android.app.Activity
import android.content.Intent
import android.os.Build
import android.os.Handler
import android.os.Looper
import androidx.activity.result.ActivityResultLauncher
import androidx.activity.result.ActivityResultRegistry
import androidx.activity.result.IntentSenderRequest
import androidx.activity.result.contract.ActivityResultContract
import androidx.activity.result.contract.ActivityResultContracts
import androidx.core.app.ActivityOptionsCompat
import com.google.android.play.core.aipacks.AiPackManager
import com.google.android.play.core.aipacks.AiPackManagerFactory
import com.google.android.play.core.aipacks.AiPackState
import com.google.android.play.core.aipacks.AiPackStateUpdateListener
import com.google.android.play.core.aipacks.model.AiPackErrorCode
import com.google.android.play.core.aipacks.model.AiPackStatus
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors

/**
 * Google Play on-demand AI pack delivery for the HY-C model.
 *
 * Only reports state, starts/cancels Play's own download on request and
 * returns the verified model path inside the pack. Pack files are read-only
 * and never copied. The pack location is looked up on every call.
 */
class HyAiPackBridge(private val activity: Activity, messenger: BinaryMessenger) {
    companion object {
        const val PACK = "hy_mt2_translation"
        private const val MODEL = "models/${HyModelFile.NAME}"

        /** Codes meaning this install cannot use Play AI delivery at all. */
        private val UNAVAILABLE = setOf(
            "APP_UNAVAILABLE", "PACK_UNAVAILABLE", "API_NOT_AVAILABLE",
            "APP_NOT_OWNED", "PLAY_STORE_NOT_FOUND", "INVALID_REQUEST",
        )

        private val errorNames: Map<Int, String> by lazy {
            AiPackErrorCode::class.java.fields
                .filter { it.type == Int::class.javaPrimitiveType }
                .associate { it.getInt(null) to it.name }
        }

        fun errorName(code: Int) = errorNames[code] ?: "ERROR_$code"
    }

    private val main = Handler(Looper.getMainLooper())
    private val worker = Executors.newSingleThreadExecutor()
    private val supported get() = Build.SUPPORTED_ABIS.contains("arm64-v8a")
    private val manager: AiPackManager by lazy { AiPackManagerFactory.getInstance(activity) }
    private var sink: EventChannel.EventSink? = null
    private var verifying = false

    /** A minimal registry so Play's consent dialog works with FlutterActivity. */
    private val registry = object : ActivityResultRegistry() {
        override fun <I, O> onLaunch(
            requestCode: Int,
            contract: ActivityResultContract<I, O>,
            input: I,
            options: ActivityOptionsCompat?,
        ) {
            val request = input as IntentSenderRequest
            activity.startIntentSenderForResult(
                request.intentSender, requestCode, request.fillInIntent,
                request.flagsMask, request.flagsValues, 0,
            )
        }
    }
    private val confirmation: ActivityResultLauncher<IntentSenderRequest> =
        registry.register("hy_ai_pack_confirm", ActivityResultContracts.StartIntentSenderForResult()) {
            refresh() // Play reports the new state either way.
        }

    private val listener = AiPackStateUpdateListener { state ->
        if (state.name() == PACK) sink?.success(toMap(state))
    }

    init {
        MethodChannel(messenger, "traversation/hy_ai_pack").setMethodCallHandler { call, result ->
            if (!supported) {
                result.success(mapOf("available" to false, "error" to "unsupported"))
                return@setMethodCallHandler
            }
            when (call.method) {
                "state" -> states(result)
                "fetch" -> try {
                    // Play returns the current state if a download is already running.
                    manager.fetch(listOf(PACK))
                        .addOnSuccessListener { result.success(toMap(it.packStates()[PACK])) }
                        .addOnFailureListener { result.error(code(it), it.message, null) }
                } catch (error: Exception) {
                    result.error(code(error), error.message, null)
                }
                "cancel" -> try {
                    result.success(toMap(manager.cancel(listOf(PACK)).packStates()[PACK]))
                } catch (error: Exception) {
                    result.error(code(error), error.message, null)
                }
                "confirm" -> result.success(
                    try { manager.showConfirmationDialog(confirmation) } catch (_: Exception) { false },
                )
                "verifyModel" -> verify(result)
                else -> result.notImplemented()
            }
        }
        EventChannel(messenger, "traversation/hy_ai_pack/events").setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
                    sink = events
                    if (supported) manager.registerListener(listener)
                }

                override fun onCancel(arguments: Any?) {
                    if (supported) manager.unregisterListener(listener)
                    sink = null
                }
            },
        )
    }

    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean =
        registry.dispatchResult(requestCode, resultCode, data)

    private fun modelFile(): File? =
        manager.getPackLocation(PACK)?.assetsPath()?.let { File(it, MODEL) }

    private fun refresh() {
        states(null)
    }

    private fun states(result: MethodChannel.Result?) {
        val installed = try { modelFile() } catch (_: Exception) { null }
        try {
            manager.getPackStates(listOf(PACK))
                .addOnSuccessListener { states ->
                    val state = states.packStates()[PACK]
                    val map = toMap(state)
                    val error = map["error"] as String?
                    val available = installed != null || (state != null && error !in UNAVAILABLE)
                    val out = map + ("available" to available)
                    result?.success(out) ?: sink?.success(out)
                }
                .addOnFailureListener {
                    val out = if (installed != null && HyModelFile.present(installed)) {
                        mapOf("available" to true, "phase" to "ready")
                    } else {
                        mapOf("available" to false, "error" to code(it))
                    }
                    result?.success(out) ?: sink?.success(out)
                }
        } catch (error: Exception) {
            result?.success(mapOf("available" to false, "error" to code(error)))
        }
    }

    private fun toMap(state: AiPackState?): Map<String, Any?> {
        if (state == null) return mapOf("phase" to "failed", "error" to "PACK_UNAVAILABLE")
        val error = if (state.errorCode() == AiPackErrorCode.NO_ERROR) null else errorName(state.errorCode())
        val phase = when (state.status()) {
            AiPackStatus.NOT_INSTALLED -> "notInstalled"
            AiPackStatus.PENDING -> "preparing"
            AiPackStatus.DOWNLOADING -> "downloading"
            AiPackStatus.TRANSFERRING -> "installing"
            AiPackStatus.WAITING_FOR_WIFI -> "waitingForWifi"
            AiPackStatus.REQUIRES_USER_CONFIRMATION -> "requiresConfirmation"
            AiPackStatus.CANCELED -> "canceled"
            AiPackStatus.FAILED -> "failed"
            // Completed only counts once the model file is really there.
            AiPackStatus.COMPLETED ->
                if (modelFile()?.let(HyModelFile::present) == true) "ready" else "failed"
            else -> "failed"
        }
        return mapOf(
            "phase" to phase,
            "bytesDownloaded" to state.bytesDownloaded(),
            "totalBytes" to state.totalBytesToDownload(),
            "error" to (error ?: if (phase == "failed" && state.status() == AiPackStatus.COMPLETED) "modelMissing" else null),
        )
    }

    private fun verify(result: MethodChannel.Result) {
        if (verifying) {
            result.error("busy", "The model is already being checked.", null)
            return
        }
        val file = try { modelFile() } catch (_: Exception) { null }
        if (file == null) {
            result.error("modelMissing", "The AI pack is not installed.", null)
            return
        }
        verifying = true
        worker.execute {
            try {
                HyModelFile.verify(file)
                main.post { verifying = false; result.success(file.absolutePath) }
            } catch (error: Exception) {
                val code = (error as? HyModelFile.Invalid)?.code ?: "modelLoad"
                main.post { verifying = false; result.error(code, "AI pack model check failed.", null) }
            }
        }
    }

    /** Play task failures expose an AiPackErrorCode via getErrorCode(). */
    private fun code(error: Exception): String = try {
        (error.javaClass.getMethod("getErrorCode").invoke(error) as? Int)?.let(::errorName) ?: "PLAY_ERROR"
    } catch (_: Exception) {
        "PLAY_ERROR"
    }
}
