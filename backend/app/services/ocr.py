"""Reads text from a screenshot using Tesseract OCR.
Privacy: the image is processed in memory only. It is never saved and the
extracted text is never logged."""
import io
import os
import re
import shutil

import pytesseract
from PIL import Image, ImageOps, ImageStat

_DEFAULT_PATHS = [
    r"C:\Program Files\Tesseract-OCR\tesseract.exe",
    r"C:\Program Files (x86)\Tesseract-OCR\tesseract.exe",
]


class OcrUnavailable(Exception):
    pass


class OcrBadImage(Exception):
    pass


def _configure() -> None:
    cmd = os.environ.get("TESSERACT_CMD")
    if not cmd and not shutil.which("tesseract"):
        for p in _DEFAULT_PATHS:
            if os.path.exists(p):
                cmd = p
                break
    if cmd:
        pytesseract.pytesseract.tesseract_cmd = cmd


def available() -> bool:
    _configure()
    try:
        pytesseract.get_tesseract_version()
        return True
    except Exception:
        return False


def _prepare(img: Image.Image) -> Image.Image:
    img = ImageOps.exif_transpose(img).convert("L")
    # Dark-mode chats (light text on dark background) read badly: invert them.
    if ImageStat.Stat(img).mean[0] < 110:
        img = ImageOps.invert(img)
    # Small screenshots need enlarging for accurate reading.
    if img.width < 1000:
        scale = 1000 / img.width
        img = img.resize((1000, max(1, int(img.height * scale))), Image.LANCZOS)
    return ImageOps.autocontrast(img)


def _clean(text: str) -> str:
    text = text.replace("\x0c", "")
    text = re.sub(r"[ \t]+", " ", text)
    text = re.sub(r"\n{3,}", "\n\n", text)
    return text.strip()


def extract_text(data: bytes) -> str:
    _configure()
    try:
        img = Image.open(io.BytesIO(data))
        img.load()
    except Exception:
        raise OcrBadImage("This file is not a readable image.")
    img = _prepare(img)
    try:
        text = pytesseract.image_to_string(img, lang="eng")
    except pytesseract.TesseractNotFoundError:
        raise OcrUnavailable(
            "Screenshot reading is not set up on the server. Install Tesseract OCR and restart the server."
        )
    return _clean(text)
