# Pogino 앱 개발 환경 설정 가이드 🛠️

이 가이드는 Pogino Flutter 앱을 개발하고 실행하기 위한 환경 설정 방법을 설명합니다.

## 📋 시스템 요구사항

### Windows
- Windows 10 이상 (64-bit)
- 디스크 여유 공간: 1.64 GB 이상
- Git for Windows

### macOS
- macOS 10.14 이상
- Xcode (iOS 개발용)
- CocoaPods

## 🔧 Flutter 설치

### 1. Flutter SDK 다운로드

**Windows:**
1. [Flutter 공식 웹사이트](https://flutter.dev/docs/get-started/install/windows)에서 Flutter SDK 다운로드
2. `C:\src\flutter` 경로에 압축 해제
3. 시스템 환경 변수 PATH에 `C:\src\flutter\bin` 추가

**macOS:**
```bash
# Homebrew를 사용한 설치 (권장)
brew install flutter

# 또는 수동 설치
# Flutter SDK 다운로드 후 압축 해제
export PATH="$PATH:[PATH_TO_FLUTTER_GIT_DIRECTORY]/flutter/bin"
```

### 2. Flutter 환경 확인
```bash
flutter doctor
```

이 명령어를 실행하면 필요한 의존성들이 표시됩니다.

## 📱 Android 개발 환경

### 1. Android Studio 설치
1. [Android Studio](https://developer.android.com/studio) 다운로드 및 설치
2. Android Studio 실행 후 SDK 설정 완료

### 2. Flutter 플러그인 설치
1. Android Studio > File > Settings > Plugins
2. "Flutter" 검색 후 설치
3. "Dart" 플러그인도 함께 설치됨

### 3. Android 에뮬레이터 생성
1. Android Studio > AVD Manager
2. "Create Virtual Device" 클릭
3. 원하는 디바이스 선택 (예: Pixel 4)
4. API 레벨 선택 (API 21 이상 권장)

## 🍎 iOS 개발 환경 (macOS만 해당)

### 1. Xcode 설치
```bash
# App Store에서 Xcode 설치
# 또는 명령어로 설치
xcode-select --install
```

### 2. iOS 시뮬레이터 설정
```bash
# 시뮬레이터 열기
open -a Simulator
```

### 3. CocoaPods 설치
```bash
sudo gem install cocoapods
```

## 🚀 Pogino 앱 실행

### 1. 프로젝트 클론 및 의존성 설치
```bash
# 현재 디렉토리에 이미 프로젝트가 있으므로
cd pogino9.24

# 의존성 설치
flutter pub get
```

### 2. Firebase 설정

#### A. Firebase 프로젝트 생성
1. [Firebase Console](https://console.firebase.google.com/) 접속
2. "프로젝트 추가" 클릭
3. 프로젝트 이름: "pogino-app" 입력
4. 프로젝트 생성 완료

#### B. Android 앱 추가
1. Firebase 프로젝트 > "Android 앱 추가"
2. 패키지 이름: `com.pogino.app`
3. `google-services.json` 다운로드
4. `android/app/` 폴더에 파일 복사

#### C. iOS 앱 추가 (macOS 사용자만)
1. Firebase 프로젝트 > "iOS 앱 추가"
2. 번들 ID: `com.pogino.app`
3. `GoogleService-Info.plist` 다운로드
4. `ios/Runner/` 폴더에 파일 복사

#### D. Firebase 서비스 활성화
Firebase Console에서 다음 서비스들을 활성화하세요:
- Authentication (익명 로그인 활성화)
- Firestore Database
- Storage

### 3. 앱 실행

#### Android에서 실행
```bash
# 에뮬레이터 실행 확인
flutter devices

# 앱 실행
flutter run
```

#### iOS에서 실행 (macOS만)
```bash
# iOS 시뮬레이터에서 실행
flutter run -d "iPhone 14"
```

#### 웹에서 실행
```bash
# 웹에서 앱 테스트
flutter run -d chrome
```

## 🌐 웹에서 바로 테스트하기

Flutter가 설치되어 있지 않다면, 온라인 IDE를 사용해서 앱을 테스트할 수 있습니다:

### 1. DartPad에서 간단 테스트
[DartPad](https://dartpad.dev/)에서 Flutter 코드를 테스트할 수 있습니다.

### 2. CodePen 또는 JSFiddle
Flutter Web으로 컴파일된 버전을 온라인에서 실행할 수 있습니다.

### 3. GitHub Codespaces
GitHub에서 제공하는 클라우드 개발 환경을 사용할 수 있습니다.

## 🔧 개발 도구 설정

### VS Code 설정
1. [VS Code](https://code.visualstudio.com/) 설치
2. 확장 프로그램 설치:
   - Flutter
   - Dart
   - Firebase
   - Prettier

### Android Studio 설정
1. File > Settings > Languages & Frameworks > Flutter
2. Flutter SDK path 설정
3. Dart SDK는 자동으로 감지됨

## 🐛 문제 해결

### 일반적인 문제들

#### 1. "flutter: command not found"
- PATH 환경 변수에 Flutter bin 디렉토리가 추가되었는지 확인
- 터미널 재시작

#### 2. Android 라이센스 문제
```bash
flutter doctor --android-licenses
```

#### 3. iOS 빌드 오류 (macOS)
```bash
cd ios
pod install
cd ..
flutter clean
flutter pub get
```

#### 4. Firebase 연결 오류
- `google-services.json` 파일이 올바른 위치에 있는지 확인
- Firebase 프로젝트 설정에서 패키지명이 일치하는지 확인

### 개발 모드 핫 리로드
앱 실행 중에 코드 변경 시:
- `r` 키: 핫 리로드
- `R` 키: 핫 리스타트
- `q` 키: 종료

## 📱 빌드 및 배포

### 디버그 빌드
```bash
# Android APK
flutter build apk --debug

# iOS (macOS만)
flutter build ios --debug
```

### 릴리즈 빌드
```bash
# Android APK
flutter build apk --release

# iOS (macOS만)
flutter build ios --release
```

## 🎯 다음 단계

1. **개발 환경 설정 완료** ✅
2. **앱 실행 및 테스트** ✅
3. **Firebase 연동** ✅
4. **기능 테스트** 
5. **UI/UX 개선**
6. **성능 최적화**
7. **배포 준비**

## 📞 도움말

개발 중 문제가 발생하면:
- [Flutter 공식 문서](https://flutter.dev/docs)
- [Firebase 문서](https://firebase.google.com/docs)
- [Stack Overflow](https://stackoverflow.com/questions/tagged/flutter)

---

**Happy Coding! 🚀**

Pogino 앱 개발을 통해 Flutter와 Firebase의 강력한 조합을 경험해보세요!


