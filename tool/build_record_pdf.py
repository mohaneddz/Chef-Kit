"""Turns docs/hci/PROJECT_RECORD.md into a PDF with headless Edge.

    pip install markdown
    python tool/build_record_pdf.py
"""
import re
import subprocess
import tempfile
from pathlib import Path

import markdown

HCI = Path(__file__).resolve().parent.parent / "docs/hci"
DOCS_URL = "https://github.com/mohaneddz/Chef-Kit/blob/main/docs/hci"
EDGE = r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
STYLE = """
@page { size: A4; margin: 14mm 12mm; }
body { font-family: 'Segoe UI', sans-serif; font-size: 10pt; line-height: 1.45; color: #1c0f0d; }
h1 { font-size: 22pt; border-bottom: 3px solid #ff4c5a; padding-bottom: 6px; }
h2 { font-size: 15pt; border-bottom: 1px solid #ff4c5a; padding-bottom: 3px; margin-top: 22px; break-after: avoid; }
h3 { font-size: 12pt; margin-top: 16px; break-after: avoid; }
table { border-collapse: collapse; width: 100%; margin: 8px 0; }
th, td { border: 1px solid #e3d8cd; padding: 4px 6px; vertical-align: top; text-align: left; }
th { background: #ffedee; }
tr { break-inside: avoid; }
img { max-width: 100%; height: auto; max-height: 120mm; }
code { font-family: Consolas, monospace; font-size: 9pt; background: #f6f1ec; padding: 0 2px; }
a { color: #9b1526; text-decoration: none; }
"""
# A heading, its sentence and its table of pictures belong on one page.
PICTURE_SECTION = re.compile(
    r"(<h3[^>]*>(?:(?!</h3>).)*</h3>\s*(?:<p>(?:(?!</p>).)*</p>\s*)?"
    r"<table>\s*<tr>\s*<td>(?:(?!</table>).)*</table>)",
    re.S,
)


def main():
    text = (HCI / "PROJECT_RECORD.md").read_text(encoding="utf-8")
    missing = [path for path in re.findall(r'src="(record/[^"]+)"', text) if not (HCI / path).exists()]
    if missing:
        raise SystemExit(f"missing pictures: {missing}")

    body = markdown.markdown(text, extensions=["tables", "toc", "sane_lists"])
    body = PICTURE_SECTION.sub(r'<div style="break-inside: avoid">\1</div>', body)
    # The PDF travels on its own, so links to other documents go to the repository.
    body = re.sub(r'href="(?!#|https?:)([^"]+)"', rf'href="{DOCS_URL}/\1"', body)
    pdf = HCI / "ChefKit_HCI_Project_Record.pdf"
    page = HCI / "_record.html"
    page.write_text(
        f"<!doctype html><meta charset='utf-8'><title>ChefKit HCI project record</title>"
        f"<style>{STYLE}</style>{body}",
        encoding="utf-8",
    )
    try:
        with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as profile:
            subprocess.run(
                [EDGE, "--headless", "--disable-gpu", f"--user-data-dir={profile}",
                 "--no-pdf-header-footer", f"--print-to-pdf={pdf}", page.as_uri()],
                check=True, timeout=240, capture_output=True,
            )
    finally:
        page.unlink()
    print(pdf)


if __name__ == "__main__":
    main()
