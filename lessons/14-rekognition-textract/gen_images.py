from PIL import Image, ImageDraw, ImageFont
import os

# Pillow (если PIL не установлен): python3 -m pip install pillow
# [додумка модели: стандартная команда установки; в исходном прогоне PIL уже стоял (Homebrew python3.12, PIL 12.3.0)].
# Каталог ~/lesson14 создаётся здесь, до первого save: без него первый
# запуск на чистой машине падает с FileNotFoundError.
os.makedirs(os.path.expanduser("~/lesson14"), exist_ok=True)

# --- shapes.png: synthetic shapes, no people, no PII ---
img = Image.new("RGB", (800, 600), "white")
d = ImageDraw.Draw(img)
d.ellipse([100, 100, 300, 300], fill="red")          # red circle
d.rectangle([450, 100, 650, 300], fill="blue")       # blue square
d.polygon([(400, 500), (250, 350), (550, 350)], fill="green")  # green triangle
img.save(os.path.expanduser("~/lesson14/shapes.png"))

# --- document.png: 4 lines of printed synthetic text ---
# NOTE (round 6): the reference document.png is rendered with the macOS-only
# font /System/Library/Fonts/Supplemental/Arial.ttf (Arial 48). On any other
# OS the try/except below falls back to the default font, so the generated
# document.png differs and its sha256 will NOT match the reference
# c3a390ac6298468dcce43f3df97f218d5385bae7c7b9cb9bc330f55add83a4fb.
# Generation logic is intentionally untouched; only this note was added.
doc = Image.new("RGB", (1000, 600), "white")
dd = ImageDraw.Draw(doc)
try:
    font = ImageFont.truetype("/System/Library/Fonts/Supplemental/Arial.ttf", 48)
    print("font: Arial 48")
except Exception as e:
    font = ImageFont.load_default()
    print("font fallback default:", e)
lines = [
    "Serverless computing lets developers",
    "run code without managing servers.",
    "You pay only for the time your code",
    "actually runs.",
]
y = 80
for line in lines:
    dd.text((60, y), line, fill="black", font=font)
    y += 100
doc.save(os.path.expanduser("~/lesson14/document.png"))
print("done")
