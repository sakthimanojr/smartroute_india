#!/bin/bash
# Install Flutter dynamically on Vercel and build the web app

echo "Downloading Flutter..."
if [ ! -d "flutter" ]; then
  git clone https://github.com/flutter/flutter.git -b stable
fi

# Add Flutter to the path
export PATH="$PATH:`pwd`/flutter/bin"

echo "Checking Flutter version..."
flutter --version

echo "Enabling Flutter Web..."
flutter config --enable-web

echo "Getting dependencies..."
flutter pub get

echo "Building Flutter Web app..."
flutter build web --release

echo "Build complete!"
