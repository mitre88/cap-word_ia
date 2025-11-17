#!/usr/bin/env python3
"""
Generate CapIA app icon
Beautiful gradient icon with brain and camera symbols
"""

from PIL import Image, ImageDraw, ImageFont
import math

def create_app_icon():
    """Create a beautiful app icon for CapIA"""
    # Create 1024x1024 image
    size = 1024
    img = Image.new('RGB', (size, size), '#1a1a4a')
    draw = ImageDraw.Draw(img)

    # Create gradient background
    for y in range(size):
        # Gradient from dark blue to purple
        r = int(26 + (y / size) * 80)  # 26 to 106
        g = int(26 + (y / size) * 26)  # 26 to 52
        b = int(74 + (y / size) * 130) # 74 to 204
        draw.rectangle([(0, y), (size, y+1)], fill=(r, g, b))

    # Draw outer glow circle
    center = size // 2
    for i in range(10, 0, -1):
        radius = 380 + (i * 10)
        alpha = int(30 / i)
        draw.ellipse(
            [center - radius, center - radius, center + radius, center + radius],
            fill=None,
            outline=(100, 200, 255, alpha),
            width=5
        )

    # Draw main circle background
    circle_radius = 380
    draw.ellipse(
        [center - circle_radius, center - circle_radius,
         center + circle_radius, center + circle_radius],
        fill=(50, 80, 150, 180)
    )

    # Draw inner gradient circle
    circle_radius = 360
    for r in range(circle_radius, 0, -2):
        opacity = int(255 * (r / circle_radius))
        color = (
            int(100 + (1 - r/circle_radius) * 100),
            int(150 + (1 - r/circle_radius) * 50),
            int(255)
        )
        draw.ellipse(
            [center - r, center - r, center + r, center + r],
            fill=color,
            outline=None
        )

    # Draw brain icon (simplified)
    brain_y_offset = -80
    brain_size = 200

    # Brain outline
    draw.ellipse(
        [center - brain_size//2, center - brain_size//2 + brain_y_offset,
         center + brain_size//2, center + brain_size//2 + brain_y_offset],
        outline=(255, 255, 255),
        width=15
    )

    # Brain hemisphere division
    draw.line(
        [(center, center - brain_size//2 + brain_y_offset),
         (center, center + brain_size//2 + brain_y_offset)],
        fill=(255, 255, 255),
        width=8
    )

    # Brain curves (simplified gyri)
    for offset in [-60, -20, 20, 60]:
        draw.arc(
            [center - brain_size//4 + offset, center - brain_size//3 + brain_y_offset,
             center + brain_size//4 + offset, center + brain_size//3 + brain_y_offset],
            start=0,
            end=180,
            fill=(255, 255, 255),
            width=8
        )

    # Draw camera icon below
    camera_y_offset = 120
    camera_size = 120

    # Camera body
    draw.rounded_rectangle(
        [center - camera_size, center - camera_size//3 + camera_y_offset,
         center + camera_size, center + camera_size//2 + camera_y_offset],
        radius=15,
        fill=(255, 255, 255),
        outline=None
    )

    # Camera lens
    lens_radius = 50
    draw.ellipse(
        [center - lens_radius, center - lens_radius + camera_y_offset,
         center + lens_radius, center + lens_radius + camera_y_offset],
        fill=(100, 200, 255)
    )

    # Lens inner circle
    inner_lens = 30
    draw.ellipse(
        [center - inner_lens, center - inner_lens + camera_y_offset,
         center + inner_lens, center + inner_lens + camera_y_offset],
        fill=(50, 150, 255)
    )

    # Camera flash
    flash_size = 25
    draw.ellipse(
        [center + camera_size - 50, center - camera_size//3 + camera_y_offset + 20,
         center + camera_size - 50 + flash_size, center - camera_size//3 + camera_y_offset + 20 + flash_size],
        fill=(255, 200, 100)
    )

    # Save the icon
    img.save('CapIA/Assets.xcassets/AppIcon.appiconset/icon-1024.png', 'PNG')
    print("✅ App icon generated successfully!")
    print("📍 Location: CapIA/Assets.xcassets/AppIcon.appiconset/icon-1024.png")

if __name__ == '__main__':
    try:
        create_app_icon()
    except Exception as e:
        print(f"❌ Error generating icon: {e}")
        print("\n💡 Note: This script requires Pillow (PIL)")
        print("   Install it with: pip install Pillow")
