package com.omnifetch.omnifetch

import android.content.Context
import android.os.Handler
import android.os.Looper
import android.util.Log
import com.yausername.ffmpeg.FFmpeg
import com.yausername.youtubedl_android.YoutubeDL
import com.yausername.youtubedl_android.YoutubeDLRequest
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineExceptionHandler
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

object EngineEventBus {
    private val mainHandler = Handler(Looper.getMainLooper())
    @Volatile
    var eventSink: EventChannel.EventSink? = null

    fun emit(payload: Map<String, Any?>) {
        mainHandler.post {
            eventSink?.success(payload)
        }
    }
}

class EngineChannelHandler(
    private val context: Context,
    messenger: BinaryMessenger
) : MethodChannel.MethodCallHandler, EventChannel.StreamHandler {

    private val methodChannel = MethodChannel(messenger, "com.omnifetch.app/engine")
    private val eventChannel = EventChannel(messenger, "com.omnifetch.app/progress")
    private val exceptionHandler = CoroutineExceptionHandler { _, throwable ->
        Log.e("OmniFetchEngine", "Uncaught coroutine error", throwable)
    }
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.IO + exceptionHandler)

    @Volatile
    private var initialized = false

    init {
        methodChannel.setMethodCallHandler(this)
        eventChannel.setStreamHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "initialize" -> {
                scope.launch {
                    try {
                        ensureInitialized()
                        withContext(Dispatchers.Main) { result.success(null) }
                    } catch (e: Throwable) {
                        Log.e("OmniFetchEngine", "initialize failed", e)
                        withContext(Dispatchers.Main) {
                            result.error("INIT_ERROR", e.message ?: e.toString(), null)
                        }
                    }
                }
            }

            "fetchMetadata" -> {
                val url = call.argument<String>("url")
                val cookiesFile = call.argument<String>("cookiesFile")
                val proxyUrl = call.argument<String>("proxyUrl")
                if (url.isNullOrBlank()) {
                    result.error("INVALID_URL", "URL is empty", null)
                    return
                }
                scope.launch {
                    try {
                        ensureInitialized()
                        val req = YoutubeDLRequest(url).apply {
                            addOption("--dump-single-json")
                            addOption("--flat-playlist")
                            addOption("--no-warnings")
                            addOption("--no-check-certificates")
                            if (!cookiesFile.isNullOrBlank()) {
                                addOption("--cookies", cookiesFile)
                            }
                            if (!proxyUrl.isNullOrBlank()) {
                                addOption("--proxy", proxyUrl)
                            }
                        }
                        val response = YoutubeDL.getInstance().execute(req)
                        withContext(Dispatchers.Main) { result.success(response.out) }
                    } catch (e: Throwable) {
                        Log.e("OmniFetchEngine", "fetchMetadata failed", e)
                        withContext(Dispatchers.Main) {
                            result.error("METADATA_ERROR", e.message ?: e.toString(), null)
                        }
                    }
                }
            }

            "startDownload" -> {
                val taskId = call.argument<String>("taskId") ?: ""
                val title = call.argument<String>("title") ?: "OmniFetch"
                val url = call.argument<String>("url") ?: ""
                val args = ArrayList(call.argument<List<String>>("args") ?: emptyList())
                scope.launch {
                    try {
                        ensureInitialized()
                        DownloadForegroundService.startDownload(context, taskId, title, url, args)
                        withContext(Dispatchers.Main) { result.success(null) }
                    } catch (e: Throwable) {
                        Log.e("OmniFetchEngine", "startDownload failed", e)
                        withContext(Dispatchers.Main) {
                            result.error("START_ERROR", e.message ?: e.toString(), null)
                        }
                    }
                }
            }

            "cancelDownload" -> {
                val taskId = call.argument<String>("taskId") ?: ""
                try {
                    DownloadForegroundService.cancelDownload(context, taskId)
                } catch (e: Throwable) {
                    Log.e("OmniFetchEngine", "cancelDownload failed", e)
                }
                result.success(null)
            }

            "getVersion" -> {
                scope.launch {
                    try {
                        ensureInitialized()
                        val ver = YoutubeDL.getInstance().version(context) ?: "Unknown"
                        withContext(Dispatchers.Main) { result.success(ver) }
                    } catch (e: Throwable) {
                        Log.e("OmniFetchEngine", "getVersion failed", e)
                        withContext(Dispatchers.Main) { result.success("Unknown") }
                    }
                }
            }

            "updateEngine" -> {
                scope.launch {
                    try {
                        ensureInitialized()
                        val status = YoutubeDL.getInstance().updateYoutubeDL(
                            context,
                            YoutubeDL.UpdateChannel.STABLE
                        )
                        val ver = YoutubeDL.getInstance().version(context) ?: "Unknown"
                        val updated = status == YoutubeDL.UpdateStatus.DONE
                        withContext(Dispatchers.Main) {
                            result.success(
                                mapOf(
                                    "updated" to updated,
                                    "version" to ver,
                                    "message" to (status?.name ?: "DONE")
                                )
                            )
                        }
                    } catch (e: Throwable) {
                        Log.e("OmniFetchEngine", "updateEngine failed", e)
                        withContext(Dispatchers.Main) {
                            result.error("UPDATE_ERROR", e.message ?: e.toString(), null)
                        }
                    }
                }
            }

            "showNotification" -> {
                val title = call.argument<String>("title") ?: "萬象流影"
                val body = call.argument<String>("body") ?: ""
                showStatusNotification(title, body)
                result.success(null)
            }

            else -> result.notImplemented()
        }
    }

    private fun showStatusNotification(title: String, body: String) {
        try {
            val channelId = "omnifetch_alerts"
            val manager = context.getSystemService(Context.NOTIFICATION_SERVICE)
                as android.app.NotificationManager
            if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.O) {
                val channel = android.app.NotificationChannel(
                    channelId,
                    "萬象流影 通知",
                    android.app.NotificationManager.IMPORTANCE_DEFAULT
                )
                manager.createNotificationChannel(channel)
            }
            val notification = androidx.core.app.NotificationCompat.Builder(context, channelId)
                .setContentTitle(title)
                .setContentText(body)
                .setSmallIcon(android.R.drawable.stat_sys_download_done)
                .setAutoCancel(true)
                .build()
            manager.notify((System.currentTimeMillis() % 100000).toInt(), notification)
        } catch (e: Throwable) {
            Log.w("OmniFetchEngine", "showNotification failed", e)
        }
    }

    private fun ensureInitialized() {
        if (initialized) return
        synchronized(this) {
            if (initialized) return
            YoutubeDL.getInstance().init(context.applicationContext)
            try {
                FFmpeg.getInstance().init(context.applicationContext)
            } catch (e: Throwable) {
                Log.w("OmniFetchEngine", "FFmpeg init failed", e)
            }
            initialized = true
        }
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        EngineEventBus.eventSink = events
    }

    override fun onCancel(arguments: Any?) {
        EngineEventBus.eventSink = null
    }
}
