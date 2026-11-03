package com.ganpan.ganpan

import android.app.Activity
import android.content.Intent
import android.os.Build
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.security.MessageDigest
import java.util.concurrent.Executors

/** Local SAF import only. Never accesses another app's sandbox or any network. */
class HyModelBridge(private val activity: Activity, messenger: BinaryMessenger) {
    companion object {
        private const val PICK = 7316
        private const val BYTES = 1133080448L
        private const val SHA = "dc5f44fcf1fa496ee7ad725982c0c8c553a4de00259b53af84c4b89fb0c06699"
        private const val NAME = "Hy-MT2-1.8B-Q4_K_M.gguf"
    }
    private val main = Handler(Looper.getMainLooper())
    private val worker = Executors.newSingleThreadExecutor()
    private var picker: MethodChannel.Result? = null
    private var working = false
    private val directory get() = File(activity.filesDir, "translation-models")
    private val model get() = File(directory, NAME)
    private val supported get() = Build.SUPPORTED_ABIS.contains("arm64-v8a")

    init {
        MethodChannel(messenger, "traversation/hy_model").setMethodCallHandler { call, result ->
            if (!supported) {
                result.error("unsupported", "HY-C requires ARM64 Android.", null)
            } else when (call.method) {
                "modelExists" -> result.success(model.isFile && model.length() == BYTES)
                "verifyModel" -> run(result) {
                    if (!model.isFile) throw ModelError("modelMissing")
                    verify(model)
                    model.absolutePath
                }
                "importModel" -> {
                    if (working || picker != null) result.error("busy", "A local model operation is active.", null)
                    else {
                        picker = result
                        try {
                            activity.startActivityForResult(Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                                addCategory(Intent.CATEGORY_OPENABLE)
                                type = "*/*"
                                putExtra(Intent.EXTRA_LOCAL_ONLY, true)
                            }, PICK)
                        } catch (_: Exception) {
                            picker = null
                            result.error("modelImport", "Could not open the local file picker.", null)
                        }
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    fun onActivityResult(request: Int, code: Int, data: Intent?): Boolean {
        if (request != PICK) return false
        val result = picker ?: return true
        picker = null
        val uri = data?.data
        if (code != Activity.RESULT_OK || uri == null) result.success(false)
        else run(result) {
            directory.mkdirs()
            if (directory.usableSpace < BYTES + 32L * 1024 * 1024) throw ModelError("storage")
            val temp = File.createTempFile("hy-import-", ".part", directory)
            try {
                var bytes = 0L
                val digest = MessageDigest.getInstance("SHA-256")
                activity.contentResolver.openInputStream(uri).use { input ->
                    if (input == null) throw ModelError("modelImport")
                    temp.outputStream().buffered(1024 * 1024).use { output ->
                        val buffer = ByteArray(1024 * 1024)
                        while (true) {
                            val n = input.read(buffer)
                            if (n < 0) break
                            bytes += n
                            if (bytes > BYTES) throw ModelError("modelInvalid")
                            digest.update(buffer, 0, n)
                            output.write(buffer, 0, n)
                        }
                    }
                }
                if (bytes != BYTES || hex(digest.digest()) != SHA) throw ModelError("modelInvalid")
                // Both paths are in this app's private directory. POSIX rename is
                // atomic; a failed import cannot replace a previously good model.
                if (!temp.renameTo(model)) throw ModelError("modelImport")
                true
            } finally { temp.delete() }
        }
        return true
    }

    private class ModelError(val code: String) : Exception()
    private fun hex(bytes: ByteArray) = bytes.joinToString("") { "%02x".format(it) }
    private fun verify(file: File) {
        if (file.length() != BYTES) throw ModelError("modelInvalid")
        val digest = MessageDigest.getInstance("SHA-256")
        file.inputStream().buffered(1024 * 1024).use { input ->
            val buffer = ByteArray(1024 * 1024)
            while (true) {
                val n = input.read(buffer)
                if (n < 0) break
                digest.update(buffer, 0, n)
            }
        }
        if (hex(digest.digest()) != SHA) throw ModelError("modelInvalid")
    }

    private fun run(result: MethodChannel.Result, action: () -> Any) {
        if (working || picker != null) {
            result.error("busy", "A local model operation is active.", null)
            return
        }
        working = true
        worker.execute {
            try {
                val value = action()
                main.post { working = false; result.success(value) }
            } catch (error: Exception) {
                val code = (error as? ModelError)?.code ?: "modelImport"
                main.post { working = false; result.error(code, "Local model operation failed.", null) }
            }
        }
    }
}
