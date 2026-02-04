# 🛡️ SafeScan QR - AI-Powered QR Code Security Scanner

A Flutter mobile application that uses AI to detect malicious QR codes and protect users from phishing, malware, and other security threats.

---

## 📋 Table of Contents
- [Overview](#overview)
- [Architecture](#architecture)
- [Project Flow](#project-flow)
- [Features](#features)
- [Tech Stack](#tech-stack)
- [Installation](#installation)
- [Usage](#usage)
- [Security Analysis](#security-analysis)
- [Project Structure](#project-structure)

---

## 🎯 Overview

SafeScan QR is a comprehensive security solution that scans QR codes and analyzes their content using:
- **AI/ML Model**: Hugging Face Transformers for malicious URL detection
- **Rule-Based Analysis**: 18+ security checks including phishing, typosquatting, and suspicious patterns
- **Firebase Integration**: User authentication and scan history
- **Multi-language Support**: English and Urdu
- **Child Mode**: Simplified interface for younger users

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                     SAFESCAN QR APP                         │
│                    (Flutter Mobile)                         │
└─────────────────────────────────────────────────────────────┘
                            │
                            │ Scan QR Code
                            ▼
┌─────────────────────────────────────────────────────────────┐
│                    QR CODE SCANNER                          │
│                  (mobile_scanner)                           │
└─────────────────────────────────────────────────────────────┘
                            │
                            │ Extract URL/Content
                            ▼
┌─────────────────────────────────────────────────────────────┐
│                  SECURITY SERVICE                           │
│              (lib/services/security_service.dart)           │
│                                                             │
│  ┌─────────────────────────────────────────────────────┐  │
│  │  RULE-BASED ANALYSIS (18 Checks)                    │  │
│  │  • URL Shortener Detection                          │  │
│  │  • Executable File Detection (.apk, .exe)           │  │
│  │  • Suspicious Parameters (password, token)          │  │
│  │  • IP Address Check                                 │  │
│  │  • High Entropy Domain                              │  │
│  │  • HTTPS Validation                                 │  │
│  │  • Phishing Keywords                                │  │
│  │  • Typosquatting Detection                          │  │
│  │  • Port Analysis                                    │  │
│  │  • Subdomain Count                                  │  │
│  │  • Redirect Detection                               │  │
│  │  • Content Type Detection (WiFi, Email, Payment)    │  │
│  └─────────────────────────────────────────────────────┘  │
│                            │                                │
│                            │ Send URL for AI Analysis       │
│                            ▼                                │
│  ┌─────────────────────────────────────────────────────┐  │
│  │         HTTP REQUEST TO BACKEND                     │  │
│  │         POST http://YOUR_IP:5001/scan               │  │
│  └─────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
                            │
                            │ JSON: {"url": "..."}
                            ▼
┌─────────────────────────────────────────────────────────────┐
│                   BACKEND SERVER                            │
│                  (Python Flask)                             │
│                  backend/app.py                             │
│                                                             │
│  ┌─────────────────────────────────────────────────────┐  │
│  │     AI MODEL (Hugging Face Transformers)            │  │
│  │     Model: kmack/malicious-url-detection            │  │
│  │                                                      │  │
│  │     • Text Classification Pipeline                  │  │
│  │     • Trained on malicious URL dataset              │  │
│  │     • Returns: benign/malicious + confidence        │  │
│  └─────────────────────────────────────────────────────┘  │
│                            │                                │
│                            │ AI Prediction                  │
│                            ▼                                │
│  ┌─────────────────────────────────────────────────────┐  │
│  │         JSON RESPONSE                               │  │
│  │  {                                                  │  │
│  │    "status": "Safe/DANGER",                        │  │
│  │    "is_safe": true/false,                          │  │
│  │    "confidence": 95.5,                             │  │
│  │    "label": "benign/malicious",                    │  │
│  │    "scan_time_ms": 45.2                            │  │
│  │  }                                                  │  │
│  └─────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
                            │
                            │ Return AI Result
                            ▼
┌─────────────────────────────────────────────────────────────┐
│              SECURITY SERVICE (Continued)                   │
│                                                             │
│  ┌─────────────────────────────────────────────────────┐  │
│  │     COMBINE RESULTS                                 │  │
│  │     • Rule-based score (0-100)                      │  │
│  │     • AI prediction + confidence                    │  │
│  │     • Final risk assessment                         │  │
│  └─────────────────────────────────────────────────────┘  │
│                            │                                │
│                            ▼                                │
│  ┌─────────────────────────────────────────────────────┐  │
│  │     SCAN RESULT                                     │  │
│  │     • Status: Safe/Suspicious/Dangerous             │  │
│  │     • Risk Score: 0-100                             │  │
│  │     • Risk Factors: List of detected threats        │  │
│  │     • Metadata: AI confidence, content type, etc.   │  │
│  └─────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
                            │
                            │ Display Result
                            ▼
┌─────────────────────────────────────────────────────────────┐
│                  RESULT SCREEN                              │
│                                                             │
│  ┌─────────────────────────────────────────────────────┐  │
│  │  🟢 SAFE (0-39)                                     │  │
│  │  🟡 SUSPICIOUS (40-69)                              │  │
│  │  🔴 DANGEROUS (70-100)                              │  │
│  │                                                      │  │
│  │  • Show risk factors                                │  │
│  │  • Display AI confidence                            │  │
│  │  • Action buttons (Open URL, Report, Share)         │  │
│  └─────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
                            │
                            │ Save to History
                            ▼
┌─────────────────────────────────────────────────────────────┐
│                  FIREBASE FIRESTORE                         │
│                                                             │
│  • User authentication (Firebase Auth)                      │
│  • Scan history storage                                     │
│  • User preferences                                         │
└─────────────────────────────────────────────────────────────┘
```

---

## 🔄 Project Flow

### 1️⃣ User Authentication Flow
```
Start App
    │
    ▼
Check Onboarding
    │
    ├─── Not Complete ──→ Onboarding Screen ──→ Mark Complete
    │                                               │
    ▼                                               ▼
Check Firebase Auth
    │
    ├─── Not Logged In ──→ Login/Signup Screen ──→ Firebase Auth
    │                                                   │
    ▼                                                   ▼
Dashboard Screen ←──────────────────────────────────────┘
```

### 2️⃣ QR Code Scanning Flow
```
Dashboard
    │
    ▼
Tap "Scan QR"
    │
    ▼
Camera Permission
    │
    ├─── Denied ──→ Show Permission Dialog
    │
    ▼
Open Camera Scanner
    │
    ▼
Detect QR Code
    │
    ▼
Extract Content
    │
    ├─── URL ──────────┐
    ├─── WiFi ─────────┤
    ├─── Email ────────┤
    ├─── Phone ────────┤
    ├─── Payment ──────┤
    └─── Text ─────────┤
                       │
                       ▼
              Security Analysis
                       │
                       ▼
              Show Result Screen
                       │
                       ├─── Safe ──→ Green UI
                       ├─── Suspicious ──→ Yellow UI
                       └─── Dangerous ──→ Red UI
                       │
                       ▼
              Save to History (Firebase)
```

### 3️⃣ Security Analysis Flow
```
Receive URL/Content
    │
    ▼
Detect Content Type
    │
    ├─── Non-URL (WiFi, Email, etc.) ──→ Basic Safety Check ──→ Return Result
    │
    ▼
URL Validation
    │
    ├─── Invalid ──→ Return Dangerous
    │
    ▼
Rule-Based Analysis (Parallel)
    │
    ├─── Check 1: URL Shortener ──→ +25 risk
    ├─── Check 2: Executable File ──→ +40 risk
    ├─── Check 3: Suspicious Params ──→ +20 risk
    ├─── Check 4: IP Address ──→ +30 risk
    ├─── Check 5: High Entropy ──→ +15 risk
    ├─── Check 6: No HTTPS ──→ +20 risk
    ├─── Check 7: Phishing Keywords ──→ +25 risk
    ├─── Check 8: Typosquatting ──→ +35 risk
    ├─── Check 9: Long Domain ──→ +10 risk
    ├─── Check 10: Non-standard Port ──→ +15 risk
    ├─── Check 11: Too Many Subdomains ──→ +10 risk
    └─── Check 12: Redirects ──→ +10 risk
    │
    ▼
Calculate Rule-Based Score (0-100)
    │
    ▼
Send to AI Backend (HTTP POST)
    │
    ├─── Network Error ──→ Continue with rule-based only
    │
    ▼
AI Model Prediction
    │
    ├─── Malicious (>70% confidence) ──→ Force Dangerous
    ├─── Suspicious (40-70% confidence) ──→ Escalate Status
    └─── Safe (>80% confidence) ──→ Add AI confirmation
    │
    ▼
Combine Scores
    │
    ├─── Final Score ≥ 70 ──→ DANGEROUS
    ├─── Final Score ≥ 40 ──→ SUSPICIOUS
    └─── Final Score < 40 ──→ SAFE
    │
    ▼
Return ScanResult
    │
    ├─── Status (Safe/Suspicious/Dangerous)
    ├─── Risk Score (0-100)
    ├─── Risk Factors (List of threats)
    └─── Metadata (AI confidence, content type, etc.)
```

### 4️⃣ Backend AI Processing Flow
```
Flask Server Running (Port 5001)
    │
    ▼
Receive POST /scan
    │
    ▼
Extract URL from JSON
    │
    ├─── No URL ──→ Return 400 Error
    │
    ▼
Load AI Model (Hugging Face Transformers)
    │
    ├─── Model: kmack/malicious-url-detection
    │
    ▼
Run Text Classification
    │
    ├─── Input: URL string
    ├─── Process: Tokenization → Model Inference
    └─── Output: Label + Confidence Score
    │
    ▼
Parse Result
    │
    ├─── Label: "benign" or "malicious"
    └─── Score: 0.0 to 1.0 (confidence)
    │
    ▼
Format Response
    │
    ├─── is_safe: boolean
    ├─── confidence: percentage (0-100)
    ├─── status: "Safe" or "DANGER"
    ├─── label: original model label
    └─── scan_time_ms: processing time
    │
    ▼
Return JSON Response (200 OK)
```

---

## ✨ Features

### 🔐 Security Features
- **AI-Powered Detection**: Uses Hugging Face Transformers for malicious URL detection
- **18+ Rule-Based Checks**: Comprehensive security analysis
- **Real-time Scanning**: Instant QR code detection and analysis
- **Multi-Content Support**: URLs, WiFi, Email, Phone, Payment, Text
- **Offline Capability**: Rule-based analysis works without internet

### 👤 User Features
- **Firebase Authentication**: Secure login/signup
- **Scan History**: Track all scanned QR codes
- **Child Mode**: Simplified interface for kids
- **Dark Mode**: Eye-friendly theme
- **Multi-language**: English and Urdu support
- **Educational Content**: Learn about QR security

### 📊 Analysis Features
- **Risk Scoring**: 0-100 scale with color-coded results
- **Detailed Reports**: List all detected threats
- **AI Confidence**: Show model prediction confidence
- **Metadata**: Content type, redirects, scan time

---

## 🛠️ Tech Stack

### Frontend (Flutter)
- **Framework**: Flutter 3.0+
- **Language**: Dart
- **State Management**: Provider
- **QR Scanner**: mobile_scanner
- **HTTP Client**: http package
- **UI**: Material Design 3, Google Fonts
- **Storage**: SharedPreferences
- **Authentication**: Firebase Auth
- **Database**: Cloud Firestore

### Backend (Python)
- **Framework**: Flask
- **AI/ML**: Hugging Face Transformers
- **Model**: kmack/malicious-url-detection
- **CORS**: flask-cors
- **Port**: 5001

### Firebase Services
- **Authentication**: Email/Password
- **Database**: Cloud Firestore
- **Hosting**: Firebase Hosting (optional)

---

## 📦 Installation

### Prerequisites
- Flutter SDK (3.0+)
- Python 3.8+
- Firebase Account
- Mac/Linux/Windows

### Step 1: Clone Repository
```bash
git clone <repository-url>
cd SafeScan-QR
```

### Step 2: Install Flutter Dependencies
```bash
flutter pub get
```

### Step 3: Install Python Dependencies
```bash
cd backend
pip3 install flask flask-cors transformers torch
cd ..
```

### Step 4: Configure Firebase
1. Create a Firebase project at https://console.firebase.google.com
2. Enable Authentication (Email/Password)
3. Enable Cloud Firestore
4. Download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
5. Place them in respective platform folders

### Step 5: Update Backend URL
The script will auto-detect your IP, but you can manually update:
```dart
// lib/services/security_service.dart
static const String AI_API_URL = "http://YOUR_IP:5001/scan";
```

---

## 🚀 Usage

### Quick Start (Recommended)
```bash
./run_full_project.sh
```

This script will:
1. Detect your Mac's IP address
2. Update backend URL automatically
3. Start the AI backend server
4. Let you choose device (Phone/Emulator)
5. Launch the Flutter app

### Manual Start

#### Start Backend
```bash
cd backend
python3 app.py
```

#### Start Flutter App
```bash
# For real phone
flutter run -d <device-id>

# For emulator
flutter run
```

---

## 🔍 Security Analysis

### Risk Score Calculation
```
Total Risk Score = Rule-Based Score + AI Adjustment

Rule-Based Checks:
• URL Shortener: +25
• Executable File: +40
• Suspicious Parameters: +20
• IP Address: +30
• High Entropy: +15
• No HTTPS: +20
• Phishing Keywords: +25
• Typosquatting: +35
• Long Domain: +10
• Non-standard Port: +15
• Too Many Subdomains: +10
• Redirects: +10

AI Adjustment:
• If AI detects malicious with >70% confidence: Force Dangerous
• If AI detects malicious with 40-70% confidence: Escalate to Suspicious
• If AI detects safe with >80% confidence: Add confirmation

Final Status:
• 0-39: Safe (Green)
• 40-69: Suspicious (Yellow)
• 70-100: Dangerous (Red)
```

### Detected Threats
1. **Phishing**: Fake login pages, credential theft
2. **Malware**: APK files, executables
3. **Typosquatting**: Fake domains (paypa1.com)
4. **URL Shorteners**: Hidden destinations
5. **Suspicious Parameters**: Password, token in URL
6. **IP-based URLs**: Direct IP addresses
7. **No HTTPS**: Unencrypted connections
8. **High Entropy**: Random domain names
9. **Redirects**: Multiple redirections
10. **Non-standard Ports**: Unusual port numbers

---

## 📁 Project Structure

```
SafeScan-QR/
│
├── lib/
│   ├── main.dart                    # App entry point
│   ├── screens/
│   │   ├── onboarding/              # Onboarding screens
│   │   ├── auth/                    # Login/Signup
│   │   ├── dashboard/               # Main dashboard
│   │   ├── scanner/                 # QR scanner
│   │   ├── result/                  # Scan results
│   │   └── history_screen.dart      # Scan history
│   ├── services/
│   │   ├── security_service.dart    # Security analysis
│   │   ├── auth_service.dart        # Firebase auth
│   │   └── history_service.dart     # History management
│   ├── models/
│   │   └── scan_result.dart         # Data models
│   ├── providers/
│   │   ├── theme_provider.dart      # Theme management
│   │   ├── language_provider.dart   # Localization
│   │   └── child_mode_provider.dart # Child mode
│   └── constants/
│       └── security_keywords.dart   # Security patterns
│
├── backend/
│   ├── app.py                       # Flask server
│   └── pythonanywhere_app.py        # Deployment version
│
├── assets/
│   ├── models/                      # ML models
│   └── logo.png                     # App logo
│
├── android/                         # Android config
├── ios/                             # iOS config
│
├── run_full_project.sh              # Main launcher script
├── pubspec.yaml                     # Flutter dependencies
└── README.md                        # This file
```

---

## 🎯 How It Works

### 1. QR Code Detection
The app uses `mobile_scanner` package to access the device camera and detect QR codes in real-time. When a QR code is detected, the content is extracted.

### 2. Content Type Detection
The security service first identifies what type of content the QR code contains:
- URL (http/https)
- WiFi credentials (WIFI:T:WPA;S:...)
- Email (mailto:)
- Phone (tel:)
- Payment (upi://)
- Plain text

### 3. Security Analysis
For URLs, the app performs two types of analysis:

**A. Rule-Based Analysis (Local)**
- Runs 18+ security checks
- Detects patterns like phishing keywords, typosquatting, suspicious parameters
- Calculates risk score (0-100)
- Works offline

**B. AI Analysis (Backend)**
- Sends URL to Flask backend
- AI model analyzes URL using machine learning
- Returns prediction with confidence score
- Requires internet connection

### 4. Result Combination
The app combines both analyses:
- Takes the higher risk score
- AI can override rule-based decision if confidence is high
- Provides detailed breakdown of all detected threats

### 5. User Action
Based on the result:
- **Safe**: User can proceed with confidence
- **Suspicious**: User is warned to be cautious
- **Dangerous**: User is strongly advised not to proceed

---

## 🔧 Configuration

### Backend URL Configuration
For **Real Phone** (same WiFi):
```dart
static const String AI_API_URL = "http://192.168.1.X:5001/scan";
```

For **Android Emulator**:
```dart
static const String AI_API_URL = "http://10.0.2.2:5001/scan";
```

For **iOS Simulator**:
```dart
static const String AI_API_URL = "http://localhost:5001/scan";
```

### Firebase Configuration
Update `firebase_options.dart` with your Firebase project credentials.

---

## 📱 Supported Platforms
- ✅ Android (6.0+)
- ✅ iOS (11.0+)
- ⚠️ Web (limited camera support)

---

## 🤝 Contributing
Contributions are welcome! Please follow these steps:
1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Open a Pull Request

---

## 📄 License
This project is licensed under the MIT License.

---

## 👨‍💻 Developer
Built with ❤️ using Flutter and AI

---

## 🆘 Troubleshooting

### Backend Not Starting
```bash
# Check if port 5001 is in use
lsof -i :5001

# Kill existing process
kill -9 <PID>

# Restart backend
cd backend && python3 app.py
```

### Phone Not Detected
```bash
# Check ADB connection
adb devices

# Restart ADB
adb kill-server
adb start-server
```

### AI Model Not Loading
```bash
# Install dependencies
pip3 install transformers torch

# Clear cache and retry
rm -rf ~/.cache/huggingface
```

---

## 📞 Support
For issues and questions, please open an issue on GitHub.

---

**Stay Safe! Scan Smart! 🛡️**
