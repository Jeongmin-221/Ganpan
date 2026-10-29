import tempfile
import unittest
from pathlib import Path
from localization_resources import read_json, read_tsv, validated_translation, placeholders, plural_arguments


class ResourceValidationTests(unittest.TestCase):
    def test_native_icu_plural_parameters_remain_numeric_and_required(self):
        english = '{p0, plural, one{word} other{words}}'
        self.assertEqual(placeholders(english), {'{p0}'})
        self.assertEqual(plural_arguments(english), {'p0'})
        self.assertEqual(validated_translation('count', english, '단어 {p0}개'), '단어 {p0}개')
        with self.assertRaises(ValueError):
            validated_translation('count', english, '단어')

    def test_missing_translation_falls_back_to_english_and_is_reported(self):
        missing = []
        self.assertEqual(validated_translation('greeting', 'Hello {p0}', '', missing, 'zh-TW'), 'Hello {p0}')
        self.assertEqual(missing, [{'locale': 'zh-TW', 'key': 'greeting'}])

    def test_semantic_placeholder_loss_and_unknown_placeholders_are_rejected(self):
        for translated in ['你好', '你好 {p1}']:
            with self.assertRaises(ValueError):
                validated_translation('greeting', 'Hello {p0}', translated)
        self.assertEqual(validated_translation('m309', '{p0} {p1} to remember', '기억할 단어 {p0}개'), '기억할 단어 {p0}개')

    def test_duplicate_json_and_tsv_keys_are_rejected(self):
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / 'test.json'
            path.write_text('{"greeting":"Hello","greeting":"Hi"}', encoding='utf8')
            with self.assertRaises(ValueError):
                read_json(path)
            path = Path(folder) / 'test.tsv'
            path.write_text('key|Hello\nkey|Hi\n', encoding='utf8')
            with self.assertRaises(ValueError):
                read_tsv(path, 1)


if __name__ == '__main__':
    unittest.main()
