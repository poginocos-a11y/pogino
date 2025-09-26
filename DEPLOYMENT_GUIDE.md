# Pogino 앱 배포 가이드 🚀

Pogino Flutter 앱을 Android와 iOS 앱 스토어에 배포하기 위한 완벽한 가이드입니다.

## 📋 배포 전 체크리스트

### ✅ 필수 준비사항
- [ ] Flutter 개발 환경 설정 완료
- [ ] Firebase 프로젝트 설정 완료
- [ ] 앱 아이콘 준비 (1024x1024px)
- [ ] 앱 스크린샷 준비 (다양한 화면 크기)
- [ ] 앱 설명 및 키워드 준비
- [ ] 개발자 계정 등록 (Google Play Console, Apple Developer)

## 🤖 Android 배포

### 1. Google Play Console 계정 설정
1. [Google Play Console](https://play.google.com/console) 접속
2. 개발자 등록 ($25 일회성 비용)
3. 새 앱 생성

### 2. 앱 서명 설정
```bash
# 키스토어 생성
keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload

# android/key.properties 파일 생성
storePassword=<키스토어 비밀번호>
keyPassword=<키 비밀번호>
keyAlias=upload
storeFile=<키스토어 파일 경로>
```

### 3. build.gradle 설정
`android/app/build.gradle` 파일에 서명 설정 추가:
```gradle
def keystoreProperties = new Properties()
def keystorePropertiesFile = rootProject.file('key.properties')
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
}

android {
    ...
    signingConfigs {
        release {
            keyAlias keystoreProperties['keyAlias']
            keyPassword keystoreProperties['keyPassword']
            storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
            storePassword keystoreProperties['storePassword']
        }
    }
    buildTypes {
        release {
            signingConfig signingConfigs.release
        }
    }
}
```

### 4. 릴리즈 빌드 생성
```bash
# AAB 파일 생성 (권장)
flutter build appbundle --release

# APK 파일 생성
flutter build apk --release --split-per-abi
```

### 5. Google Play Console 업로드
1. Google Play Console > 앱 관리 > 앱 번들 탐색기
2. AAB 파일 업로드
3. 출시 노트 작성
4. 내부 테스트 → 공개 테스트 → 프로덕션 순서로 진행

## 🍎 iOS 배포

### 1. Apple Developer 계정
1. [Apple Developer](https://developer.apple.com/) 등록 ($99/년)
2. 개발자 계정 활성화

### 2. 앱 ID 및 프로비저닝 프로파일 생성
1. Apple Developer Portal 접속
2. Certificates, Identifiers & Profiles
3. App ID 생성: `com.pogino.app`
4. 배포용 프로비저닝 프로파일 생성

### 3. Xcode 설정
```bash
# iOS 프로젝트 열기
open ios/Runner.xcworkspace
```

Xcode에서 설정:
- Team 설정
- Bundle Identifier: `com.pogino.app`
- Deployment Target: iOS 12.0
- 서명 및 프로비저닝 프로파일 설정

### 4. 릴리즈 빌드
```bash
# iOS 릴리즈 빌드
flutter build ios --release

# Archive 생성 (Xcode에서)
# Product > Archive
```

### 5. App Store Connect 업로드
1. [App Store Connect](https://appstoreconnect.apple.com/) 접속
2. 새 앱 생성
3. Xcode Organizer에서 앱 업로드
4. 앱 정보 및 스크린샷 추가
5. 심사 제출

## 🔄 CI/CD 자동화 (선택사항)

### GitHub Actions 설정
`.github/workflows/deploy.yml`:
```yaml
name: Deploy to Stores

on:
  push:
    tags:
      - 'v*'

jobs:
  deploy-android:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.16.0'
      
      - name: Configure Keystore
        run: |
          echo "${{ secrets.KEYSTORE }}" | base64 --decode > android/app/keystore.jks
          echo "storeFile=keystore.jks" >> android/key.properties
          echo "keyAlias=${{ secrets.KEY_ALIAS }}" >> android/key.properties
          echo "storePassword=${{ secrets.STORE_PASSWORD }}" >> android/key.properties
          echo "keyPassword=${{ secrets.KEY_PASSWORD }}" >> android/key.properties
      
      - name: Build APB
        run: flutter build appbundle --release
      
      - name: Deploy to Play Store
        uses: r0adkll/upload-google-play@v1
        with:
          serviceAccountJsonPlainText: ${{ secrets.SERVICE_ACCOUNT_JSON }}
          packageName: com.pogino.app
          releaseFiles: build/app/outputs/bundle/release/app-release.aab
          track: production

  deploy-ios:
    runs-on: macos-latest
    steps:
      - uses: actions/checkout@v3
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.16.0'
      
      - name: Build iOS
        run: |
          flutter build ios --release --no-codesign
          cd ios
          xcodebuild -workspace Runner.xcworkspace -scheme Runner -configuration Release -destination generic/platform=iOS -archivePath build/Runner.xcarchive archive
          xcodebuild -exportArchive -archivePath build/Runner.xcarchive -exportPath build/Runner.ipa -exportOptionsPlist ExportOptions.plist
      
      - name: Deploy to App Store
        run: |
          xcrun altool --upload-app --type ios --file build/Runner.ipa --username "${{ secrets.APPLE_ID }}" --password "${{ secrets.APPLE_PASSWORD }}"
```

## 🎨 앱 스토어 자료 준비

### 앱 아이콘
- **Android**: 512x512px (Play Store), 192x192px (앱)
- **iOS**: 1024x1024px (App Store), 다양한 크기 (앱)

### 스크린샷
- **Android**: 
  - Phone: 320dp 이상 너비
  - 7인치 태블릿: 600dp 이상 너비
  - 10인치 태블릿: 720dp 이상 너비

- **iOS**:
  - iPhone 6.7": 1290 x 2796px
  - iPhone 6.5": 1242 x 2688px
  - iPhone 5.5": 1242 x 2208px
  - iPad Pro 12.9": 2048 x 2732px

### 앱 설명 (한국어/영어)

**한국어:**
```
🎯 Pogino - 성공을 향한 여정

목표를 설정하고 달성하는 가장 스마트한 방법!

✨ 주요 기능:
• 다양한 방식의 목표 설정 (텍스트, 이미지, 음성)
• AI 성공 코치의 개인화된 조언
• 목표 달성 일기 및 달력
• 친구들과 목표 공유
• 스마트한 알림 시스템

🏆 브라이언 트레이시의 검증된 성공 방법론을 바탕으로 한 AI 코치가 당신의 목표 달성을 도와드립니다.

💫 스티브 잡스의 미니멀한 디자인으로 집중력을 높이고, 목표에 더 가까워지세요.

지금 다운로드하고 성공의 여정을 시작하세요!
```

**English:**
```
🎯 Pogino - Journey to Success

The smartest way to set and achieve your goals!

✨ Key Features:
• Multiple goal setting methods (text, image, voice)
• Personalized advice from AI success coach
• Goal achievement diary and calendar
• Share goals with friends
• Smart notification system

🏆 AI coach based on Brian Tracy's proven success methodology helps you achieve your goals.

💫 Focus better and get closer to your goals with Steve Jobs' minimalist design.

Download now and start your journey to success!
```

## 📊 출시 후 모니터링

### 주요 지표 추적
- 다운로드 수
- 평점 및 리뷰
- 사용자 유지율
- 크래시 리포트
- 사용자 피드백

### 분석 도구
- **Firebase Analytics**: 사용자 행동 분석
- **Crashlytics**: 크래시 모니터링
- **Google Play Console**: Android 통계
- **App Store Connect**: iOS 통계

## 🔄 업데이트 배포

### 버전 관리
```yaml
# pubspec.yaml
version: 1.0.1+2
# 1.0.1 = 버전 이름
# 2 = 빌드 번호
```

### 업데이트 프로세스
1. 코드 변경 및 테스트
2. 버전 번호 증가
3. 빌드 생성
4. 스토어 업로드
5. 출시 노트 작성
6. 단계적 출시 (권장)

## 🎯 마케팅 전략

### 출시 전
- [ ] 베타 테스터 모집
- [ ] 소셜 미디어 계정 개설
- [ ] 랜딩 페이지 제작
- [ ] 인플루언서 협업

### 출시 후
- [ ] 리뷰 및 평점 관리
- [ ] 사용자 피드백 수집
- [ ] 업데이트 및 기능 추가
- [ ] 마케팅 캠페인 실행

## 🔒 보안 및 개인정보보호

### 필수 준비사항
- [ ] 개인정보 처리방침 작성
- [ ] 이용약관 작성
- [ ] 데이터 암호화 적용
- [ ] GDPR/CCPA 준수

---

**성공적인 출시를 위해 단계별로 차근차근 진행하세요! 🚀**

궁금한 점이 있으시면 언제든지 문의해주세요.


