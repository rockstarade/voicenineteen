# Voice Nineteen iOS App - Project Structure

## App Flow
```
App Launch
    ↓
Login/Sign Up Screen
    ↓
Voice Recording Onboarding (Multi-step)
    ↓
Paywall Screen (Blur results until paid)
    ↓
Main App (Premium Features)
```

## Project Architecture

### 1. App Structure
```
VoiceNineteen/
├── App/
│   ├── VoiceNineteenApp.swift          # Main app entry point
│   └── AppDelegate.swift                 # App lifecycle
│
├── Core/
│   ├── Authentication/
│   │   ├── AuthViewModel.swift
│   │   ├── AuthService.swift
│   │   └── Models/User.swift
│   │
│   ├── VoiceRecording/
│   │   ├── VoiceRecorder.swift
│   │   ├── AudioPlayer.swift
│   │   ├── RecordingViewModel.swift
│   │   └── Models/Recording.swift
│   │
│   ├── Payment/
│   │   ├── PaywallViewModel.swift
│   │   ├── StoreKitManager.swift
│   │   └── Models/SubscriptionProduct.swift
│   │
│   └── Networking/
│       ├── APIClient.swift
│       └── NetworkError.swift
│
├── Views/
│   ├── Authentication/
│   │   ├── LoginView.swift
│   │   ├── SignUpView.swift
│   │   └── Components/
│   │       ├── CustomTextField.swift
│   │       └── SocialLoginButton.swift
│   │
│   ├── Onboarding/
│   │   ├── OnboardingCoordinator.swift
│   │   ├── WelcomeView.swift
│   │   ├── VoiceRecordingView.swift
│   │   ├── RecordingPromptView.swift
│   │   └── RecordingProgressView.swift
│   │
│   ├── Paywall/
│   │   ├── PaywallView.swift
│   │   ├── SubscriptionOptionCard.swift
│   │   └── BlurredResultsView.swift
│   │
│   └── Main/
│       ├── MainTabView.swift
│       ├── HomeView.swift
│       ├── ProfileView.swift
│       └── SettingsView.swift
│
├── Utils/
│   ├── Extensions/
│   │   ├── Color+Extensions.swift
│   │   ├── View+Extensions.swift
│   │   └── String+Extensions.swift
│   │
│   ├── Constants.swift
│   └── HapticManager.swift
│
└── Resources/
    ├── Assets.xcassets
    ├── Fonts/
    └── Info.plist
```

## Key Features Implementation

### 1. Authentication (Login Area)
- Email/Password login
- Social logins (Apple, Google)
- Sign up flow
- Session management

**Files needed:**
- `LoginView.swift` - Login UI
- `SignUpView.swift` - Registration UI
- `AuthViewModel.swift` - Authentication logic
- `AuthService.swift` - Backend API calls

### 2. Voice Recording Onboarding
Multiple prompts (like Umax's multi-step selfies):
- Prompt 1: "Say hello and introduce yourself"
- Prompt 2: "Read this sentence: [custom text]"
- Prompt 3: "Tell us about your day"

**Files needed:**
- `VoiceRecordingView.swift` - Main recording screen
- `RecordingPromptView.swift` - Individual prompt UI
- `VoiceRecorder.swift` - AVFoundation recording logic
- `RecordingViewModel.swift` - State management

### 3. Paywall (After Recording)
Show blurred results until payment (like Umax)

**Subscription tiers:**
- Weekly: $6.99/week
- Monthly: $19.99/month
- Yearly: $59.99/year (Save 76%)

**Files needed:**
- `PaywallView.swift` - Paywall UI
- `StoreKitManager.swift` - Purchase handling
- `SubscriptionProduct.swift` - Product models

### 4. Main App
Premium features unlocked after payment

**Files needed:**
- `MainTabView.swift` - Tab navigation
- `HomeView.swift` - Main dashboard
- Feature views based on your app's purpose

## Tech Stack Details

### SwiftUI
- Modern declarative UI
- MVVM architecture pattern
- Combine for reactive programming

### AVFoundation
```swift
import AVFoundation

class VoiceRecorder: ObservableObject {
    private var audioRecorder: AVAudioRecorder?
    private var audioPlayer: AVAudioPlayer?

    // Record, play, save audio
}
```

### StoreKit 2
```swift
import StoreKit

class StoreKitManager: ObservableObject {
    @Published var products: [Product] = []

    func loadProducts() async { ... }
    func purchase(_ product: Product) async { ... }
}
```

### Firebase/Supabase Auth
```swift
// For user authentication
// Store recordings metadata
// User session management
```

## Development Phases

### Phase 1: Project Setup (Day 1)
- Create Xcode project
- Set up folder structure
- Add dependencies (SPM)
- Configure Firebase/Supabase

### Phase 2: Authentication (Day 1-2)
- Build login UI
- Implement auth logic
- Add social logins
- Session persistence

### Phase 3: Voice Recording (Day 2-3)
- AVFoundation setup
- Recording UI
- Multi-prompt flow
- Save recordings

### Phase 4: Paywall (Day 3-4)
- StoreKit integration
- Paywall design
- Purchase flow
- Receipt validation

### Phase 5: Main App (Day 4-5)
- Tab navigation
- Main features
- Profile/settings
- Polish & testing

## Design System

### Colors
```swift
extension Color {
    static let primaryAccent = Color(hex: "007AFF")
    static let background = Color(hex: "F5F5F7")
    static let cardBackground = Color.white
    static let textPrimary = Color.black
    static let textSecondary = Color.gray
}
```

### Typography
- SF Pro (System font)
- Headlines: .largeTitle, .title
- Body: .body
- Captions: .caption

### Spacing
- xs: 4px
- sm: 8px
- md: 16px
- lg: 24px
- xl: 32px

## Next Steps

1. ✅ Create Xcode project in this directory
2. Set up folder structure
3. Install dependencies via SPM:
   - Firebase iOS SDK
   - Or Supabase Swift
4. Start with authentication flow
5. Build voice recording
6. Implement paywall
7. Create main app features

## Notes
- Follow Umax pattern: multi-step → blur results → paywall
- Pricing similar to Rizz GPT: $7/week or $20-70/month
- Fast onboarding (< 2 minutes to paywall)
- Test on physical device for voice recording
