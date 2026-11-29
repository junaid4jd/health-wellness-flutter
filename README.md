# 🏥 Personal Health & Wellness App

A comprehensive Flutter mobile application for managing personal health, medicine reminders, health
monitoring, sleep tracking, GPS safety features, and doctor-patient communication.

## ✨ Features

### 1. 💊 Medicine Reminder

- Add unlimited medicines with custom schedules
- Multiple daily reminders with specific times
- Automatic quantity tracking and low stock alerts
- Mark doses as taken/missed/skipped
- Medicine adherence statistics
- Find nearby pharmacies with Google Maps integration
- Direct links to pharmacy apps for ordering

### 2. 🩺 Health Monitoring

- **Blood Pressure Tracking**: Log systolic, diastolic, and pulse
- **Blood Sugar Tracking**: Fasting, Post-Prandial, and Random readings
- Instant danger alerts for abnormal readings
- Color-coded severity indicators (Normal/Caution/Danger)
- Interactive charts and graphs (Daily/Weekly/Monthly views)
- Health statistics and trends
- Export reports as PDF/CSV

### 3. 😴 Sleep Tracking

- Manual sleep log entry (bedtime and wake-up time)
- Sleep quality rating (1-5 stars)
- Sleep pattern analysis and statistics
- Average sleep duration and consistency score
- Personalized sleep improvement tips
- Calendar view of sleep history

### 4. 📍 GPS & Safety

- Real-time location sharing with family/caregivers
- Privacy controls (choose who sees your location)
- Background location updates
- **SOS Emergency Button**:
    - Sends SMS with location to emergency contacts
    - Push notifications to contacts with app
    - Includes Google Maps link
    - Auto-dial option
- SOS history log

### 5. 💬 Doctor-Patient Chat

- Real-time secure messaging with doctors
- Image sharing (test reports, prescriptions)
- Share health data directly in chat (BP, Sugar, Sleep logs)
- Generate and share complete health PDF reports
- Doctor connection management
- Unread message indicators

### 6. 👥 Three User Roles

- **Patient**: Access all health features
- **Doctor**: Chat with patients, view shared health data
- **Admin**: Approve doctor registration requests

## 🛠️ Technologies Used

- **Frontend**: Flutter 3.x
- **Backend**: Firebase
    - Firebase Authentication
    - Cloud Firestore
    - Firebase Storage
    - Firebase Cloud Messaging
    - Cloud Functions (optional)
- **State Management**: Provider
- **Local Storage**: Hive + SharedPreferences
- **Maps**: Google Maps Flutter
- **Charts**: fl_chart
- **Notifications**: Flutter Local Notifications

## 📋 Prerequisites

- Flutter SDK (3.0+)
- Dart SDK (2.18+)
- Android Studio / Xcode
- Firebase Account
- Google Maps API Key

## 🚀 Setup Instructions

### 1. Clone the Repository

```bash
git clone https://github.com/junaid4jd/health-wellness-flutter.git
cd health-wellness-flutter
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Firebase Setup

#### Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project
3. Enable the following services:
    - Authentication (Email/Password + Google Sign-In)
    - Cloud Firestore
    - Firebase Storage
    - Cloud Messaging

#### Android Configuration

1. Add Android app in Firebase Console
2. Download `google-services.json`
3. Place it in `android/app/`
4. Update `android/app/build.gradle`:

```gradle
dependencies {
    classpath 'com.google.gms:google-services:4.3.15'
}
```

5. Add to `android/app/build.gradle`:

```gradle
apply plugin: 'com.google.gms.google-services'
```

#### iOS Configuration

1. Add iOS app in Firebase Console
2. Download `GoogleService-Info.plist`
3. Place it in `ios/Runner/`
4. Update `ios/Podfile` min iOS version to 12.0

### 4. Google Maps API Setup

#### Get API Key

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create/Select project
3. Enable **Maps SDK for Android** and **Maps SDK for iOS**
4. Create API Key

#### Android Maps Configuration

Add to `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest ...>
  <application ...>
    <meta-data
        android:name="com.google.android.geo.API_KEY"
        android:value="YOUR_API_KEY_HERE"/>
  </application>
</manifest>
```

#### iOS Maps Configuration

Add to `ios/Runner/AppDelegate.swift`:

```swift
import GoogleMaps

