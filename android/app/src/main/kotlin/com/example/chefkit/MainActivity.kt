package com.example.chefkit

import android.media.AudioManager
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var hasMutedCues = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "chefkit/screen")
            .setMethodCallHandler { call, result ->
                if (call.method != "keepOn") return@setMethodCallHandler result.notImplemented()
                val flag = WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
                if (call.arguments == true) window.addFlags(flag) else window.clearFlags(flag)
                result.success(null)
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "chefkit/audio")
            .setMethodCallHandler { call, result ->
                if (call.method != "muteCues") return@setMethodCallHandler result.notImplemented()
                muteCues(call.arguments == true)
                result.success(null)
            }
    }

    override fun onPause() {
        muteCues(false)
        super.onPause()
    }

    // The recogniser's beep plays on the media stream. Only undo a mute that
    // was set here, never one the user chose.
    private fun muteCues(isMuted: Boolean) {
        val audio = getSystemService(AUDIO_SERVICE) as AudioManager
        if (isMuted == hasMutedCues) return
        if (isMuted && audio.isStreamMute(AudioManager.STREAM_MUSIC)) return
        val direction = if (isMuted) AudioManager.ADJUST_MUTE else AudioManager.ADJUST_UNMUTE
        audio.adjustStreamVolume(AudioManager.STREAM_MUSIC, direction, 0)
        hasMutedCues = isMuted
    }
}
