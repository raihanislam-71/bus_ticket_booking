package com.example.bus_ticket_booking

import android.util.Log
import com.google.android.gms.tasks.Task
import com.google.mlkit.common.model.DownloadConditions
import com.google.mlkit.nl.translate.TranslateLanguage
import com.google.mlkit.nl.translate.Translation
import com.google.mlkit.nl.translate.Translator
import com.google.mlkit.nl.translate.TranslatorOptions
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var translator: Translator? = null
    private var isModelReady = false
    private var modelDownload: Task<Void>? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            TRANSLATION_CHANNEL,
        ).setMethodCallHandler { call, result ->
            if (call.method != "translateLocation") {
                result.notImplemented()
                return@setMethodCallHandler
            }

            val text = call.argument<String>("text")
            if (text.isNullOrBlank()) {
                result.error("INVALID_TEXT", "Location text is empty.", null)
                return@setMethodCallHandler
            }
            translateLocation(text, result)
        }
    }

    private fun translateLocation(text: String, result: MethodChannel.Result) {
        val activeTranslator = translator ?: createTranslator().also {
            translator = it
        }
        if (isModelReady) {
            translateWithModel(activeTranslator, text, result)
            return
        }

        val task = modelDownload ?: activeTranslator.downloadModelIfNeeded(
            DownloadConditions.Builder().requireWifi().build(),
        ).also { modelDownload = it }

        task.addOnSuccessListener {
            isModelReady = true
            modelDownload = null
            translateWithModel(activeTranslator, text, result)
        }.addOnFailureListener { error ->
            modelDownload = null
            Log.e(TAG, "Google translation model download failed.", error)
            result.error(
                "MODEL_DOWNLOAD_FAILED",
                error.message ?: "Translation model is unavailable.",
                null,
            )
        }
    }

    private fun createTranslator(): Translator {
        val options = TranslatorOptions.Builder()
            .setSourceLanguage(TranslateLanguage.ENGLISH)
            .setTargetLanguage(TranslateLanguage.BENGALI)
            .build()
        return Translation.getClient(options)
    }

    private fun translateWithModel(
        activeTranslator: Translator,
        text: String,
        result: MethodChannel.Result,
    ) {
        activeTranslator.translate(text)
            .addOnSuccessListener { result.success(it) }
            .addOnFailureListener { error ->
                Log.e(TAG, "Google location translation failed.", error)
                result.error(
                    "TRANSLATION_FAILED",
                    error.message ?: "Location translation failed.",
                    null,
                )
            }
    }

    override fun onDestroy() {
        translator?.close()
        translator = null
        super.onDestroy()
    }

    private companion object {
        const val TRANSLATION_CHANNEL =
            "com.example.bus_ticket_booking/location_translation"
        const val TAG = "LocationTranslation"
    }
}
