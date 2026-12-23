package app.rustium.downloader

import android.Manifest
import android.app.Activity
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import android.speech.RecognitionListener
import android.speech.RecognizerIntent
import android.speech.SpeechRecognizer
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

/**
 * Just ask's voice. It uses only Android's on-device speech recogniser (Android 12 and later),
 * so nothing said leaves the phone. A phone without one has no voice: Just ask is typed there.
 * Commands are English words, as on the computer, so it listens for English.
 */
class Voice(private val activity: Activity, messenger: BinaryMessenger) {
    companion object {
        const val ASK_MIC = 44
    }

    private var sink: EventChannel.EventSink? = null
    private var rec: SpeechRecognizer? = null
    private var waitingForMic = false

    init {
        EventChannel(messenger, "rustium/voice/events").setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(args: Any?, s: EventChannel.EventSink) {
                sink = s
            }

            override fun onCancel(args: Any?) {
                sink = null
            }
        })
        MethodChannel(messenger, "rustium/voice").setMethodCallHandler { call, result ->
            when (call.method) {
                "available" -> result.success(available())
                "listen" -> result.success(listen())
                "stop" -> {
                    rec?.stopListening()
                    result.success(null)
                }
                "cancel" -> {
                    close()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    fun available(): Boolean = Build.VERSION.SDK_INT >= 31 && SpeechRecognizer.isOnDeviceRecognitionAvailable(activity)

    /** "ok" when listening, "permission" while Android asks for the microphone, "off" with no on-device recogniser. */
    private fun listen(): String {
        if (!available()) return "off"
        if (ContextCompat.checkSelfPermission(activity, Manifest.permission.RECORD_AUDIO) != PackageManager.PERMISSION_GRANTED) {
            waitingForMic = true
            ActivityCompat.requestPermissions(activity, arrayOf(Manifest.permission.RECORD_AUDIO), ASK_MIC)
            return "permission"
        }
        start()
        return "ok"
    }

    /** From MainActivity: the answer to the microphone question. */
    fun permissionResult(granted: Boolean) {
        if (!waitingForMic) return
        waitingForMic = false
        if (granted) start() else send(mapOf("type" to "denied"))
    }

    private fun start() {
        if (Build.VERSION.SDK_INT < 31) return
        close()
        val r = SpeechRecognizer.createOnDeviceSpeechRecognizer(activity)
        rec = r
        r.setRecognitionListener(object : RecognitionListener {
            override fun onReadyForSpeech(params: Bundle?) = send(mapOf("type" to "ready"))
            override fun onBeginningOfSpeech() {}
            override fun onRmsChanged(rmsdB: Float) = send(mapOf("type" to "level", "value" to ((rmsdB + 2f) / 12f).coerceIn(0f, 1f).toDouble()))
            override fun onBufferReceived(buffer: ByteArray?) {}
            override fun onEndOfSpeech() = send(mapOf("type" to "end"))
            override fun onError(error: Int) {
                send(mapOf("type" to "error", "code" to error))
                close()
            }

            override fun onResults(results: Bundle?) {
                send(mapOf("type" to "final", "text" to best(results)))
                close()
            }

            override fun onPartialResults(partial: Bundle?) = send(mapOf("type" to "partial", "text" to best(partial)))
            override fun onEvent(eventType: Int, params: Bundle?) {}
        })
        val i = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH)
            .putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)
            .putExtra(RecognizerIntent.EXTRA_LANGUAGE, "en-US")
            .putExtra(RecognizerIntent.EXTRA_PARTIAL_RESULTS, true)
            .putExtra(RecognizerIntent.EXTRA_PREFER_OFFLINE, true)
            .putExtra(RecognizerIntent.EXTRA_MAX_RESULTS, 1)
            // A press answers, so give the speaker time: stop only after a long pause.
            .putExtra(RecognizerIntent.EXTRA_SPEECH_INPUT_COMPLETE_SILENCE_LENGTH_MILLIS, 4000L)
            .putExtra(RecognizerIntent.EXTRA_SPEECH_INPUT_POSSIBLY_COMPLETE_SILENCE_LENGTH_MILLIS, 4000L)
        r.startListening(i)
    }

    private fun best(b: Bundle?): String = b?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)?.firstOrNull() ?: ""

    private fun send(m: Map<String, Any>) {
        activity.runOnUiThread { sink?.success(m) }
    }

    fun close() {
        rec?.let {
            runCatching { it.cancel() }
            runCatching { it.destroy() }
        }
        rec = null
    }
}
