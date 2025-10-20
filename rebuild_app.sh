#!/bin/bash
echo "🧹 Cleaning previous build..."
flutter clean

echo "📦 Getting dependencies..."
flutter pub get

echo "🔨 Building app..."
echo "Please select your device when prompted..."
flutter run

