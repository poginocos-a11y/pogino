# Pogino - 성공을 향한 여정 🎯

**Pogino**는 사용자의 성공과 목표 달성을 도와주는 Flutter 기반 모바일 앱입니다. 스티브 잡스의 미니멀한 디자인 철학과 브라이언 트레이시의 성공 방법론을 결합하여 만들어졌습니다.

## 🌟 주요 기능

### 📱 메인 기능
- **목표 설정**: 텍스트, 이미지, 음성으로 다양한 방식의 목표 입력
- **스마트 알림**: 사용자 설정에 따른 맞춤형 목표 리마인더
- **카테고리별 관리**: 1년, 5년, 10년, 인생 목표 등 기간별 분류

### 📚 일기 & 달력
- **목표 달성 일기**: 진행 상황과 성취를 기록
- **달력 연동**: 직관적인 달력 인터페이스로 기록 관리
- **기분 추적**: 목표 달성 과정에서의 감정 상태 기록

### 🤖 AI 성공 코치
- **브라이언 트레이시 스타일**: 검증된 성공 방법론 기반 조언
- **개인화된 코칭**: 사용자의 목표와 진행 상황에 맞춤형 조언
- **실시간 대화**: 언제든지 질문하고 답변을 받을 수 있는 챗봇

### 👥 소셜 기능
- **목표 공유**: 친구들과 목표 공유하여 동기 부여
- **앱 추천**: 지인들에게 Pogino 소개
- **데이터 백업**: 안전한 클라우드 백업 및 복원

## 🎨 디자인 철학

### 스티브 잡스 스타일
- **미니멀리즘**: 불필요한 요소 제거, 핵심 기능에 집중
- **깔끔한 인터페이스**: 흰색 배경, 절제된 색상 사용
- **직관적 네비게이션**: 사용자가 쉽게 이해할 수 있는 구조

### 사용자 경험
- **다크모드 지원**: 시간대와 선호에 따른 테마 전환
- **반응형 디자인**: 다양한 화면 크기에 최적화
- **접근성**: 모든 사용자가 편리하게 사용할 수 있도록 설계

## 🛠 기술 스택

### Frontend
- **Flutter**: 크로스 플랫폼 모바일 앱 개발
- **Provider**: 상태 관리
- **Material Design**: Google의 디자인 시스템

### Backend & Cloud
- **Firebase**: 백엔드 서비스
  - Authentication: 사용자 인증
  - Firestore: 데이터베이스
  - Storage: 파일 저장
  - Cloud Messaging: 푸시 알림

### 주요 패키지
- `firebase_core`: Firebase 핵심 기능
- `cloud_firestore`: 데이터베이스 연동
- `firebase_auth`: 사용자 인증
- `image_picker`: 이미지 선택
- `flutter_sound`: 음성 녹음/재생
- `table_calendar`: 달력 UI
- `flutter_local_notifications`: 로컬 알림
- `share_plus`: 콘텐츠 공유

## 📦 설치 및 실행

### 전제 조건
- Flutter SDK (3.0.0 이상)
- Dart (3.0.0 이상)
- Android Studio / Xcode
- Firebase 프로젝트 설정

### 설치 단계

1. **저장소 클론**
   ```bash
   git clone https://github.com/your-username/pogino-app.git
   cd pogino-app
   ```

2. **의존성 설치**
   ```bash
   flutter pub get
   ```

3. **Firebase 설정**
   ```bash
   # Firebase CLI 설치
   npm install -g firebase-tools
   
   # FlutterFire CLI 설치
   dart pub global activate flutterfire_cli
   
   # Firebase 프로젝트 연결
   flutterfire configure
   ```

4. **앱 실행**
   ```bash
   # Android
   flutter run
   
   # iOS
   flutter run --ios
   ```

## 🚀 빌드 및 배포

### Android APK 빌드
```bash
flutter build apk --release
```

### iOS 빌드
```bash
flutter build ios --release
```

### 앱 스토어 배포
- Android: Google Play Console
- iOS: App Store Connect

## 🔧 개발 환경 설정

### VS Code 확장
- Flutter
- Dart
- Firebase
- Prettier - Code formatter

### 추천 설정
```json
{
  "dart.previewFlutterUiGuides": true,
  "dart.previewFlutterUiGuidesCustomTracking": true,
  "editor.formatOnSave": true,
  "editor.rulers": [80]
}
```

## 📂 프로젝트 구조

```
lib/
├── main.dart                 # 앱 진입점
├── models/                   # 데이터 모델
│   ├── goal_model.dart
│   ├── user_model.dart
│   ├── diary_entry.dart
│   └── chat_message.dart
├── providers/                # 상태 관리
│   ├── theme_provider.dart
│   ├── goal_provider.dart
│   └── user_provider.dart
├── screens/                  # 화면
│   ├── main_screen.dart
│   ├── goal_categories_screen.dart
│   ├── diary_screen.dart
│   ├── ai_chat_screen.dart
│   └── user_profile_screen.dart
├── widgets/                  # 재사용 위젯
│   ├── goal_input_widget.dart
│   ├── daily_goals_widget.dart
│   └── chat_message_widget.dart
└── firebase_options.dart     # Firebase 설정
```

## 🎯 목표 사용자

- **연령대**: 20-30대
- **지역**: 한국, 미국
- **특성**: 
  - 목표 달성과 자기계발에 관심
  - 유행과 스타일에 민감
  - 깔끔하고 세련된 디자인 선호

## 🔮 향후 계획

### v2.0 기능
- [ ] 팀 목표 설정 및 관리
- [ ] 목표 달성 통계 및 분석
- [ ] 소셜 네트워크 기능 확장
- [ ] 웨어러블 디바이스 연동

### v3.0 기능
- [ ] AI 기반 개인화 추천
- [ ] 음성 인식 목표 입력
- [ ] AR/VR 목표 시각화
- [ ] 다국어 지원 확대

## 🤝 기여하기

1. Fork the Project
2. Create your Feature Branch (`git checkout -b feature/AmazingFeature`)
3. Commit your Changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the Branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📄 라이센스

이 프로젝트는 MIT 라이센스 하에 배포됩니다. 자세한 내용은 `LICENSE` 파일을 참조하세요.

## 📞 연락처

- **개발자**: Pogino Team
- **이메일**: contact@pogino.app
- **웹사이트**: https://pogino.app

## 🙏 감사의 말

이 프로젝트는 다음의 영감을 받아 만들어졌습니다:
- **브라이언 트레이시**: 성공 방법론과 목표 설정 철학
- **스티브 잡스**: 미니멀한 디자인과 사용자 경험 철학
- **Flutter 커뮤니티**: 훌륭한 프레임워크와 생태계 제공

---

**Pogino와 함께 당신의 꿈을 현실로 만들어보세요! 🌟**


