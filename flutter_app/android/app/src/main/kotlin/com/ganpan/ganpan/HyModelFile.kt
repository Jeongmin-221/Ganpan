package com.ganpan.ganpan

import java.io.File
import java.security.MessageDigest

/** The one verified HY-C model file, whichever way it reached the device. */
object HyModelFile {
    const val NAME = "Hy-MT2-1.8B-Q4_K_M.gguf"
    const val BYTES = 1133080448L
    const val SHA = "dc5f44fcf1fa496ee7ad725982c0c8c553a4de00259b53af84c4b89fb0c06699"

    class Invalid(val code: String) : Exception(code)

    /** Fast check used for status: present with the exact size. */
    fun present(file: File) = file.isFile && file.length() == BYTES

    /** Full check before loading: size and SHA-256. Read-only. */
    fun verify(file: File) {
        if (!file.isFile) throw Invalid("modelMissing")
        if (file.length() != BYTES) throw Invalid("modelInvalid")
        val digest = MessageDigest.getInstance("SHA-256")
        file.inputStream().buffered(1024 * 1024).use { input ->
            val buffer = ByteArray(1024 * 1024)
            while (true) {
                val n = input.read(buffer)
                if (n < 0) break
                digest.update(buffer, 0, n)
            }
        }
        if (hex(digest.digest()) != SHA) throw Invalid("modelInvalid")
    }

    fun hex(bytes: ByteArray) = bytes.joinToString("") { "%02x".format(it) }
}
