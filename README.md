# Google Maps Location Tracker

A Flutter application that tracks the user's real-time location on Google Maps with a moving marker and draws the traveled path using a polyline.

## Features

- ✅ Real-time location tracking
- ✅ Moving marker that follows user position
- ✅ Polyline path drawing showing movement history
- ✅ Camera animation that follows the user
- ✅ Start/Stop tracking controls
- ✅ Location permission handling
- ✅ GPS disabled detection

## Setup Instructions

### 1. Get Google Maps API Key

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project or select an existing one
3. Enable the Maps SDK for Android and/or Maps SDK for iOS
4. Create credentials (API Key)
5. Copy your API key

### 2. Configure API Key

#### Android
Edit `android/app/src/main/AndroidManifest.xml` and replace `YOUR_API_KEY_HERE` with your actual API key:

```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_API_KEY_HERE"/>
```

#### iOS
Edit `ios/Runner/AppDelegate.swift` and replace `YOUR_API_KEY_HERE` with your actual API key:

```swift
GMSServices.provideAPIKey("YOUR_API_KEY_HERE")
```

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Run the App

```bash
flutter run
```

## App Flow

1. App opens and requests location permission
2. Fetches current location and displays marker on map
3. User taps "Start Tracking" to begin location updates
4. Marker moves in real-time as user moves
5. Polyline draws the traveled path
6. Camera animates to follow the user
7. User taps "Stop Tracking" to pause location updates

## Permissions

The app requires location permissions to function:

- **Android**: `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`, `ACCESS_BACKGROUND_LOCATION`
- **iOS**: Location permissions are configured in `Info.plist`

## Dependencies

- `google_maps_flutter`: Google Maps integration
- `geolocator`: Location services
- `permission_handler`: Permission management

## Getting Started

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
