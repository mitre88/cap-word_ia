# CapIA 🧠📸

**Learn languages by capturing the world around you**

CapIA is a revolutionary language learning app for iOS 18+ that uses Apple Intelligence to help you learn new words by simply taking photos of objects around you. Point, shoot, and learn!

## ✨ Features

### 🎯 AI-Powered Object Recognition
- Instant object identification using Apple's Vision framework
- On-device processing with Apple Intelligence
- High accuracy recognition for everyday objects

### 📸 Camera-First Learning
- Beautiful, intuitive camera interface with AR-like targeting
- Real-time object detection and classification
- Smooth animations and haptic feedback

### 🎴 Interactive Stickers
- Transform photos into interactive learning stickers
- Beautiful liquid glass design inspired by iOS 26
- Organize by categories: Food, Drinks, Animals, Objects, and more

### 🧠 Smart Flashcards
- AI-powered spaced repetition system
- Swipe-based flashcard interface
- Track mastery levels: New → Learning → Familiar → Mastered

### 🌍 Multi-Language Support
- Learn 10+ languages including:
  - Spanish (Español)
  - French (Français)
  - German (Deutsch)
  - Italian (Italiano)
  - Portuguese (Português)
  - Japanese (日本語)
  - Korean (한국어)
  - Chinese (中文)
  - Russian (Русский)
  - Arabic (العربية)

### 🎨 Liquid Glass UI Design
- Modern glassmorphism design system
- Smooth animations and transitions
- Beautiful gradient backgrounds
- Floating particle effects

### 🔊 Real-World Sounds
- Sound effects for enhanced learning
- Audio pronunciations (coming soon)
- Haptic feedback for interactions

## 🛠 Technical Stack

- **Language**: Swift 6.0
- **Framework**: SwiftUI
- **Minimum iOS**: 18.0
- **AI/ML**:
  - Vision Framework for object recognition
  - CoreML for custom models
  - Translation API for multi-language support
- **Persistence**: CoreData + UserDefaults
- **Architecture**: MVVM (Model-View-ViewModel)

## 📱 App Structure

```
CapIA/
├── CapIAApp.swift           # App entry point
├── ContentView.swift         # Main navigation
├── Models/
│   ├── Language.swift        # Language definitions
│   └── LearnedWord.swift     # Word data model
├── Views/
│   ├── SplashScreenView.swift    # AI Wallpapers splash
│   ├── WelcomeView.swift         # Onboarding
│   ├── MainTabView.swift         # Tab navigation
│   ├── CameraView.swift          # Camera capture
│   ├── ObjectSelectionView.swift # Object selection
│   ├── CollectionView.swift      # Word collection
│   ├── FlashcardsView.swift      # Practice mode
│   └── ProfileView.swift         # Profile & settings
├── Managers/
│   ├── CameraManager.swift       # Camera control
│   ├── VisionManager.swift       # AI object recognition
│   ├── TranslationManager.swift  # Translation service
│   └── PersistenceManager.swift  # Data persistence
└── Theme/
    └── ThemeManager.swift        # Liquid glass theme

```

## 🚀 Getting Started

### Prerequisites
- macOS 14.0+ with Xcode 16.0+
- iOS 18.0+ device or simulator
- Apple Developer account (for on-device testing)

### Installation

1. Clone the repository:
```bash
git clone https://github.com/mitre88/cap-word_ia.git
cd cap-word_ia
```

2. Open the project:
```bash
open CapIA.xcodeproj
```

3. Select your development team in Xcode:
   - Go to project settings
   - Select "Signing & Capabilities"
   - Choose your development team

4. Build and run:
   - Select a target device (iPhone with iOS 18+)
   - Press ⌘R to build and run

### Required Permissions

The app requires the following permissions:
- **Camera**: To capture photos of objects
- **Photo Library**: To save learning stickers (optional)

These are configured in `Info.plist` with user-friendly descriptions.

## 🎯 Usage

1. **Onboarding**: Select your target language
2. **Capture**: Point camera at objects and tap to capture
3. **Learn**: Review AI-identified objects and translations
4. **Practice**: Use flashcards to reinforce learning
5. **Track**: Monitor your progress in the profile

## 🏗 Architecture

### MVVM Pattern
- **Models**: Data structures (LearnedWord, Language)
- **Views**: SwiftUI views with animations
- **ViewModels**: Managers (@ObservableObject classes)

### Key Components

#### CameraManager
Handles AVFoundation camera session, photo capture, and preview layer.

#### VisionManager
Uses Vision framework to:
- Classify objects in images
- Categorize objects by type
- Return confidence scores

#### TranslationManager
Translates English words to target languages using:
- Translation framework (iOS 18+)
- Fallback dictionary for common words

#### PersistenceManager
Manages data persistence with:
- CoreData for structured storage
- UserDefaults for preferences
- Automatic save and load

## 🎨 Design System

### Liquid Glass Theme
- **Glassmorphism**: Frosted glass effect with `.ultraThinMaterial`
- **Gradients**: Smooth color transitions
- **Animations**: Spring-based physics animations
- **Blur Effects**: Multiple blur levels for depth

### Color Palette
- Primary: Cyan to Blue gradient
- Accent: Various category colors
- Background: Dark blue to purple gradient

## 🔮 Future Enhancements

- [ ] Speech recognition for pronunciation practice
- [ ] Augmented Reality mode
- [ ] Social features (share collections)
- [ ] Advanced AI models for better recognition
- [ ] Offline translation support
- [ ] Widget for home screen
- [ ] Apple Watch companion app
- [ ] iCloud sync across devices

## 📄 License

This project is available for educational and personal use.

## 👨‍💻 Developer

Created for iOS 18+ with Swift 6.0 and Apple Intelligence.

## 🙏 Acknowledgments

- Apple Vision Framework
- Apple Translation API
- SwiftUI
- SF Symbols

---

**Made with ❤️ using Apple Intelligence and SwiftUI**

*CapIA - Capture, Learn, Master*
