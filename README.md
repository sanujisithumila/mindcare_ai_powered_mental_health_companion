# 🧠 MindCare - AI-Powered Mental Health Companion

An AI-powered mental health support mobile application that provides 24/7 emotional support, stress monitoring, and professional counseling access for students.

## ✨ Features

### 🤖 **AI Emotional Chatbot**
- Personalized conversations based on your mood and stress levels
- Crisis detection with emergency support recommendations
- Smart follow-ups for exams, events, and wellness check-ins
- CBT-based guidance and coping strategies

### 📊 **Mental Health Monitoring**
- Dynamic stress and anxiety questionnaires
- Daily mood tracking with emoji logging
- Private digital journaling with emotional insights
- Weekly analytics and behavioral trends

### 👨‍⚕️ **Professional Counseling**
- Browse and book certified counselors
- Integrated video sessions via Google Meet
- Secure online payments (Stripe)
- Session history and progress tracking

### 📚 **Wellness Resources**
- Meditation and mindfulness guides
- Therapy tutorials and sleep improvement content
- Multilingual support (English, Sinhala, Tamil)
- Progress tracking and achievements

---

## 🚀 Quick Start

### Prerequisites
- Flutter SDK (3.0+)
- Firebase account
- Android Studio / VS Code

### Installation

```bash
# Clone the repository
git clone https://github.com/yourusername/mindcare.git
cd mindcare

# Install dependencies
flutter pub get

# Configure Firebase
# Add your google-services.json to android/app/
# Add your GoogleService-Info.plist to ios/Runner/

# Run the app
flutter run
```

### Firebase Setup

1. Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
2. Enable Authentication, Firestore, and Cloud Messaging
3. Download and add configuration files
4. Update `lib/config/firebase_config.dart` with your credentials

---

## 📱 App Structure

```
lib/
├── main.dart
├── config/
│   └── firebase_config.dart
├── screens/
│   ├── auth/
│   ├── home/
│   ├── chatbot/
│   ├── booking/
│   ├── resources/
│   └── profile/
├── services/
│   ├── auth_service.dart
│   ├── firestore_service.dart
│   ├── ai_service.dart
│   └── notification_service.dart
├── models/
└── widgets/
```

---

## 🛠️ Tech Stack

- **Framework**: Flutter
- **Language**: Dart
- **Backend**: Firebase (Firestore, Auth, FCM, Storage)
- **AI/ML**: Custom sentiment analysis & semantic processing
- **Payment**: Stripe API
- **Video**: Google Meet integration
- **State Management**: Provider / Riverpod

---

## 📖 Usage

1. **Sign Up**: Create your account
2. **Initial Assessment**: Complete baseline questionnaires
3. **Daily Check-ins**: Log your mood and thoughts
4. **Chat with AI**: Get instant emotional support
5. **Book Counselor**: Schedule professional sessions when needed
6. **Explore Resources**: Access curated wellness content
7. **Track Progress**: Monitor your mental health journey

---

## 🔒 Privacy & Security

- End-to-end encryption for sensitive data
- Secure authentication protocols
- HIPAA-compliant data handling
- User data ownership and deletion rights
- No third-party data sharing

---

## 🤝 Contributing

Contributions are welcome! Please read our [Contributing Guidelines](CONTRIBUTING.md) before submitting PRs.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 📞 Support

- **Email**: support@mindcare.app
- **Issues**: [GitHub Issues](https://github.com/yourusername/mindcare/issues)
- **Documentation**: [Wiki](https://github.com/yourusername/mindcare/wiki)

### Crisis Resources
- **National Suicide Prevention Lifeline**: 1-800-273-8255
- **Crisis Text Line**: Text HOME to 741741

---

## ⚠️ Disclaimer

MindCare provides emotional support but is **not a substitute for professional medical advice**. Always consult qualified healthcare providers for mental health concerns.

---

**Made with ❤️ for mental wellness**
