# VoiceNineteen - Architecture Overview

## 🎯 App Flow Diagram

```
┌─────────────────────────────────────────────────────────────┐
│                      APP LAUNCH                              │
│                         ↓                                    │
│                  RootView (Router)                           │
└─────────────────────────────────────────────────────────────┘
                          │
                          ├─→ Not Authenticated? ──→ LoginView/SignUpView
                          │                                │
                          │                                ↓
                          │                         AuthViewModel
                          │                                │
                          │                                ↓
                          ├─→ Not Onboarded? ──→ OnboardingCoordinator
                          │                                │
                          │                                ├─→ WelcomeView
                          │                                ├─→ VoiceRecordingView (Prompt 1)
                          │                                ├─→ VoiceRecordingView (Prompt 2)
                          │                                ├─→ VoiceRecordingView (Prompt 3)
                          │                                └─→ CompletionView
                          │
                          ├─→ Not Premium? ──→ PaywallView
                          │                        │
                          │                        ├─→ BlurredResults
                          │                        ├─→ Subscription Options
                          │                        └─→ StoreKitManager
                          │
                          └─→ Has Premium ──→ MainTabView
                                                   │
                                                   ├─→ HomeView
                                                   ├─→ RecordingsListView
                                                   └─→ ProfileView
```

## 🏗️ Architecture Pattern: MVVM

### View
- SwiftUI views (UI only)
- Observes ViewModel state
- Sends user actions to ViewModel

### ViewModel
- ObservableObject
- Manages UI state (@Published properties)
- Calls Service/Manager for business logic
- Updates UI reactively

### Model
- Data structures (User, Recording, etc.)
- Codable for persistence
- Business logic-free

### Service/Manager
- Business logic
- API calls
- Data persistence
- No UI knowledge

## 📦 Module Breakdown

### Core/Authentication
```
┌──────────────────┐
│   LoginView      │──observes──┐
└──────────────────┘            │
                                │
┌──────────────────┐            │
│  AuthViewModel   │←───────────┘
│  @Published:     │
│  - isAuth        │
│  - currentUser   │──calls──┐
│  - isLoading     │         │
└──────────────────┘         │
                             │
                   ┌─────────▼────────┐
                   │   AuthService    │
                   │  - signUp()      │
                   │  - login()       │
                   │  - signOut()     │
                   └──────────────────┘
                             │
                             ├─→ Firebase/Supabase
                             └─→ UserDefaults (temp)
```

### Core/VoiceRecording
```
┌──────────────────────┐
│ VoiceRecordingView   │──observes──┐
└──────────────────────┘            │
                                    │
┌──────────────────────┐            │
│ RecordingViewModel   │←───────────┘
│ @Published:          │
│ - currentPrompt      │──uses──┐
│ - recordings         │        │
│ - progress           │        │
└──────────────────────┘        │
                                │
                      ┌─────────▼──────────┐
                      │   VoiceRecorder    │
                      │  - startRecording()│
                      │  - stopRecording() │
                      │  - playRecording() │
                      └────────────────────┘
                                │
                                └─→ AVFoundation
```

### Core/Payment
```
┌──────────────────┐
│   PaywallView    │──observes──┐
└──────────────────┘            │
                                │
                   ┌────────────▼────────────┐
                   │  StoreKitManager        │
                   │  @Published:            │
                   │  - products             │
                   │  - purchasedProductIDs  │
                   │  Methods:               │
                   │  - loadProducts()       │
                   │  - purchase()           │
                   │  - restorePurchases()   │
                   └─────────────────────────┘
                                │
                                └─→ StoreKit 2
```

## 🔄 Data Flow

### Authentication Flow
```
User Action (Login)
    ↓
LoginView
    ↓
AuthViewModel.login(email, password)
    ↓
AuthService.login(email, password) → Backend API
    ↓
Success: User object
    ↓
AuthViewModel.currentUser = user
AuthViewModel.isAuthenticated = true
    ↓
RootView detects change → Navigate to OnboardingCoordinator
```