GMSServices.provideAPIKey("YOUR_API_KEY_HERE")
```

### 5. Permissions Configuration

#### Android (`android/app/src/main/AndroidManifest.xml`)

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_BACKGROUND_LOCATION"/>
<uses-permission android:name="android.permission.SEND_SMS"/>
<uses-permission android:name="android.permission.CALL_PHONE"/>
<uses-permission android:name="android.permission.VIBRATE"/>
<uses-permission android:name="android.permission.CAMERA"/>
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"/>
```

#### iOS (`ios/Runner/Info.plist`)

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>We need your location to share with emergency contacts and find nearby pharmacies</string>
<key>NSLocationAlwaysUsageDescription</key>
<string>We need background location access to share your location with family</string>
<key>NSCameraUsageDescription</key>
<string>We need camera access to share medical reports</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>We need photo library access to share images</string>
```

### 6. Create Firebase Configuration File

Create `lib/core/services/firebase_config.dart`:

```dart
class FirebaseConfig {
  // Add your Firebase configuration here
  // This will be initialized in main.dart
}
```

### 7. Run the App

```bash
flutter run
```

## 📱 App Architecture

```
lib/
├── main.dart                 # App entry point
├── app.dart                  # Main app widget
├── core/
│   ├── constants/           # App constants and configurations
│   ├── theme/              # App theme (light/dark)
│   ├── utils/              # Utility functions
│   └── services/           # Core services
│       ├── firebase_service.dart
│       ├── auth_service.dart
│       ├── notification_service.dart
│       ├── location_service.dart
│       └── storage_service.dart
├── models/                  # Data models
│   ├── user_model.dart
│   ├── medicine_model.dart
│   ├── health_reading_model.dart
│   ├── sleep_record_model.dart
│   ├── chat_model.dart
│   └── location_model.dart
├── providers/              # State management providers
├── screens/               # All app screens
│   ├── splash/
│   ├── onboarding/
│   ├── auth/
│   ├── home/
│   ├── medicine/
│   ├── health/
│   ├── sleep/
│   ├── location/
│   ├── chat/
│   └── admin/
└── widgets/              # Reusable widgets
    └── common/
```

## 🔐 User Roles

### Patient

- Complete access to all health features
- Medicine management
- Health monitoring
- Sleep tracking
- Location sharing & SOS
- Chat with doctors

### Doctor

- View patient list
- Chat with patients
- View shared health data
- Provide medical advice

### Admin

- Approve/Reject doctor registration requests
- Manage user accounts
- System monitoring

## 🎨 UI/UX Features

- Modern Material Design 3
- Light and Dark mode support
- Smooth animations and transitions
- Intuitive navigation
- Accessibility support
- Responsive design for all screen sizes

## 🔔 Notifications

- Medicine reminders at scheduled times
- Missed dose reminders (30 min after)
- Low stock alerts (3 days before)
- Abnormal health reading alerts
- SOS emergency notifications
- New message notifications

## 📊 Data Storage

### Firestore Collections Structure

```
users/{userId}
  - profile
  - medicines/{medicineId}
  - healthReadings/{readingId}
  - sleepRecords/{recordId}
  - sosHistory/{sosId}

doctorRequests/{requestId}
connections/{connectionId}
chats/{chatId}
  - messages/{messageId}
```

## 🔒 Security & Privacy

- Secure Firebase Authentication
- Role-based access control
- End-to-end encrypted chat
- Privacy-controlled location sharing
- HIPAA-compliant data handling
- Secure data storage

## 🧪 Testing

```bash
# Run unit tests
flutter test

# Run integration tests
flutter test integration_test
```

## 📦 Build for Production

### Android APK

```bash
flutter build apk --release
```

### Android App Bundle

```bash
flutter build appbundle --release
```

### iOS

```bash
flutter build ios --release
```

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License.

## 📞 Support

For support, email [your-email@example.com](mailto:your-email@example.com)

## 🎯 Future Enhancements

- [ ] Integration with wearable devices
- [ ] AI-powered health insights
- [ ] Telemedicine video calls
- [ ] Medication interaction checker
- [ ] Multi-language support
- [ ] Voice-based data entry
- [ ] Apple Health / Google Fit integration
- [ ] Prescription scanning (OCR)
- [ ] Medicine price comparison

---

**Made with ❤️ using Flutter**
# health-wellness-flutter
