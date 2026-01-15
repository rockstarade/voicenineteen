# Quick Setup Guide - VoiceNineteen

## ⚡ Fast Track (15 Minutes)

### 1. Create Xcode Project (2 min)
```
1. Open Xcode
2. File → New → Project
3. iOS → App
4. Name: VoiceNineteen
5. Interface: SwiftUI
6. Language: Swift
7. Save to this directory
```

### 2. Add Source Files (3 min)
```
1. Drag the "VoiceNineteen" folder into Xcode
2. ✅ Copy items if needed
3. ✅ Create groups
4. Click Add
```

### 3. Configure Capabilities (2 min)
```
1. Select project → Signing & Capabilities
2. + Capability → In-App Purchase
3. + Capability → Sign in with Apple
```

### 4. Add Microphone Permission (2 min)
```
1. Select Info.plist
2. Add row: "Privacy - Microphone Usage Description"
3. Value: "We need access to your microphone to record your voice"
```

### 5. Setup StoreKit Testing (3 min)
```
1. File → New → File → StoreKit Configuration File
2. Name: Products.storekit
3. + Add Subscription (3 times):
   - com.voicenineteen.weekly ($6.99, 1 week)
   - com.voicenineteen.monthly ($19.99, 1 month)
   - com.voicenineteen.yearly ($59.99, 1 year)
4. Product → Scheme → Edit Scheme → Run → Options
5. StoreKit Configuration: Products.storekit
```

### 6. Build & Run (1 min)
```
1. Select iPhone simulator
2. Cmd + R
3. Test the app!
```

## 🎯 What Works Right Now

✅ **Complete UI** - All screens ready
✅ **Voice Recording** - AVFoundation integrated
✅ **Navigation Flow** - Login → Recording → Paywall → Main
✅ **StoreKit Integration** - Purchases ready (local testing)
✅ **Mock Authentication** - Sign in works (no backend needed yet)

## 🔧 What Needs Configuration

### Before App Store:
1. **Real Authentication**
   - Add Firebase or Supabase
   - Replace mock auth in `AuthService.swift`

2. **App Store Connect**
   - Create actual in-app purchases
   - Update product IDs if needed

3. **Assets**
   - Add app icon
   - Add launch screen

### For Production:
1. Backend API for voice analysis
2. Cloud storage for recordings
3. Analytics integration
4. Crash reporting

## 📱 Testing Checklist

Quick test of each feature:

- [ ] Sign up with email → Should go to welcome screen
- [ ] Record 3 voice prompts → Should show progress
- [ ] Complete recording → Should go to paywall
- [ ] View subscription options → Should see 3 tiers
- [ ] "Purchase" subscription → Should unlock main app
- [ ] Navigate tabs → Home, Recordings, Profile
- [ ] Sign out → Should return to login

## 🚀 Next Steps

### Immediate (Today):
1. Create Xcode project
2. Add all files
3. Test on simulator
4. Customize colors/branding

### This Week:
1. Test on physical device
2. Add app icon and branding
3. Set up Firebase/Supabase auth
4. Create App Store Connect listing

### Before Launch:
1. Configure real in-app purchases
2. Add privacy policy
3. Add terms of service
4. Submit for App Store review

## 💡 Pro Tips

1. **Test voice recording on device** - Simulator has limited audio
2. **Use sandbox accounts** - Create in App Store Connect for testing
3. **Start simple** - Launch with core features, add more later
4. **Follow the pattern** - Umax model: engage → invest → paywall

## 🎨 Quick Customization

### Change Colors:
Edit `VoiceNineteen/Utils/Extensions/Color+Extensions.swift`

### Change Prompts:
Edit `VoiceNineteen/Core/VoiceRecording/Recording.swift`

### Change Pricing:
Edit both:
- `Products.storekit` (testing)
- App Store Connect (production)

## 📊 Success Metrics to Track

- Sign up conversion rate
- Recording completion rate (all 3 prompts)
- Paywall → purchase conversion
- Subscription retention (weekly → monthly)

Target: 5-10% conversion from free to paid

## 🆘 Common Issues

**Issue**: Can't record audio
**Fix**: Add microphone permission in Info.plist

**Issue**: Products not loading
**Fix**: Check StoreKit file is selected in scheme settings

**Issue**: Build errors
**Fix**: Clean build folder (Cmd + Shift + K)

---

**You're ready to build! Open Xcode and follow Step 1.** 🎉
