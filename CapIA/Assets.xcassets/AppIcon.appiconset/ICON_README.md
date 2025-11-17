# App Icon Generation

## Quick Icon Generation

To generate the app icon, you have several options:

### Option 1: Using Python (Recommended)
```bash
# Install Pillow if not already installed
pip3 install Pillow

# Run the generation script
python3 generate_icon.py
```

### Option 2: Using Online Tools
1. Visit: https://www.appicon.co/
2. Upload a 1024x1024 PNG image
3. Download the generated icon set

### Option 3: Design in Figma/Sketch
Create a 1024x1024 icon with:
- **Background**: Gradient from dark blue (#1a1a4a) to purple (#6a34cc)
- **Center Circle**: Gradient blue circle (380px radius)
- **Brain Icon**: White brain symbol in upper portion
- **Camera Icon**: White camera symbol in lower portion
- **Style**: Liquid glass effect with subtle glow

### Option 4: Use SF Symbols (Temporary)
For development, you can temporarily use SF Symbols:
1. Open the project in Xcode
2. Select Assets.xcassets
3. Right-click AppIcon → Remove
4. Create new AppIcon and use SF Symbol "brain.head.profile" + "camera.fill"

## Design Specifications

- **Size**: 1024x1024px
- **Format**: PNG (no transparency for iOS)
- **Background**: Gradient blue to purple
- **Elements**:
  - Brain icon (representing AI/Learning)
  - Camera icon (representing capture functionality)
  - Liquid glass aesthetic
  - Subtle glow effects

## Color Palette
- Primary Blue: #4DB8FF
- Deep Blue: #1a1a4a
- Purple: #6a34cc
- White: #FFFFFF (for icons)

## Notes
- The icon should work well at all sizes (from 20x20 to 1024x1024)
- Test visibility on both light and dark backgrounds
- Ensure the design is recognizable at small sizes
