package com.traversation.traversation_model_lab

import android.content.Context
import android.os.Handler
import android.os.Looper
import android.webkit.*
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject
import java.io.ByteArrayInputStream
import java.io.File

/** Official pinned Wasm runs locally in the system WebView, not a remote page. */
class BergamotWebView(private val context: Context) {
    private val main = Handler(Looper.getMainLooper())
    private var view: WebView? = null
    private var pending: MethodChannel.Result? = null
    private var request = 0
    private var bundle: File? = null
    private val origin = "https://appassets.androidplatform.net/"

    private fun fail(message: String) {
        pending?.error("BERGAMOT_FAILED", message, null); pending = null
    }
    fun unload() {
        ++request; fail("Runtime unloaded")
        view?.stopLoading(); view?.removeJavascriptInterface("LabResult"); view?.destroy()
        view = null; bundle = null
    }
    private inner class Bridge {
        @JavascriptInterface fun done(json: String) {
            main.post {
                try {
                    val data = JSONObject(json)
                    if (data.getInt("id") != request) return@post
                    val result = pending ?: return@post
                    pending = null
                    if (!data.optBoolean("ok")) {
                        result.error("BERGAMOT_FAILED", data.optString("error"), data.optString("stack")); return@post
                    }
                    val response = mutableMapOf<String,Any?>()
                    data.keys().forEach { key ->
                        if (key != "id") response[key] = data.opt(key).let { if(it == JSONObject.NULL) null else it }
                    }
                    response["webViewPackage"] = WebView.getCurrentWebViewPackage()?.packageName
                    response["webViewVersion"] = WebView.getCurrentWebViewPackage()?.versionName
                    response["memoryScope"] = "WebView renderer is a separate process; app PSS is not total inference RAM"
                    result.success(response)
                } catch(failure: Exception) { fail(failure.message ?: "Invalid local runtime response") }
            }
        }
    }
    private fun execute(args: JSONObject, result: MethodChannel.Result) {
        if (pending != null) { result.error("BUSY", "Bergamot request already pending", null); return }
        pending = result
        val ticket = ++request
        args.put("id", ticket)
        view!!.evaluateJavascript("window.runLabCommand($args)", null)
        main.postDelayed({ if(request == ticket && pending != null) { fail("Local Wasm exceeded 120 seconds"); unload() } },120_000)
    }
    @Suppress("SetJavaScriptEnabled")
    fun load(directory: File, manifest: String, direction: String, result: MethodChannel.Result) {
        unload()
        bundle = directory.canonicalFile
        val created = WebView(context)
        view = created
        created.settings.javaScriptEnabled = true
        created.settings.allowFileAccess = false
        created.settings.allowContentAccess = false
        created.settings.domStorageEnabled = false
        created.addJavascriptInterface(Bridge(),"LabResult")
        created.webChromeClient = object: WebChromeClient() {
            override fun onConsoleMessage(message: ConsoleMessage): Boolean {
                if(message.messageLevel() == ConsoleMessage.MessageLevel.ERROR) {
                    main.post { fail("WebView JS: ${message.message()}") }
                }
                return true
            }
        }
        created.webViewClient = object: WebViewClient() {
            override fun shouldInterceptRequest(webView: WebView, req: WebResourceRequest): WebResourceResponse {
                val uri = req.url
                try {
                    if(uri.scheme != "https" || uri.host != "appassets.androidplatform.net") throw SecurityException("External requests blocked")
                    val path = uri.path.orEmpty().removePrefix("/")
                    val asset = when(path) { "index.html" -> "index.html"; "lab.js" -> "lab.js"; else -> null }
                    if(asset != null) return WebResourceResponse(if(asset.endsWith("html")) "text/html" else "application/javascript", "utf-8",
                        context.assets.open("flutter_assets/assets/bergamot/$asset"))
                    val root = bundle ?: throw SecurityException("No bundle")
                    val f = File(root,path).canonicalFile
                    if(!f.path.startsWith(root.path + File.separator) || path.split('/').any{it == ".."} ||
                        !(path.startsWith("models/") || path.startsWith("runtime/"))) throw SecurityException("Path blocked")
                    val mime = when(f.extension) {"js" -> "application/javascript"; "wasm" -> "application/wasm"; else -> "application/octet-stream"}
                    return WebResourceResponse(mime,null,f.inputStream())
                } catch(failure: Exception) {
                    return WebResourceResponse("text/plain","utf-8",403,"Blocked",emptyMap(),ByteArrayInputStream(ByteArray(0)))
                }
            }
            override fun shouldOverrideUrlLoading(webView: WebView, req: WebResourceRequest): Boolean = !req.url.toString().startsWith(origin)
            override fun onPageFinished(webView: WebView, url: String) {
                if(webView != view || url != origin + "index.html") return
                execute(JSONObject().put("action","load").put("manifest",JSONObject(manifest)).put("direction",direction),result)
            }
            override fun onRenderProcessGone(webView: WebView, detail: RenderProcessGoneDetail): Boolean {
                fail("Bergamot WebView renderer exited; crash=${detail.didCrash()}");unload();return true
            }
        }
        created.loadUrl(origin + "index.html")
    }
    fun translate(text: String, result: MethodChannel.Result) {
        if(view == null) { result.error("NOT_READY","Load Bergamot first",null);return }
        execute(JSONObject().put("action","translate").put("text",text), result)
    }
}
