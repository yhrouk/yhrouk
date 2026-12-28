
#!/usr/bin/env bash

set -e

USERNAME="yhrouk"
AVATAR_URL="https://github.com/${USERNAME}.png"
IMAGE="avatar.png"

curl -fsSL "$AVATAR_URL" -o "$IMAGE"

python - <<'PY'
from PIL import Image
from pathlib import Path
import re

# Configuration
WIDTH = 80
CHARS = " .:-=+*#%@"

# Convert image to grayscale
image = Image.open("avatar.png").convert("L")

width, height = image.size
new_height = max(1, int((height / width) * WIDTH * 0.45))

image = image.resize((WIDTH, new_height))

# Generate ASCII art
pixels = list(image.getdata())

ascii_art = "".join(
    CHARS[pixel * (len(CHARS) - 1) // 255]
    for pixel in pixels
)

portrait = "\n".join(
    ascii_art[i:i + WIDTH]
    for i in range(0, len(ascii_art), WIDTH)
)

# Terminal-style output
output = f"""yhrouk@dev:~$ whoami

{portrait}

Youssef Hrouk
AI & Data Science
Machine Learning | Deep Learning | Computer Vision
"""

print(output)

# Update GitHub README
readme = Path("README.md")
content = readme.read_text(encoding="utf-8")

start = "<!-- AVATAR:START -->"
end = "<!-- AVATAR:END -->"

block = f"{start}\n```text\n{output}```\n{end}"

if start in content and end in content:
    content = re.sub(
        re.escape(start) + r".*?" + re.escape(end),
        lambda _: block,
        content,
        flags=re.DOTALL
    )
else:
    heading = "## 03. Live Feed"

    if heading in content:
        content = content.replace(
            heading, heading + "\n\n" + block, 1
        )
    else:
        content += "\n\n" + block + "\n"

readme.write_text(content, encoding="utf-8")

print("README.md successfully updated!")
PY

rm -f "$IMAGE"
