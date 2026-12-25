import runpy
import unittest
from pathlib import Path
from urllib.parse import urlsplit, parse_qs

url = runpy.run_path(str(Path(__file__).resolve().parents[1] / 'open-office-online'))['document_url']

class HandlerTests(unittest.TestCase):
    def test_formats(self):
        for ext in ('docx','xlsx','pptx'):
            result = url('0123456789ABCDEF'*2+'!s'+'12345678123412341234123456789abc', 'Example & test.'+ext)
            parts = urlsplit(result)
            self.assertEqual(parts.netloc, 'onedrive.live.com')
            self.assertEqual(parts.path, '/personal/0123456789abcdef/_layouts/15/Doc.aspx')
            self.assertEqual(parse_qs(parts.query)['file'], ['Example & test.'+ext])
            self.assertEqual(parse_qs(parts.query)['sourcedoc'], ['{12345678-1234-1234-1234-123456789ABC}'])
    def test_invalid(self):
        for item in ('local:123','0123456789ABCDEF'*2+'!s'+'z'*32,'0123456789ABCDEF'+'0'*16+'!s'+'1'*32):
            with self.assertRaises(ValueError): url(item,'test.xlsx')
    def test_extension(self):
        with self.assertRaises(ValueError): url('0123456789ABCDEF'*2+'!s'+'1'*32,'test.exe')

    def test_unicode_and_percent(self):
        name = 'R\u00e9sum\u00e9 100% # +.docx'
        result = url('0123456789ABCDEF'*2+'!s'+'1'*32, name)
        self.assertEqual(parse_qs(urlsplit(result).query)['file'], [name])
        self.assertIn('%25', result)
