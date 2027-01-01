package app.future2035.future_os.speech

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.media.AudioAttributes
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.speech.tts.TextToSpeech
import android.speech.tts.UtteranceProgressListener
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.util.Locale

/**
 * The phone's own Text-to-Speech on channel `future_os/tts`, for every language
 * the installed engine supports. Every call answers instead of throwing, so
 * flashcards keep working when no engine, voice or language data exists.
 *
 * speak: repeats 1-9 times with a pause between repeats; with "await" it answers
 * only when speaking has finished ("ok") or was interrupted ("stopped"), which
 * the hands-free listen mode needs.
 */
class TtsBridge(private val activity: Activity, messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, "future_os/tts")
    private val main = Handler(Looper.getMainLooper())
    private var tts: TextToSpeech? = null
    private var ready = false
    private var failed = false
    private val waiting = mutableListOf<() -> Unit>()

    /** Results waiting for the end of an utterance, by its id. */
    private val pending = mutableMapOf<String, MethodChannel.Result>()
    private var sequence = 0

    /** Reading studio: report the word being spoken (`range` calls back to Dart). */
    private var emitRanges = false

    init {
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "speak" -> speak(
                    text = call.argument<String>("text").orEmpty(),
                    tag = call.argument<String>("languageTag"),
                    rate = (call.argument<Double>("rate") ?: 1.0).toFloat().coerceIn(0.25f, 3f),
                    pitch = (call.argument<Double>("pitch") ?: 1.0).toFloat().coerceIn(0.5f, 2f),
                    repeat = (call.argument<Int>("repeat") ?: 1).coerceIn(1, 9),
                    pauseMs = (call.argument<Int>("pauseMs") ?: 700).coerceIn(0, 10_000).toLong(),
                    voiceName = call.argument<String>("voice"),
                    await = call.argument<Boolean>("await") == true,
                    ranges = call.argument<Boolean>("ranges") == true,
                    volume = (call.argument<Double>("volume") ?: 1.0).toFloat().coerceIn(0f, 1f),
                    result = result,
                )
                "stop" -> {
                    tts?.stop()
                    finishAll("stopped")
                    result.success(null)
                }
                "voices" -> withEngine { engine ->
                    if (engine == null) { result.success(emptyList<Map<String, Any>>()); return@withEngine }
                    val list = try { engine.voices?.toList() ?: emptyList() } catch (e: Exception) { emptyList() }
                    result.success(list.sortedBy { it.name }.map { v ->
                        mapOf(
                            "name" to v.name,
                            "locale" to v.locale.toLanguageTag(),
                            "network" to v.isNetworkConnectionRequired,
                            "quality" to v.quality,
                            "notInstalled" to v.features.contains(TextToSpeech.Engine.KEY_FEATURE_NOT_INSTALLED),
                        )
                    })
                }
                "languages" -> withEngine { engine ->
                    val set = try { engine?.availableLanguages ?: emptySet() } catch (e: Exception) { emptySet() }
                    result.success(set.map { it.toLanguageTag() }.distinct().sorted())
                }
                "segment" -> {
                    // Word boundaries (ICU) for scripts written without spaces.
                    val text = call.argument<String>("text").orEmpty()
                    val tag = call.argument<String>("languageTag")
                    Thread {
                        val out = try { boundaries(text, tag) } catch (e: Exception) { IntArray(0) }
                        main.post { result.success(out) }
                    }.start()
                }
                "openSettings" -> result.success(openSettings())
                else -> result.notImplemented()
            }
        }
    }

    private fun speak(
        text: String, tag: String?, rate: Float, pitch: Float, repeat: Int, pauseMs: Long,
        voiceName: String?, await: Boolean, ranges: Boolean, volume: Float, result: MethodChannel.Result,
    ) {
        if (text.isBlank()) { result.success("empty"); return }
        withEngine { engine ->
            if (engine == null) { result.success("unavailable"); return@withEngine }
            if (tag != null) {
                val wanted = Locale.forLanguageTag(tag)
                val lang = engine.setLanguage(wanted)
                if (lang == TextToSpeech.LANG_MISSING_DATA || lang == TextToSpeech.LANG_NOT_SUPPORTED) {
                    result.success("language_unavailable"); return@withEngine
                }
                // No fallback to the base language, and LANG_AVAILABLE is
                // not proof: it means the language exists but the country
                // does not, so en-CA material would be read in whatever
                // English accent the phone has and still answer "ok".
                // Dart proves the voice before language content speaks,
                // but flashcards and the reader reach this bridge on
                // their own, so the last guard has to live here, mirroring
                // voice_fairness.dart: a named script needs that script,
                // a named region needs that region (or a script that
                // proves it), and a bare listing proves no accent for a
                // language shipped in more than one variety.
                val voices = try {
                    engine.voices?.filter {
                        !it.features.contains(TextToSpeech.Engine.KEY_FEATURE_NOT_INSTALLED)
                    } ?: emptyList()
                } catch (e: Exception) { emptyList() }
                val fair = voices.filter { isFairVoice(it.locale, wanted) }
                val countryProven = lang >= TextToSpeech.LANG_COUNTRY_AVAILABLE
                val needsCountry = wanted.script.isNotEmpty() ||
                    (wanted.country.isNotEmpty() &&
                        wanted.language in setOf("en", "es", "pt", "fr", "zh")) ||
                    // No documented voice: a substitute listing (nb for
                    // nn, fil for ceb, ru for mn) must not pass on a
                    // language-level claim alone.
                    wanted.language in setOf("nn", "ceb", "mn")
                if (fair.isEmpty() && needsCountry && !countryProven) {
                    result.success("language_unavailable"); return@withEngine
                }
                if (fair.isNotEmpty()) {
                    // A chosen voice is used only when it is fair for this
                    // tag: chosen voices are stored per language code, so
                    // a Gurmukhi or US voice chosen for one deck used to be
                    // handed Shahmukhi or Canadian material from another.
                    // Setting a fair voice on every tagged call also stops
                    // the previous call's voice leaking into this one.
                    // Among fair voices prefer one that works offline:
                    // replacing a working default with a network-required
                    // voice makes speech fail without connectivity even
                    // though an offline voice for the accent is installed.
                    val offline = fair.filter { !it.isNetworkConnectionRequired }
                    val pool = offline.ifEmpty { fair }
                    engine.voice = pool.firstOrNull { it.name == voiceName }
                        ?: fair.firstOrNull { it.name == voiceName }
                        ?: pool.firstOrNull { it == engine.voice }
                        ?: pool.firstOrNull { it.locale == wanted }
                        ?: pool.first()
                }
            } else if (!voiceName.isNullOrEmpty()) {
                val v = try { engine.voices?.firstOrNull { it.name == voiceName } } catch (e: Exception) { null }
                if (v != null) engine.voice = v
            }
            emitRanges = ranges
            engine.setSpeechRate(rate)
            engine.setPitch(pitch)
            // A new request replaces the old one; anyone waiting on it is told so.
            finishAll("stopped")
            val run = ++sequence
            // Never clip: text longer than the engine's limit used to be cut
            // mid-sentence and still answer "ok", so a graded listening
            // exercise could unlock on a sentence nobody heard whole. Split
            // into engine-sized chunks at word boundaries and queue them all;
            // the awaited result waits for the last chunk of the last repeat,
            // and a stop or error on any earlier chunk resolves it as such
            // (see finishRun), never as heard.
            val chunks = chunk(text, TextToSpeech.getMaxSpeechInputLength())
            var lastId = "fos_${run}_0_0"
            val params = Bundle().apply { putFloat(TextToSpeech.Engine.KEY_PARAM_VOLUME, volume) }
            var code = TextToSpeech.SUCCESS
            for (i in 0 until repeat) {
                if (code != TextToSpeech.SUCCESS) break
                if (i > 0 && pauseMs > 0) {
                    code = engine.playSilentUtterance(pauseMs, TextToSpeech.QUEUE_ADD, "fos_gap_${run}_$i")
                }
                for ((j, part) in chunks.withIndex()) {
                    if (code != TextToSpeech.SUCCESS) break
                    lastId = "fos_${run}_${i}_$j"
                    val mode = if (i == 0 && j == 0) TextToSpeech.QUEUE_FLUSH else TextToSpeech.QUEUE_ADD
                    code = engine.speak(part, mode, params, lastId)
                }
            }
            if (code != TextToSpeech.SUCCESS) engine.stop()
            when {
                code != TextToSpeech.SUCCESS -> result.success("unavailable")
                await -> pending[lastId] = result
                else -> result.success("ok")
            }
        }
    }

    /** Legacy ISO codes some engines still report (in for id, iw for he). */
    private fun languageOf(locale: Locale): String = when (locale.language) {
        "in" -> "id"
        "iw" -> "he"
        "ji" -> "yi"
        else -> locale.language
    }

    /** Mirrors voiceFairFor in lib/core/speech/voice_fairness.dart. */
    private fun isFairVoice(voice: Locale, wanted: Locale): Boolean {
        if (languageOf(voice) != languageOf(wanted)) return false
        if (wanted.script.isNotEmpty()) {
            if (voice.script.equals(wanted.script, ignoreCase = true)) return true
            val proves = mapOf(
                "zh-TW" to "Hant", "zh-CN" to "Hans", "pa-IN" to "Guru",
            )["${languageOf(voice)}-${voice.country}"]
            return voice.script.isEmpty() && proves.equals(wanted.script, ignoreCase = true)
        }
        if (wanted.country.isEmpty()) {
            if (languageOf(wanted) == "pa" && voice.script.equals("Arab", true)) return false
            if (languageOf(wanted) == "sr" && voice.script.equals("Latn", true)) return false
            return true
        }
        if (voice.country.equals(wanted.country, ignoreCase = true)) return true
        val scriptProves = mapOf("zh-TW" to "Hant", "zh-CN" to "Hans")[
            "${languageOf(wanted)}-${wanted.country}"]
        if (scriptProves != null && voice.script.equals(scriptProves, ignoreCase = true)) {
            return true
        }
        return voice.country.isEmpty() && voice.script.isEmpty() &&
            languageOf(wanted) !in setOf("en", "es", "pt", "fr", "zh")
    }

    private fun boundaries(text: String, tag: String?): IntArray {
        val locale = if (tag.isNullOrEmpty()) Locale.ROOT else Locale.forLanguageTag(tag)
        val it = java.text.BreakIterator.getWordInstance(locale)
        it.setText(text)
        val list = ArrayList<Int>()
        var b = it.first()
        while (b != java.text.BreakIterator.DONE) {
            list.add(b)
            b = it.next()
        }
        return list.toIntArray()
    }

    /** Splits [text] into pieces of at most [limit] chars, at the last
     *  whitespace before the limit when there is one. Concatenating the
     *  pieces loses only that whitespace; no word is ever cut in half
     *  unless a single word exceeds the whole limit. */
    private fun chunk(text: String, limit: Int): List<String> {
        if (limit <= 0 || text.length <= limit) return listOf(text)
        val out = mutableListOf<String>()
        var rest = text
        while (rest.length > limit) {
            val cut = rest.lastIndexOfAny(charArrayOf(' ', '\n', '\t'), limit - 1)
            if (cut <= 0) {
                out.add(rest.take(limit))
                rest = rest.drop(limit)
            } else {
                out.add(rest.take(cut))
                rest = rest.drop(cut + 1)
            }
        }
        if (rest.isNotEmpty()) out.add(rest)
        return out
    }

    private fun finish(id: String?, status: String) {
        if (id == null) return
        main.post { pending.remove(id)?.success(status) }
    }

    /** A stop or error on any chunk of a run resolves the run's awaited
     *  result: the last chunk will never speak, and waiting for it would
     *  hang the caller, while answering "ok" would claim a cut-short
     *  sentence was heard whole. Done is left to [finish], which only
     *  the last chunk's id matches. */
    private fun finishRun(id: String?, status: String) {
        if (id == null) return
        val run = id.removePrefix("fos_").removePrefix("gap_").substringBefore('_')
        main.post {
            val key = pending.keys.firstOrNull { it.startsWith("fos_${run}_") } ?: return@post
            pending.remove(key)?.success(status)
        }
    }

    private fun finishAll(status: String) {
        val all = pending.values.toList()
        pending.clear()
        all.forEach { it.success(status) }
    }

    private fun openSettings(): Boolean {
        for (action in listOf("com.android.settings.TTS_SETTINGS", TextToSpeech.Engine.ACTION_INSTALL_TTS_DATA)) {
            try {
                activity.startActivity(Intent(action).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                return true
            } catch (_: ActivityNotFoundException) {
            } catch (_: SecurityException) {
            }
        }
        return false
    }

    /** Lazily binds the engine once; later calls wait for the first init result. */
    private fun withEngine(block: (TextToSpeech?) -> Unit) {
        if (ready) { block(tts); return }
        if (failed) { block(null); return }
        waiting.add { block(if (ready) tts else null) }
        if (tts != null) return
        tts = TextToSpeech(activity.applicationContext) { status ->
            main.post {
                ready = status == TextToSpeech.SUCCESS
                failed = !ready
                if (failed) { tts?.shutdown(); tts = null }
                // Speech attributes: the engine mixes with the nature sounds instead of replacing them.
                tts?.setAudioAttributes(
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_MEDIA)
                        .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
                        .build()
                )
                tts?.setOnUtteranceProgressListener(object : UtteranceProgressListener() {
                    override fun onStart(utteranceId: String?) {}
                    override fun onRangeStart(utteranceId: String?, start: Int, end: Int, frame: Int) {
                        if (!emitRanges) return
                        main.post { channel.invokeMethod("range", mapOf("start" to start, "end" to end)) }
                    }
                    override fun onDone(utteranceId: String?) = finish(utteranceId, "ok")
                    override fun onStop(utteranceId: String?, interrupted: Boolean) = finishRun(utteranceId, "stopped")
                    override fun onError(utteranceId: String?, errorCode: Int) = finishRun(utteranceId, "unavailable")
                    @Deprecated("Deprecated in Java")
                    override fun onError(utteranceId: String?) = finishRun(utteranceId, "unavailable")
                })
                val queued = waiting.toList()
                waiting.clear()
                queued.forEach { it() }
            }
        }
    }

    /** Stops speech and frees the engine (activity destroyed). */
    fun dispose() {
        channel.setMethodCallHandler(null)
        finishAll("stopped")
        tts?.stop()
        tts?.shutdown()
        tts = null
        ready = false
        failed = false
        waiting.clear()
    }
}
