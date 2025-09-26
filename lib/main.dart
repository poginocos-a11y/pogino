// Pogino 앱의 시작점입니다
// 이 파일은 앱이 시작될 때 가장 먼저 실행됩니다

import 'package:flutter/material.dart';        // Flutter의 기본 UI 도구들
import 'package:provider/provider.dart';       // 데이터 관리 도구
import 'package:firebase_core/firebase_core.dart';  // Firebase 초기화

// 우리가 만든 파일들을 가져옵니다
import 'providers/goal_provider.dart';         // 목표 데이터 관리
import 'providers/habit_provider.dart';        // 습관 데이터 관리  
import 'providers/theme_provider.dart';        // 다크/라이트 모드 관리
import 'providers/user_provider.dart';         // 사용자 정보 관리
import 'screens/main_screen.dart';             // 메인 화면
import 'firebase_options.dart';                // Firebase 설정

// 앱이 시작되는 main 함수
void main() async {
  // Flutter 앱이 시작되기 전에 필요한 초기화 작업들
  WidgetsFlutterBinding.ensureInitialized();
  
  // Firebase를 초기화합니다 (구글 클라우드 서비스 연결)
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // Pogino 앱을 실행합니다!
  runApp(PoginoApp());
}

// Pogino 앱의 전체 설정을 담당하는 클래스
class PoginoApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // MultiProvider: 여러 개의 데이터 관리자들을 앱 전체에서 사용할 수 있게 해줍니다
    return MultiProvider(
      providers: [
        // 각각의 데이터 관리자들을 등록합니다
        ChangeNotifierProvider(create: (context) => ThemeProvider()),  // 테마 관리
        ChangeNotifierProvider(create: (context) => UserProvider()),   // 사용자 관리
        ChangeNotifierProvider(create: (context) => GoalProvider()),   // 목표 관리
        ChangeNotifierProvider(create: (context) => HabitProvider()),  // 습관 관리
      ],
      child: Consumer<ThemeProvider>(
        // ThemeProvider의 변화를 감지해서 테마를 바꿉니다
        builder: (context, themeProvider, child) {
          return MaterialApp(
            // 앱의 기본 정보들
            title: 'POGINO',
            debugShowCheckedModeBanner: false,  // 디버그 배너 숨기기
            
            // 테마 설정 (다크모드/라이트모드)
            theme: ThemeData(
              // 라이트 모드 테마
              brightness: Brightness.light,
              primarySwatch: Colors.blue,
              fontFamily: 'SF Pro Display',  // iOS 스타일 폰트
              
              // 앱바 테마
              appBarTheme: AppBarTheme(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                elevation: 0,  // 그림자 제거
              ),
              
              // 카드 테마 (HTML의 .card와 비슷)
              cardTheme: CardTheme(
                elevation: 8,  // 그림자 깊이
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),  // 둥근 모서리
                ),
              ),
            ),
            
            darkTheme: ThemeData(
              // 다크 모드 테마 (HTML의 data-theme="dark"와 비슷)
              brightness: Brightness.dark,
              primarySwatch: Colors.blue,
              fontFamily: 'SF Pro Display',
              
              // 다크 모드 배경색들
              scaffoldBackgroundColor: Color(0xFF0a0a0a),
              cardColor: Color(0xFF1a1a1a),
              
              appBarTheme: AppBarTheme(
                backgroundColor: Color(0xFF1a1a1a),
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              
              cardTheme: CardTheme(
                color: Color(0xFF1a1a1a),
                elevation: 8,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            
            // 현재 테마 모드 설정
            themeMode: themeProvider.isDarkMode 
                ? ThemeMode.dark     // 다크 모드
                : ThemeMode.light,   // 라이트 모드
            
            // 앱의 첫 화면
            home: MainScreen(),
          );
        },
      ),
    );
  }
}