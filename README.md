# VoiceNineteen iOS App

A premium iOS voice recording app with multi-step onboarding and paywall monetization, inspired by successful apps like Umax, Rizz GPT, and Cal AI.

## 🎯 App Flow

```
Login/Sign Up → Voice Recording (3 prompts) → Paywall → Premium App Features
```

## ✨ Key Features

### 1. Authentication
- Email/password login
- Apple Sign In integration
- Secure session management

### 2. Voice Recording Onboarding
- 3 sequential recording prompts
- Real-time waveform visualization
- Audio quality validation
- Progress tracking

### 3. Paywall (Umax-style)
- Blurred results preview
- Multiple subscription tiers:
  - Weekly: $6.99/week
  - Monthly: $19.99/month
  - Yearly: $59.99/year (BEST VALUE)
- StoreKit 2 integration
- Restore purchases

### 4. Main App
- Tab navigation (Home, Recordings, Profile)
- Voice analysis dashboard
- Recording library
- User profile management

## 🚀 Getting Started

### Prerequisites
- macOS 13.0+ (Ventura or later)
- Xcode 15.0+
- iOS 17.0+ deployment target
- Apple Developer account (for device testing and App Store)

### Step 1: Create Xcode Project

1. Open Xcode
2. Create a new project: **File → New → Project**
3. Select **iOS → App**
4. Configure:
   - Product Name: `VoiceNineteen`
   - Organization Identifier: `com.yourcompany` (use your domain)
   - Interface: **SwiftUI**
   - Language: **Swift**
   - Include Tests: ✅
5. Save to this repository directory

### Step 2: Add Source Files

1. In Xcode, right-click the project in Navigator
2. Select **Add Files to "VoiceNineteen"**
3. Navigate to the `VoiceNineteen` folder in this repo
4. Select all folders (App, Core, Views, Utils, Resources)
5. ✅ Check "Copy items if needed"
6. ✅ Check "Create groups"
7. Click **Add**

### Step 3: Configure Capabilities

#### Enable Required Capabilities:
1. Select project in Navigator
2. Go to **Signing & Capabilities** tab
3. Add capabilities:
   - ✅ **In-App Purchase**
   - ✅ **Sign in with Apple**

#### Update Info.plist:
Add these keys (Xcode will create `Info.plist` automatically):

```xml
<key>NSMicrophoneUsageDescription</key>
<string>We need access to your microphone to record your voice</string>

<key>UIBackgroundModes</key>
<array>
    <string>audio</string>
</array>
```

To add in Xcode:
1. Select `Info.plist`
2. Click **+** to add new row
3. Type `Privacy - Microphone Usage Description`
4. Value: `We need access to your microphone to record your voice`

### Step 4: Configure StoreKit

#### Create In-App Purchases in App Store Connect:

