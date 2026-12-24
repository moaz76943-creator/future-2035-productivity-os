import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/languages/domain/sentence_tiles.dart';

/// The witnesses are real sentences from the corpus (ids in comments),
/// because the defect this file guards was measured there: the old
/// generator list `.!?؟।։` left the Greek question mark glued to the last
/// tile of 1,799 sentences and the Urdu and Shahmukhi stop glued in 3,191
/// and 3,195. Each language whose punctuation the census found different
/// gets its own case here, so removing one mark from the table turns
/// exactly that language's test red instead of passing on a neighbour's.
void main() {
  group('the final mark each language actually writes', () {
    test('Greek ; is the question mark, not part of the last word', () {
      // el S0006
      final el = sentenceTiles('el', 'Πού είναι το κλειδί;');
      expect(el.$1, ['Πού', 'είναι', 'το', 'κλειδί']);
      expect(el.$2, ';');
      // el S2164: a question inside the record keeps its mark, the way a
      // comma keeps the clause boundary it teaches.
      expect(sentenceTiles('el', 'Έχεις ομπρέλα; Θα βρέξει.').$1, [
        'Έχεις',
        'ομπρέλα;',
        'Θα',
        'βρέξει',
      ]);
    });

    test('Urdu and Shahmukhi end with ۔', () {
      // ur S0001, pa-Arab-PK S0001 — the same sentence, each language's
      // own words, and the mark neither of them shares with Arabic.
      final ur = sentenceTiles('ur', 'میں ایک چھوٹے گھر میں رہتا ہوں۔');
      expect(ur.$1, ['میں', 'ایک', 'چھوٹے', 'گھر', 'میں', 'رہتا', 'ہوں']);
      expect(ur.$2, '۔');
      expect(
        sentenceTiles('pa-Arab-PK', 'میں اک چھوٹے جئے گھر وچ رہندا ہاں۔').$2,
        '۔',
      );
      expect(
        sentenceTiles(
          'pa-Arab-PK',
          'میں اک چھوٹے جئے گھر وچ رہندا ہاں۔',
        ).$1.last,
        'ہاں',
      );
    });

    test('a final ; outside Greek is shown, not tidied away', () {
      // No other language ends a sentence with one in 405,000 sentences,
      // so one appearing is a content defect. A union table would hide it.
      final de = sentenceTiles('de', 'Der Zug ist hier;');
      expect(de.$1, ['Der', 'Zug', 'ist', 'hier;']);
      expect(de.$2, '');
    });

    test('Armenian keeps the question inside the word', () {
      // hy S0006: all 5,000 sentences end with ։, and ՞ sits on the
      // questioned vowel. Stripping it would erase the question.
      final hy = sentenceTiles('hy', 'Որտե՞ղ է բանալին։');
      expect(hy.$1, ['Որտե՞ղ', 'է', 'բանալին']);
      expect(hy.$2, '։');
    });

    test('danda languages, and the one Bengali full stop', () {
      expect(sentenceTiles('hi', 'मैं एक छोटे घर में रहता हूँ।').$2, '।');
      expect(sentenceTiles('ne', 'म सानो घरमा बस्छु।').$2, '।');
      // bn S1963 is the single sentence of 5,000 ending with a full stop
      // instead of the danda; tiles work for the corpus we have.
      expect(
        sentenceTiles('bn', 'গত রাতে তাপমাত্রা পাঁচ ডিগ্রিতে নেমেছিল.').$2,
        '.',
      );
      expect(sentenceTiles('bn', 'আমি একটি ছোট বাড়িতে থাকি।').$2, '।');
    });

    test('Arabic and Persian question marks, ZWNJ untouched', () {
      // fa S0001 carries ZWNJ inside خانه‌ای and می‌کنم; the space is the
      // only boundary, so no joiner can be cut.
      const fa = 'من در خانه\u200cای کوچک زندگی می\u200cکنم.';
      expect(sentenceTiles('fa', fa).$1, [
        'من',
        'در',
        'خانه\u200cای',
        'کوچک',
        'زندگی',
        'می\u200cکنم',
      ]);
      expect(sentenceTiles('ar', 'أين المفتاح؟').$2, '؟');
      expect(sentenceTiles('fa', 'کلید کجاست؟').$2, '؟');
    });

    test('internal punctuation stays where the writer put it', () {
      // es S0006: the opening ¿ belongs to the first tile.
      final es = sentenceTiles('es', '¿Dónde está la llave?');
      expect(es.$1, ['¿Dónde', 'está', 'la', 'llave']);
      expect(es.$2, '?');
      // de S0128: the comma teaches the clause boundary.
      expect(
        sentenceTiles(
          'de',
          'Wenn der Zug Verspätung hat, nehmen wir ein Taxi.',
        ).$1[4],
        'hat,',
      );
      // fr S0003 and af S0001: apostrophes are spelling, and 'n is the
      // Afrikaans article rather than n.
      expect(
        sentenceTiles(
          'fr',
          "Nous avons trois pièces dans l'appartement.",
        ).$1.last,
        "l'appartement",
      );
      expect(sentenceTiles('af', "Ek woon in 'n klein huis.").$1, [
        'Ek',
        'woon',
        'in',
        "'n",
        'klein',
        'huis',
      ]);
      // pt S0047: the clitic hyphen is one written word.
      expect(
        sentenceTiles('pt', 'Por favor, sente-se aqui.').$1[2],
        'sente-se',
      );
      // ru S0181: a spaced dash is the copula, a tile of its own.
      expect(
        sentenceTiles('ru', 'Финики и молоко — простая и полезная еда.').$1[3],
        '—',
      );
    });

    test('the table names the ideographic marks the old list never knew', () {
      // Word order stays disabled for these three and the breakdown never
      // segments them, but the table still has to agree with the generator
      // about what ends their sentences: 。 in 4,167 Japanese and about
      // 3,190 in each Chinese, ？ and ！ behind it, no Latin mark anywhere.
      expect(finalMarksOf('ja'), '。？！');
      expect(finalMarksOf('zh'), '。？！');
      expect(finalMarksOf('zh_Hant'), '。？！');
      expect(finalMarksOf('th'), '.?!');
      expect(sentenceTiles('ja', '私は小さい家に住んでいます。').$2, '。');
    });

    test('empty and mark-only input does not invent tiles', () {
      expect(sentenceTiles('de', '   ').$1, isEmpty);
      expect(sentenceTiles('de', '   ').$2, '');
      expect(sentenceTiles('el', ';').$1, isEmpty);
      expect(sentenceTiles('el', ';').$2, ';');
    });
  });

  group('what a tile is called', () {
    test('Korean eojeol and Vietnamese syllables are not words', () {
      expect(sentenceUnitOf('ko'), SentenceUnit.eojeol);
      expect(sentenceUnitOf('vi'), SentenceUnit.syllables);
      expect(sentenceUnitOf('de'), SentenceUnit.words);
      for (final lang in ['ja', 'zh', 'zh_Hant', 'th']) {
        expect(sentenceUnitOf(lang), SentenceUnit.unsegmented, reason: lang);
      }
    });
  });
}
