# 🚀 Quick Start Guide

## Run the Complete Project

Simply execute:
```bash
./run_full_project.sh
```

## What This Script Does

### 1️⃣ **Auto-detects your Mac's IP address**
   - Finds your local network IP
   - Updates Flutter app configuration automatically

### 2️⃣ **Starts the AI Backend Server**
   - Launches Python Flask server on port 5001
   - Loads the Hugging Face AI model
   - Waits 15 seconds for model to initialize

### 3️⃣ **Detects All Connected Devices**
   - Checks for USB-connected real phone
   - Checks for running Android emulators

### 4️⃣ **Starts Emulator (if needed)**
   - If no emulator is running, automatically starts one
   - Waits 30 seconds for emulator to boot

### 5️⃣ **Launches App on ALL Devices**
   - **Real Phone**: Uses your Mac's IP (e.g., 172.26.3.131:5001)
   - **Emulator**: Uses emulator IP (10.0.2.2:5001)
   - Runs both simultaneously in background

### 6️⃣ **Keeps Everything Running**
   - Backend server stays active
   - Both apps run in parallel
   - Press `Ctrl+C` to stop everything

### 7️⃣ **Clean Shutdown**
   - Stops backend server
   - Stops both Flutter apps
   - Cleans up all processes

---

## Example Output

```
🚀 SafeScan QR - Starting Full Project
========================================

📡 Getting your Mac's IP address...
✅ Mac IP: 172.26.3.131

🔧 Updating backend URL in Flutter app...
✅ Backend URL updated to: http://172.26.3.131:5001/scan

🤖 Starting AI Backend Server...
⏳ Waiting for backend to load AI model (15 seconds)...
✅ Backend running on http://172.26.3.131:5001 (PID: 12345)

📱 Checking for connected devices...
Found 3 connected devices:
  IN2015 (mobile) • aa66f2b2 • android-arm64  • Android 13
  sdk gphone64 arm64 (emulator) • emulator-5554 • android-arm64
  macOS (desktop) • macos • darwin-x64 • macOS 15.5

📱 Launching on real phone (Device: aa66f2b2)
📱 Launching on emulator (Device: emulator-5554)

✅ App launched on all available devices!
📊 Backend running at: http://172.26.3.131:5001
Press Ctrl+C to stop all processes
```

---

## Requirements

- ✅ Flutter SDK installed
- ✅ Python 3.8+ installed
- ✅ Backend dependencies installed (`pip3 install flask flask-cors transformers torch`)
- ✅ Real phone connected via USB (optional)
- ✅ Android emulator created (optional)
- ✅ Mac and phone on same WiFi network

---

## Troubleshooting

### Script won't run
```bash
chmod +x run_full_project.sh
```

### Backend fails to start
```bash
cd backend
pip3 install flask flask-cors transformers torch
```

### No devices detected
- **For real phone**: Enable USB debugging in Developer Options
- **For emulator**: Create one with Android Studio or `flutter emulators`

### App can't connect to backend
- Make sure Mac and phone are on the same WiFi
- Check firewall settings (allow port 5001)
- Verify backend is running: `curl http://localhost:5001/`

---

## Manual Control

If you want to run components separately:

### Start Backend Only
```bash
cd backend
python3 app.py
```

### Start Flutter on Phone Only
```bash
flutter run -d aa66f2b2
```

### Start Flutter on Emulator Only
```bash
flutter run -d emulator-5554
```

---

## Stop Everything

Press `Ctrl+C` in the terminal where the script is running.

The script will automatically:
- Stop the backend server
- Stop both Flutter apps
- Clean up all processes

---

**That's it! One command to rule them all! 🎉**