### Voice Recording Flow
```
User taps Record
    ↓
VoiceRecordingView
    ↓
VoiceRecorder.startRecording()
    ↓
AVAudioRecorder starts
    ↓
User taps Stop
    ↓
VoiceRecorder.stopRecording() → Returns Recording
    ↓
RecordingViewModel.completeCurrentPrompt(recording)
    ↓
RecordingViewModel.currentPromptIndex++
    ↓
VoiceRecordingView updates (new prompt)
    ↓
After 3 prompts: RecordingViewModel.isComplete = true
    ↓
OnboardingCoordinator → Show CompletionView
    ↓
User continues → hasCompletedOnboarding = true
    ↓
RootView → Navigate to PaywallView
```

### Purchase Flow
```
User selects subscription
    ↓
PaywallView
    ↓
StoreKitManager.purchase(product)
    ↓
StoreKit 2 shows payment sheet
    ↓
User confirms (Face ID / Touch ID)
    ↓
Transaction verified
    ↓
StoreKitManager.purchasedProductIDs updated
    ↓
hasPremium = true (AppStorage)
    ↓
RootView detects change → Navigate to MainTabView
```

## 💾 State Management

### App-Wide State (@EnvironmentObject)
- **AuthViewModel**: Authentication state
- **StoreKitManager**: Purchase state

### Screen-Local State (@StateObject)
- **RecordingViewModel**: Recording onboarding progress
- **VoiceRecorder**: Active recording state

### Persistent State (@AppStorage)
- **hasCompletedOnboarding**: Bool
- **hasPremium**: Bool

### User Defaults (Manual)
- **authToken**: String
- **currentUser**: Data (encoded User)

## 🔐 Security Architecture

### Current (Development)
```
Auth Token → UserDefaults (⚠️ Not secure for production)
User Data → UserDefaults
```

### Production (Required)
```
Auth Token → Keychain (Encrypted)
User Data → Secure enclave
API Calls → HTTPS + Certificate Pinning
Receipts → Server-side validation
```

## 🚀 Deployment Architecture

### Development
```
Xcode → iOS Simulator
       → Physical Device (via USB)

StoreKit Testing:
- Local Products.storekit file
- No backend required
```

### Production
```
Xcode → Archive → App Store Connect → TestFlight → App Store

Backend Stack:
┌─────────────┐
│   iOS App   │
└──────┬──────┘
       │
       ├─→ Firebase/Supabase (Auth, Database)
       ├─→ Cloud Storage (Voice recordings)
       └─→ Your API (Voice analysis, features)
```

## 📊 Performance Considerations

### Voice Recording
- Max file size: ~10MB per recording
- Format: M4A (AAC compression)
- Sample rate: 44.1kHz
- Storage: Local documents directory

### Memory Management
- Recordings loaded on-demand
- Audio player released when not in use
- AVAudioRecorder deallocated after stop

### Network
- Auth requests: Minimal (JWT tokens)
- Recording uploads: Background URLSession
- StoreKit: Apple handles all networking

## 🔧 Extension Points

### Easy to Add:
1. **More Recording Prompts** - Edit `Recording.swift`
2. **Custom Colors** - Edit `Color+Extensions.swift`
3. **Additional Tabs** - Add to `MainTabView.swift`
4. **Analytics** - Add in ViewModels
5. **Push Notifications** - Add capability + service

### Requires Backend:
1. **Voice Analysis** - Send recordings to ML service
2. **Social Features** - User profiles, sharing
3. **Cloud Sync** - Cross-device recordings
4. **Leaderboards** - User rankings

## 🎯 Design Principles

1. **SwiftUI First** - Modern, declarative UI
2. **MVVM Pattern** - Clear separation of concerns
3. **Reactive State** - Combine + @Published
4. **Native APIs** - AVFoundation, StoreKit 2
5. **Single Source of Truth** - One place per state
6. **Composition** - Small, reusable components

## 📱 Supported iOS Versions

- **Minimum**: iOS 17.0
- **Recommended**: iOS 17.0+
- **StoreKit 2**: iOS 15.0+ (but using iOS 17 features)
- **SwiftUI**: iOS 17.0 (latest APIs)

## 🔄 State Persistence

```
App Launch
    ↓
Check @AppStorage values:
    - hasCompletedOnboarding
    - hasPremium
    ↓
Check AuthViewModel:
    - isAuthenticated (from UserDefaults token)
    ↓
RootView routes based on state
```

---

**This architecture follows best practices from:**
- Apple's Human Interface Guidelines
- SwiftUI best practices
- StoreKit 2 patterns
- Successful apps like Umax, Rizz GPT
