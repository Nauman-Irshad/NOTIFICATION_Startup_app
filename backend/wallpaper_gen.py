import sys
import os
from PIL import Image, ImageDraw, ImageFont

def create_wallpaper(lines, output_path="wallpaper.png"):
    # Mobile aspect ratio (typical 1080x1920)
    width, height = 1080, 1920
    # Premium Dark Theme Background
    background_color = (18, 18, 18) 
    text_color = (255, 255, 255)
    accent_color = (187, 134, 252) # Purple accent

    img = Image.new("RGB", (width, height), color=background_color)
    d = ImageDraw.Draw(img)
    
    # Try to load a font, fallback to default
    try:
        # Common locations for fonts on Windows
        font_path = "C:\\Windows\\Fonts\\arial.ttf"
        font = ImageFont.truetype(font_path, 60)
        title_font = ImageFont.truetype(font_path, 80)
    except:
        font = ImageFont.load_default()
        title_font = ImageFont.load_default()

    # Draw Title
    d.text((100, 200), "Today's Focus", fill=accent_color, font=title_font)
    d.line((100, 300, 400, 300), fill=accent_color, width=5)

    # Draw Tasks
    y_offset = 400
    for i, line in enumerate(lines):
        d.text((100, y_offset), f"{i+1}. {line}", fill=text_color, font=font)
        y_offset += 120

    img.save(output_path)
    return os.path.abspath(output_path)

if __name__ == "__main__":
    if len(sys.argv) > 1:
        task_lines = sys.argv[1:]
        path = create_wallpaper(task_lines)
        print(f"WALLPAPER_CREATED:{path}")
