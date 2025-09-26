// Firebase 설정 파일입니다
// 이 파일은 나중에 Firebase 프로젝트를 생성한 후 실제 설정값으로 업데이트해야 합니다

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // 웹용 Firebase 설정 (나중에 실제 값으로 교체 필요)
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'YOUR_WEB_API_KEY',
    appId: 'YOUR_WEB_APP_ID',
    messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
    projectId: 'pogino-app',
    authDomain: 'pogino-app.firebaseapp.com',
    storageBucket: 'pogino-app.appspot.com',
    measurementId: 'YOUR_MEASUREMENT_ID',
  );

  // 안드로이드용 Firebase 설정 (나중에 실제 값으로 교체 필요)
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'YOUR_ANDROID_API_KEY',
    appId: 'YOUR_ANDROID_APP_ID',
    messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
    projectId: 'pogino-app',
    storageBucket: 'pogino-app.appspot.com',
  );

  // iOS용 Firebase 설정 (나중에 실제 값으로 교체 필요)
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'YOUR_IOS_API_KEY',
    appId: 'YOUR_IOS_APP_ID',
    messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
    projectId: 'pogino-app',
    storageBucket: 'pogino-app.appspot.com',
    iosBundleId: 'com.pogino.app',
  );

  // macOS용 Firebase 설정 (나중에 실제 값으로 교체 필요)
  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'YOUR_MACOS_API_KEY',
    appId: 'YOUR_MACOS_APP_ID',
    messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
    projectId: 'pogino-app',
    storageBucket: 'pogino-app.appspot.com',
    iosBundleId: 'com.pogino.app',
  );
}

/*
=== Firebase 프로젝트 설정 방법 ===

1. Firebase 콘솔 방문: https://console.firebase.google.com/
2. "프로젝트 추가" 클릭
3. 프로젝트 이름: "pogino-app" 입력
4. Google Analytics 사용 여부 선택 (권장: 사용)
5. 프로젝트 생성 완료

6. Android 앱 추가:
   - 패키지 이름: com.pogino.app
   - google-services.json 다운로드 후 android/app/ 폴더에 저장

7. iOS 앱 추가:
   - 번들 ID: com.pogino.app
   - GoogleService-Info.plist 다운로드 후 ios/Runner/ 폴더에 저장

8. 웹 앱 추가:
   - 앱 닉네임: Pogino Web
   - Firebase SDK 설정값을 이 파일의 web 설정에 복사

9. Authentication 설정:
   - Authentication > Sign-in method에서 이메일/비밀번호 및 익명 로그인 활성화

10. Firestore Database 설정:
    - Firestore Database > 데이터베이스 만들기
    - 테스트 모드로 시작 (나중에 보안 규칙 설정)

11. Storage 설정:
    - Storage > 시작하기
    - 테스트 모드로 시작

이 설정을 완료한 후 실제 설정값으로 이 파일을 업데이트해야 합니다.
*/