# Pose Detection App

A Flutter application that uses **Google ML Kit Pose Detection** to analyse a photo of a person and score their posture — either a general posture check or one of **20 guided yoga poses**. Results are shown as an annotated image with a score and corrective feedback, and can be read aloud with text-to-speech.

The app includes Firebase email/password authentication and a user profile (height, weight, gender and fitness goal) stored in Cloud Firestore, plus a built-in yoga pose library with demo videos and instructions.

---

## Table of Contents

- [Features](#features)
- [Screens](#screens)
- [Tech Stack](#tech-stack)
- [Project Structure](#project-structure)
- [How It Works](#how-it-works)
- [Yoga Pose Library](#yoga-pose-library)
- [Scoring & Feedback](#scoring--feedback)
- [Getting Started](#getting-started)
  - [Prerequisites](#prerequisites)
  - [Installation](#installation)
  - [Firebase Setup](#firebase-setup)
  - [Firestore Data Model](#firestore-data-model)
  - [Run the App](#run-the-app)
- [Building](#building)
- [Testing](#testing)
- [Troubleshooting](#troubleshooting)
- [Known Limitations](#known-limitations)
- [Roadmap](#roadmap)
- [License](#license)

---

## Features

- 🔐 **Authentication** – Email/password sign-up and login with Firebase Auth. The app automatically routes signed-in users to the detector and guests to the login screen.
- 👤 **User Profile** – Name, mobile number, height, weight, gender and fitness goal saved to Cloud Firestore. Profiles can be edited or permanently deleted.
- 📷 **Image Input** – Pick a photo from the device camera or gallery.
- 🧍 **Pose Detection** – ML Kit's accurate, single-person pose model extracts 33 body landmarks.
- 🖍️ **Skeleton Overlay** – Detected joints are drawn on top of the captured image.
- 📊 **Posture Scoring** – A 0–100 score with per-issue feedback (head position, shoulder level, spine, body balance).
- 🧘 **20 Yoga Poses** – Each pose has Sanskrit name, description, benefits, difficulty, target area, a looping demo video, and its own rule-based evaluator.
- 🔊 **Voice Feedback** – Feedback is spoken using `flutter_tts`.
- 🌗 **Dark UI** – Black-themed interface suited for camera use.

---

## Screens

| Screen | Description |
|---|---|
| **Login** | Email/password sign-in, links to sign-up. Auth state is handled by `AuthGate`. |
| **Sign Up** | Creates the Firebase user and stores the initial profile document. |
| **Pose Detection** (home) | Camera/gallery buttons, pose preview with landmark overlay, accuracy score and feedback, buttons to the yoga library, profile and sign-out. |
| **Yoga Poses** | Scrollable library of all 20 poses. |
| **Yoga Pose Detail** | Demo video with play/pause, description, benefits, difficulty, target area and a **Start Evaluation** action. |
| **Profile** | Editable Firestore-backed profile form plus account deletion. |

---

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter (Dart SDK `^3.6.1`) |
| Pose detection | `google_mlkit_pose_detection` (accurate model, single pose) |
| Image input | `image_picker` |
| Authentication | `firebase_auth` |
| Database | `cloud_firestore` |
| Text-to-speech | `flutter_tts` |
| Video playback | `video_player` |
| Icons | `cupertino_icons` |
| Tooling | `flutter_lints`, `flutter_launcher_icons` |

Dependencies declared in `pubspec.yaml`:

```yaml
firebase_core: ^3.6.0
firebase_auth: ^5.3.1
cloud_firestore: ^5.4.0
flutter_tts: ^4.0.2
video_player: ^2.10.0
image_picker: ^1.0.7
google_mlkit_pose_detection: ^0.12.0
camera: ^0.10.5+9          # declared, not currently used
permission_handler: ^11.0.1 # declared, not currently used
```

---

## Project Structure

```
PoseDetectionApp/
├── lib/
│   ├── main.dart                     # App entry point, Firebase init, MaterialApp
│   ├── auth/
│   │   ├── auth_gate.dart            # Routes based on Firebase auth state
│   │   ├── login_page.dart           # Email/password login
│   │   └── signup_page.dart          # Registration + initial Firestore profile
│   ├── data/
│   │   └── yoga_pose_data.dart       # Static catalog of 20 yoga poses
│   ├── models/
│   │   └── yoga_pose.dart            # YogaPose model
│   ├── screens/
│   │   ├── posedetectionapp.dart     # Main detection screen
│   │   ├── yoga_poses_page.dart      # Pose list + detail/video page
│   │   └── profile_page.dart         # Profile editor and account deletion
│   └── utils/
│       ├── pose_utils.dart           # Generic + 20 pose-specific evaluators
│       ├── pose_painter.dart         # Draws image and landmarks
│       └── tts_services.dart         # Text-to-speech wrapper
├── assets/
│   ├── images/                       # bg.jpg (placeholder), logo.png
│   └── yoga/                         # One demo MP4 per pose
├── android/                          # Android config (Firebase, camera permission)
├── ios/                              # iOS project (not yet configured for Firebase)
├── test/
│   └── widget_test.dart              # Login screen widget test
├── pubspec.yaml
└── analysis_options.yaml
```

---

## How It Works

1. `main.dart` calls `Firebase.initializeApp()` and launches `AuthGate`.
2. `AuthGate` listens to `FirebaseAuth.instance.authStateChanges()`:
   - signed in → `PoseDetectionPage`
   - signed out → `LoginPage`
3. On the detection screen the user takes/picks a photo. The image is decoded for display and passed to ML Kit via `InputImage.fromFilePath()`.
4. `PoseDetector` returns a list of `Pose` objects. If none is found, the user is asked to make the full body visible in good lighting.
5. The first pose is evaluated:
   - **Free mode** → `evaluatePosture(pose)` (general standing-posture checks)
   - **Yoga mode** → `evaluateYogaPose(pose, sanskritName)` where the Sanskrit name is passed from the selected pose detail page
6. The result contains a score (0–100), a state label and concatenated feedback, which is displayed, colour-coded and spoken via TTS.
7. `PosePainter` renders the decoded image with red dots at each landmark.

---

## Yoga Pose Library

All poses are defined in `lib/data/yoga_pose_data.dart` and have a matching evaluator in `lib/utils/pose_utils.dart`.

| # | Pose | Sanskrit | Difficulty | Target Area |
|---|------|----------|------------|-------------|
| 1 | Mountain Pose | Tadasana | Beginner | Full Body |
| 2 | Tree Pose | Vrikshasana | Beginner | Legs & Core |
| 3 | Cobra Pose | Bhujangasana | Beginner | Back & Chest |
| 4 | Triangle Pose | Trikonasana | Intermediate | Legs & Hips |
| 5 | Thunderbolt Pose | Vajrasana | Beginner | Hips & Legs |
| 6 | Bridge Pose | Setu Bandhasana | Intermediate | Back & Legs |
| 7 | Child Pose | Balasana | Beginner | Back & Hips |
| 8 | Chair Pose | Utkatasana | Intermediate | Legs & Core |
| 9 | Lotus Pose | Padmasana | Intermediate | Hips & Legs |
| 10 | Downward Facing Dog | Adho Mukha Svanasana | Intermediate | Full Body |
| 11 | Easy Pose | Sukhasana | Beginner | Hips & Spine |
| 12 | Corpse Pose | Savasana | Beginner | Full Body |
| 13 | Boat Pose | Navasana | Intermediate | Core & Hips |
| 14 | Warrior I | Virabhadrasana I | Intermediate | Legs & Shoulders |
| 15 | Warrior II | Virabhadrasana II | Intermediate | Legs & Hips |
| 16 | Eagle Pose | Garudasana | Advanced | Legs & Shoulders |
| 17 | Half Moon Pose | Ardha Chandrasana | Advanced | Legs & Core |
| 18 | Camel Pose | Ustrasana | Intermediate | Back & Chest |
| 19 | Plank Pose | Phalakasana | Beginner | Core & Upper Body |
| 20 | Seated Forward Bend | Paschimottanasana | Intermediate | Back & Hamstrings |

Each pose entry also includes a description, benefits and a `videoPath` pointing into `assets/yoga/`.

---

## Scoring & Feedback

Every evaluator starts at **100 points** and subtracts penalties for detected issues. Scores are clamped to `0–100` and classified as:

| Score | State |
|---|---|
| ≥ 85 | Excellent |
| ≥ 70 | Good |
| ≥ 50 | Average |
| < 50 | Needs Improvement |

**Generic posture check** (`evaluatePosture`) inspects:

- forward head position relative to the shoulder midpoint,
- shoulder height difference,
- spine slouch (shoulder-to-hip horizontal/vertical ratio),
- left/right body balance.

**Yoga evaluators** use landmark geometry — joint angles at knees/elbows, shoulder and hip levelness, foot/ankle distances, hip-vs-shoulder height, head centring — with pose-specific thresholds. For example:

- *Tadasana*: level shoulders/hips, straight knees, centred head, equal weight distribution.
- *Vrikshasana*: one raised knee, bent raised knee, level shoulders and hips.
- *Bhujangasana*: balanced shoulders, slightly bent elbows, hands near shoulders, lifted head/chest.
- *Trikonasana*: extended legs and arms, wide stance, controlled shoulder/hip lines.
- *Adho Mukha Svanasana*: straight arms and legs, hips above shoulders, feet apart.
- *Phalakasana*: straight body line, straight legs, level shoulders.

Feedback is joined into a single sentence list, displayed on screen, and spoken. Note that the displayed "Accuracy" value is a heuristic posture score, **not** a statistical model confidence.

---

## Getting Started

### Prerequisites

- Flutter SDK (stable, configured for Android)
- Dart SDK `^3.6.1` (bundled with Flutter)
- Android Studio / Android SDK with an emulator or physical device
- A Firebase project with **Authentication (Email/Password)** and **Cloud Firestore** enabled
- Android 6.0 (API 23)+ device/emulator recommended for Firebase + ML Kit

### Installation

```bash
git clone <repository-url>
cd PoseDetectionApp
flutter pub get
```

### Firebase Setup

Android is already wired up in this repository (`android/app/google-services.json`, Google Services plugin and the Firebase BoM). To use **your own** Firebase project:

1. Create a project in the [Firebase Console](https://console.firebase.google.com/).
2. Add an Android app with package name `com.example.posedetectionapp`.
3. Download `google-services.json` and replace `android/app/google-services.json`.
4. Enable **Authentication → Sign-in method → Email/Password**.
5. Create a **Cloud Firestore** database.
6. Make sure `android/build.gradle` has the Google Services classpath and `android/app/build.gradle` applies `com.google.gms.google-services` (already present).

Suggested development Firestore rules (tighten before production):

```js
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{uid} {
      allow read, write: if request.auth != null && request.auth.uid == uid;
    }
  }
}
```

### Firestore Data Model

Profiles are stored at `users/{uid}`:

| Field | Type | Notes |
|---|---|---|
| `uid` | string | Firebase Auth UID |
| `name` | string | |
| `mobile` | string | |
| `email` | string | |
| `gender` | string | `Male` / `Female` / `Other` |
| `height_cm` | number | |
| `weight_kg` | number | |
| `goal` | string | `Maintain Same Body` / `Gain Weight` / `Lose Weight` |
| `createdAt` | timestamp | server timestamp on sign-up |
| `updatedAt` | timestamp | server timestamp on profile save |

> ⚠️ `google-services.json` in this repository is tied to a specific Firebase project. Remove or replace it before publishing, and understand that it exposes project identifiers.

### Run the App

```bash
flutter devices          # check an Android device/emulator is available
flutter run
```

The pose detection model downloads/initialises on first use. If no pose is found, retake the photo with the **whole body visible, good lighting, and a plain background**.

---

## Building

```bash
# Debug APK
flutter build apk --debug

# Release APK (uses the debug signing config by default in this project)
flutter build apk --release

# App bundle for Play Store
flutter build appbundle --release
```

Update the application ID, signing config and launcher icon (`flutter_launcher_icons` is configured in `pubspec.yaml`) before shipping.

---

## Testing

```bash
flutter test          # widget tests
flutter analyze       # static analysis
```

The current test suite verifies that the login screen renders with two text fields and the expected buttons. There are no unit tests for the pose-scoring functions yet — adding them is strongly recommended, since the geometry logic is the core of the app.

---

## Troubleshooting

| Problem | Likely cause / fix |
|---|---|
| `Firebase init error` in logs | Missing/invalid `google-services.json`, or Firebase not enabled for the app. The app still starts but auth calls will fail. |
| Login/sign-up fails | Email/Password provider not enabled in Firebase Auth. |
| Profile is empty after sign-up | Firestore database not created, or security rules deny the write. |
| "No Pose Detected" | Full body not in frame, poor lighting, or severe occlusion. Try a clearer photo. |
| Landmark dots look offset | Photos with EXIF rotation can return landmark coordinates that don't match the displayed orientation. |
| Videos don't play | The corresponding MP4 is missing from `assets/yoga/`, or `flutter pub get` / full rebuild is needed after adding assets. |
| ML Kit fails on emulator | Use a physical device or an emulator image with Google Play Services. |
| iOS build/auth fails | iOS is not currently configured — see below. |

---

## Known Limitations

- **Android-focused.** iOS is missing `GoogleService-Info.plist`, camera/photo-library usage descriptions in `Info.plist`, and native Firebase configuration.
- **Still images only.** Detection runs on a captured/picked photo; there is no live camera preview or real-time rep counting, even though `camera` is a declared dependency.
- **Pixel-based thresholds.** Many checks use fixed pixel distances, so scores can vary with image resolution, zoom and camera distance. Normalising by body size (e.g. shoulder width) would make results more consistent.
- **Single pose only.** Only the first detected person is evaluated.
- **Heuristic scoring.** Angles and distances are approximations and are not medically or professionally validated.
- **TTS deduplication.** Identical feedback text is not repeated until the TTS service is reset.
- **Unused dependencies.** `camera` and `permission_handler` are declared but not used.
- **No named routes.** Account deletion currently navigates to a non-existent `/login` route, so it may throw; this should be replaced with `signOut()` and an `AuthGate` rebuild.
- **Type mismatch.** Sign-up stores height/weight as doubles, while the profile editor parses them as integers, so decimal values may be lost.
- **Missing pose assets in version control.** The `assets/yoga/` videos are required at runtime; ensure they are committed or delivered with the build.

---

## Roadmap

- [ ] Fix account-deletion navigation and sign-out flow.
- [ ] Show the returned posture state (`Excellent` / `Good` / `Average`) and fix feedback colour mapping.
- [ ] Normalise thresholds by body proportions for device-independent scoring.
- [ ] Correct landmark overlay for EXIF-rotated images.
- [ ] Add unit tests for `pose_utils.dart`.
- [ ] Live camera preview with real-time pose feedback.
- [ ] Store pose-evaluation history in Firestore.
- [ ] Configure iOS (Firebase plist, permissions) and add CI.
- [ ] Remove unused dependencies and address analyzer warnings.

---

## License

No license file is included in this repository. Add one (for example MIT or Apache-2.0) before distributing or open-sourcing the project.