1. Go to [App Store Connect](https://appstoreconnect.apple.com)
2. Select your app
3. Go to **Features → In-App Purchases**
4. Create 3 auto-renewable subscriptions:

**Weekly Subscription:**
- Product ID: `com.voicenineteen.weekly`
- Reference Name: `Weekly Premium`
- Subscription Duration: 1 Week
- Price: $6.99

**Monthly Subscription:**
- Product ID: `com.voicenineteen.monthly`
- Reference Name: `Monthly Premium`
- Subscription Duration: 1 Month
- Price: $19.99

**Yearly Subscription:**
- Product ID: `com.voicenineteen.yearly`
- Reference Name: `Yearly Premium`
- Subscription Duration: 1 Year
- Price: $59.99

#### Configure StoreKit Configuration File (for local testing):

1. In Xcode: **File → New → File**
2. Select **StoreKit Configuration File**
3. Name it `Products.storekit`
4. Add the 3 subscriptions with matching product IDs
5. In **Product → Scheme → Edit Scheme**
6. Select **Run → Options**
7. StoreKit Configuration: Select `Products.storekit`

### Step 5: Configure Authentication

#### Option A: Firebase (Recommended)

1. Create project at [Firebase Console](https://console.firebase.google.com)
2. Add iOS app with bundle ID
3. Download `GoogleService-Info.plist`
4. Add to Xcode project
5. Add Firebase SDK via SPM:
   - **File → Add Package Dependencies**
   - URL: `https://github.com/firebase/firebase-ios-sdk`
   - Add packages:
     - FirebaseAuth
     - FirebaseFirestore

6. Update `AuthService.swift`:
```swift
import FirebaseAuth
import FirebaseFirestore

// Implement actual Firebase auth methods
```

#### Option B: Supabase

1. Create project at [Supabase](https://supabase.com)
2. Get API URL and anon key
3. Add Supabase SDK via SPM:
   - URL: `https://github.com/supabase/supabase-swift`
4. Update `AuthService.swift` with Supabase client

### Step 6: Build & Run

1. Select your target device or simulator
2. Press **Cmd + R** to build and run
3. Test the complete flow:
   - Sign up / Log in
   - Complete voice recording (3 prompts)
   - See paywall
   - Test subscription purchase (in sandbox)

## 📁 Project Structure

```
VoiceNineteen/
├── App/
│   └── VoiceNineteenApp.swift          # Main entry point
│
├── Core/
│   ├── Authentication/                  # Auth logic
│   │   ├── AuthViewModel.swift
│   │   ├── AuthService.swift
│   │   └── User.swift
│   │
│   ├── VoiceRecording/                  # Recording logic
│   │   ├── VoiceRecorder.swift
│   │   ├── Recording.swift
│   │   └── RecordingViewModel.swift
│   │
│   └── Payment/                         # StoreKit integration
│       └── StoreKitManager.swift
│
├── Views/
│   ├── Authentication/                  # Login/Signup screens
│   ├── Onboarding/                      # Voice recording flow
│   ├── Paywall/                         # Subscription screen
│   └── Main/                            # Main app interface
│
└── Utils/                               # Helpers & extensions
```

## 🧪 Testing

### Test User Flow:
1. **Authentication**
   - Test sign up with email
   - Test login with existing account
   - Test Apple Sign In

2. **Voice Recording**
   - Grant microphone permission
   - Record all 3 prompts
   - Verify recordings are saved

3. **Paywall**
   - View subscription options
   - Test purchase (use sandbox account)
   - Test restore purchases

4. **Main App**
   - Navigate tabs
   - View recordings
   - Check profile

### Sandbox Testing:
1. Create sandbox tester in App Store Connect:
   - **Users and Access → Sandbox Testers**
2. Sign out of App Store on device
3. When prompted during purchase, use sandbox credentials

## 🎨 Customization

### Colors
Edit `Color+Extensions.swift` to change the app's color scheme:
```swift
// Current gradient: Purple to Violet
Color(hex: "667eea")  // Primary
Color(hex: "764ba2")  // Secondary
```

### Recording Prompts
Edit `Recording.swift` to customize prompts:
```swift
static let prompts = [
    RecordingPrompt(
        id: 1,
        title: "Your Title",
        instruction: "Your instruction",
        icon: "icon.name"
    ),
    // Add more prompts...
]
```

### Subscription Prices
Update in:
1. App Store Connect (production)
2. `Products.storekit` (local testing)

## 🚢 Deployment Checklist

### Before Submitting to App Store:

- [ ] Replace mock authentication with real backend (Firebase/Supabase)
- [ ] Configure actual in-app purchases in App Store Connect
- [ ] Test on physical device
- [ ] Add app icons (Assets.xcassets)
- [ ] Add launch screen
- [ ] Test all subscription tiers
- [ ] Test restore purchases
- [ ] Add analytics (optional)
- [ ] Add crash reporting (optional)
- [ ] Privacy policy URL
- [ ] Terms of service URL
- [ ] Screenshots for App Store
- [ ] App description and keywords

### Required Documentation:
- Privacy Policy (required for App Store)
- Terms of Service
- Subscription terms and auto-renewal details

## 📊 Monetization Strategy

Based on successful apps like Umax and Rizz GPT:

1. **Free to Download** - Low barrier to entry
2. **Engaging Onboarding** - Get users invested (voice recording)
3. **Strategic Paywall** - After they've put in effort
4. **Multiple Tiers** - Weekly, monthly, yearly options
5. **Value Proposition** - Show what they get (blurred results)

### Expected Conversion:
- Industry average: 2-5% free to paid
- With optimized onboarding: 5-10%
- Target weekly price: $6.99 (similar to competitors)

## 🔐 Security Notes

### Current Implementation:
⚠️ **For development only** - Uses UserDefaults for auth tokens

### Production Requirements:
1. Use **Keychain** for sensitive data
2. Implement proper **JWT validation**
3. **HTTPS only** for API calls
4. **Certificate pinning** for extra security
5. **Receipt validation** server-side

## 📱 App Store Submission

### App Information:
- **Category**: Lifestyle or Productivity
- **Age Rating**: 4+
- **Price**: Free (with in-app purchases)

### Keywords:
voice, recording, analysis, improvement, ai, premium, subscription

### Marketing:
- Focus on voice improvement benefits
- Show before/after results (if applicable)
- Highlight AI-powered features
- Emphasize privacy and security

## 🐛 Troubleshooting

### Microphone Permission Not Working:
- Check Info.plist has `NSMicrophoneUsageDescription`
- Reset simulator: Device → Erase All Content and Settings

### StoreKit Not Loading Products:
- Verify product IDs match exactly
- Check StoreKit configuration is selected in scheme
- Ensure signed in with sandbox account

### Build Errors:
- Clean build folder: Cmd + Shift + K
- Delete Derived Data: ~/Library/Developer/Xcode/DerivedData
- Restart Xcode

## 📚 Resources

- [Apple Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/)
- [StoreKit 2 Documentation](https://developer.apple.com/documentation/storekit)
- [AVFoundation Guide](https://developer.apple.com/av-foundation/)
- [SwiftUI Tutorials](https://developer.apple.com/tutorials/swiftui)

## 🤝 Support

For issues or questions:
1. Check the troubleshooting section
2. Review Apple's documentation
3. Test on physical device (not just simulator)

## 📄 License

Copyright © 2026 VoiceNineteen. All rights reserved.

---

**Ready to launch your voice app? Follow the setup steps above and start building!** 🚀
