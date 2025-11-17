# Development Guide

## 🛠 Development Setup

### Prerequisites
- macOS 14.0 or later
- Xcode 16.0 or later
- iOS 18.0+ device or simulator
- Apple Developer account (for device testing)

### First Time Setup

1. **Clone the repository**
```bash
git clone https://github.com/mitre88/cap-word_ia.git
cd cap-word_ia
```

2. **Open in Xcode**
```bash
open CapIA.xcodeproj
```

3. **Configure Signing**
- Select the CapIA target
- Go to "Signing & Capabilities"
- Select your development team
- Ensure "Automatically manage signing" is checked

4. **Build and Run**
- Select your target device (iPhone iOS 18+)
- Press `⌘R` to build and run

## 📁 Project Structure

```
CapIA/
├── CapIAApp.swift              # App entry point, main configuration
├── ContentView.swift            # Root view with navigation logic
│
├── Models/                      # Data models
│   ├── Language.swift          # Language definitions and metadata
│   └── LearnedWord.swift       # Word data model with categories
│
├── Views/                       # SwiftUI views
│   ├── SplashScreenView.swift  # Animated splash with AI wallpapers
│   ├── WelcomeView.swift       # Onboarding flow
│   ├── MainTabView.swift       # Tab bar navigation
│   ├── CameraView.swift        # Camera capture interface
│   ├── ObjectSelectionView.swift # AI object selection
│   ├── CollectionView.swift    # Word collection grid
│   ├── FlashcardsView.swift    # Practice mode
│   └── ProfileView.swift       # Settings and stats
│
├── Managers/                    # Business logic
│   ├── CameraManager.swift     # AVFoundation camera
│   ├── VisionManager.swift     # Apple Vision AI
│   ├── TranslationManager.swift # Translation service
│   └── PersistenceManager.swift # Data persistence
│
├── Theme/                       # UI theming
│   └── ThemeManager.swift      # Liquid glass design system
│
└── Assets.xcassets/            # Images and colors
    └── AppIcon.appiconset/     # App icons
```

## 🏗 Architecture

### MVVM Pattern
- **Models**: Pure data structures (Language, LearnedWord)
- **Views**: SwiftUI views that observe state
- **ViewModels**: Managers as @ObservableObject

### State Management
- **AppState**: Global app state (ObservableObject)
- **@EnvironmentObject**: Shared across views
- **@StateObject**: Manager lifecycle
- **@Published**: Reactive properties

### Data Flow
```
User Action → View → Manager → Model → Persistence
                ↓
            State Update
                ↓
            View Refresh
```

## 🎨 Design System

### Liquid Glass Theme
Located in `Theme/ThemeManager.swift`

**Key Components:**
- `AnimatedGradientBackground`: Animated gradient
- `GlassCard`: Glassmorphism container
- `GlassButtonStyle`: Glass button style
- `FloatingParticles`: Particle effects

**Usage:**
```swift
VStack {
    Text("Hello")
}
.glassCard()  // Apply glass effect
```

### Color Palette
```swift
// Defined in LiquidGlassStyle
static let primaryGradient = LinearGradient(
    colors: [.blue, .purple],
    startPoint: .topLeading,
    endPoint: .bottomTrailing
)
```

### Animations
All animations use spring physics:
```swift
.spring(response: 0.6, dampingFraction: 0.8)
```

## 🤖 Apple Intelligence Integration

### Vision Framework
`VisionManager.swift` handles object recognition:

```swift
let request = VNClassifyImageRequest { request, error in
    // Handle results
}
```

**Flow:**
1. Capture image with CameraManager
2. Pass to VisionManager.analyzeImage()
3. Vision API classifies objects
4. Return top 5 results with confidence scores

### Translation
`TranslationManager.swift` handles translations:

```swift
func translate(text: String, to: Language) async -> String?
```

Currently uses dictionary-based translation. TODO: Integrate Translation framework for iOS 18+.

## 💾 Data Persistence

### Current: UserDefaults
```swift
PersistenceManager.saveToUserDefaults(words)
PersistenceManager.loadFromUserDefaults()
```

### Future: CoreData
Schema defined in `CapIA.xcdatamodeld`:
- LearnedWordEntity
- Attributes: id, englishWord, translatedWord, etc.

## 🧪 Testing

### Manual Testing Checklist
- [ ] Onboarding flow completes
- [ ] Camera captures photos
- [ ] AI recognizes common objects
- [ ] Translations appear correctly
- [ ] Flashcards swipe smoothly
- [ ] Data persists across launches
- [ ] All 10 languages selectable

### Unit Tests (TODO)
```bash
⌘U to run tests
```

### UI Tests (TODO)
```bash
⌘U to run UI tests
```

## 🐛 Debugging

### Common Issues

**Camera not working:**
- Check Info.plist camera permission
- Verify device has camera
- Check CameraManager authorization

**Vision not recognizing:**
- Ensure good lighting
- Try common objects (cup, phone, etc.)
- Check confidence threshold (currently 0.3)

**Animations laggy:**
- Test on device, not simulator
- Check for retain cycles
- Profile with Instruments

### Logging
Add debug prints:
```swift
print("🔍 Vision results: \(objects)")
print("💾 Saved \(words.count) words")
```

## 🚀 Performance

### Optimization Tips

1. **Lazy Loading** - Already implemented:
```swift
LazyVStack { ... }  // In CollectionView
LazyVGrid { ... }   // In CollectionView
```

2. **Image Optimization**
- Compress image data before saving
- Use thumbnail sizes where possible

3. **Memory Management**
- Release camera session when not needed
- Clear cached images periodically

## 📦 Dependencies

### System Frameworks
- SwiftUI
- AVFoundation (Camera)
- Vision (AI recognition)
- CoreML (Machine learning)
- Translation (Future)
- CoreData (Persistence)

### No Third-Party Dependencies
Pure Swift/SwiftUI implementation.

## 🔄 Git Workflow

### Branch Strategy
- `main` - Production ready code
- `develop` - Development branch
- `feature/*` - Feature branches

### Commit Messages
```
feat: Add flashcard swipe gestures
fix: Camera permission not requesting
docs: Update README with setup instructions
style: Improve liquid glass effect
refactor: Simplify VisionManager code
```

### Before Committing
1. Test on device
2. Check for warnings
3. Update documentation if needed
4. Run SwiftLint (if configured)

## 🔧 Xcode Tips

### Shortcuts
- `⌘R` - Build and run
- `⌘.` - Stop
- `⌘⇧K` - Clean build folder
- `⌘⌥⇧K` - Clean derived data
- `⌃I` - Auto-indent

### Swift Preview
Use `#Preview` for rapid iteration:
```swift
#Preview {
    CameraView()
        .environmentObject(AppState())
}
```

## 📚 Learning Resources

### Apple Documentation
- [Vision Framework](https://developer.apple.com/documentation/vision)
- [SwiftUI](https://developer.apple.com/documentation/swiftui)
- [AVFoundation](https://developer.apple.com/documentation/avfoundation)

### Tutorials
- WWDC Videos on Vision and ML
- SwiftUI animations tutorials
- Camera best practices

## 🤝 Contributing

### Code Style
- Use Swift 6.0 features
- Follow Apple's API design guidelines
- Add comments for complex logic
- Use meaningful variable names

### Pull Request Process
1. Create feature branch
2. Implement feature
3. Test thoroughly
4. Submit PR with description
5. Address review comments

## 📞 Support

For issues or questions:
1. Check this documentation
2. Search existing issues on GitHub
3. Create new issue with details

---

Happy coding! 🎉
