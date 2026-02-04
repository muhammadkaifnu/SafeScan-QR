#!/bin/bash

# SafeScan QR - Full Project Launcher
# This script starts both backend and Flutter app

echo "🚀 SafeScan QR - Starting Full Project"
echo "========================================"

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Step 1: Get Mac IP Address
echo -e "\n${BLUE}📡 Getting your Mac's IP address...${NC}"
MAC_IP=$(ifconfig | grep "inet " | grep -v 127.0.0.1 | head -1 | awk '{print $2}')

if [ -z "$MAC_IP" ]; then
    echo -e "${RED}❌ Could not detect IP address${NC}"
    exit 1
fi

echo -e "${GREEN}✅ Mac IP: $MAC_IP${NC}"

# Step 2: Update Flutter backend URL
echo -e "\n${BLUE}🔧 Updating backend URL in Flutter app...${NC}"
sed -i '' "s|static const String AI_API_URL = \"http://.*:5001/scan\";|static const String AI_API_URL = \"http://$MAC_IP:5001/scan\";|g" lib/services/security_service.dart
echo -e "${GREEN}✅ Backend URL updated to: http://$MAC_IP:5001/scan${NC}"

# Step 3: Start Backend Server
echo -e "\n${BLUE}🤖 Starting AI Backend Server...${NC}"
cd backend
python3 app.py > ../backend.log 2>&1 &
BACKEND_PID=$!
cd ..

echo -e "${YELLOW}⏳ Waiting for backend to load AI model (15 seconds)...${NC}"
sleep 15

# Check if backend is running
if ps -p $BACKEND_PID > /dev/null; then
    echo -e "${GREEN}✅ Backend running on http://$MAC_IP:5001 (PID: $BACKEND_PID)${NC}"
else
    echo -e "${RED}❌ Backend failed to start. Check backend.log${NC}"
    exit 1
fi

# Step 4: Check for connected devices
echo -e "\n${BLUE}📱 Checking for connected devices...${NC}"
flutter devices

# Step 5: Get real phone device ID
PHONE_ID=$(flutter devices | grep "mobile" | grep -v "Chrome" | awk '{print $5}' | tr -d '•' | head -1)

# Step 6: Check if emulator is running
EMULATOR_RUNNING=$(flutter devices | grep "emulator" | wc -l)

# Step 7: Start emulator if not running
if [ $EMULATOR_RUNNING -eq 0 ]; then
    echo -e "\n${YELLOW}📱 No emulator running. Starting emulator...${NC}"
    
    # Get available emulators
    AVAILABLE_EMULATORS=$(flutter emulators | grep "•" | awk '{print $2}' | head -1)
    
    if [ -z "$AVAILABLE_EMULATORS" ]; then
        echo -e "${YELLOW}⚠️  No emulators found. Skipping emulator launch.${NC}"
    else
        echo -e "${BLUE}🚀 Starting emulator: $AVAILABLE_EMULATORS${NC}"
        flutter emulators --launch $AVAILABLE_EMULATORS &
        EMULATOR_PID=$!
        
        echo -e "${YELLOW}⏳ Waiting for emulator to boot (30 seconds)...${NC}"
        sleep 30
    fi
fi

# Step 8: Get emulator device ID after starting
EMULATOR_ID=$(flutter devices | grep "emulator" | awk '{print $5}' | tr -d '•' | head -1)

# Step 9: Launch on both devices
echo -e "\n${BLUE}🚀 Launching app on all available devices...${NC}"

# Launch on real phone if connected
if [ ! -z "$PHONE_ID" ]; then
    echo -e "${GREEN}📱 Launching on real phone (Device: $PHONE_ID)${NC}"
    flutter run -d $PHONE_ID &
    PHONE_APP_PID=$!
    sleep 5
else
    echo -e "${YELLOW}⚠️  No real phone detected${NC}"
fi

# Launch on emulator if available
if [ ! -z "$EMULATOR_ID" ]; then
    echo -e "${GREEN}📱 Launching on emulator (Device: $EMULATOR_ID)${NC}"
    # Update URL for emulator
    sed -i '' "s|static const String AI_API_URL = \"http://.*:5001/scan\";|static const String AI_API_URL = \"http://10.0.2.2:5001/scan\";|g" lib/services/security_service.dart
    flutter run -d $EMULATOR_ID &
    EMULATOR_APP_PID=$!
else
    echo -e "${YELLOW}⚠️  No emulator available${NC}"
fi

# Check if at least one device is running
if [ -z "$PHONE_ID" ] && [ -z "$EMULATOR_ID" ]; then
    echo -e "${RED}❌ No devices available. Please connect a phone or create an emulator.${NC}"
    kill $BACKEND_PID
    exit 1
fi

# Cleanup function
cleanup() {
    echo -e "\n${YELLOW}🛑 Stopping all processes...${NC}"
    
    # Stop backend
    if [ ! -z "$BACKEND_PID" ]; then
        kill $BACKEND_PID 2>/dev/null
        echo -e "${GREEN}✅ Backend stopped${NC}"
    fi
    
    # Stop phone app
    if [ ! -z "$PHONE_APP_PID" ]; then
        kill $PHONE_APP_PID 2>/dev/null
        echo -e "${GREEN}✅ Phone app stopped${NC}"
    fi
    
    # Stop emulator app
    if [ ! -z "$EMULATOR_APP_PID" ]; then
        kill $EMULATOR_APP_PID 2>/dev/null
        echo -e "${GREEN}✅ Emulator app stopped${NC}"
    fi
    
    # Stop emulator (optional - comment out if you want to keep emulator running)
    # if [ ! -z "$EMULATOR_PID" ]; then
    #     kill $EMULATOR_PID 2>/dev/null
    #     echo -e "${GREEN}✅ Emulator stopped${NC}"
    # fi
    
    echo -e "${GREEN}✅ Cleanup complete${NC}"
}

trap cleanup EXIT

echo -e "\n${GREEN}✅ App launched on all available devices!${NC}"
echo -e "${BLUE}📊 Backend running at: http://$MAC_IP:5001${NC}"
echo -e "${YELLOW}Press Ctrl+C to stop all processes${NC}"

# Wait for user to stop
wait
