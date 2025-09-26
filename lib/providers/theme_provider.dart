// 앱의 테마(다크모드/라이트모드)를 관리하는 파일입니다
// HTML의 setTheme() 함수와 같은 역할을 합니다

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  // 현재 다크모드인지 확인하는 변수
  // HTML의 document.querySelector('.app').getAttribute('data-theme') === 'dark'와 비슷
  bool _isDarkMode = true;  // 기본값: 다크모드 (원래 HTML 앱처럼)
  
  // 외부에서 다크모드 상태를 확인할 수 있게 해주는 getter
  bool get isDarkMode => _isDarkMode;
  
  // ThemeProvider 생성자 - 앱 시작할 때 저장된 테마 설정을 불러옵니다
  ThemeProvider() {
    _loadThemeFromPrefs();
  }
  
  // 저장된 테마 설정을 불러오는 함수
  // HTML의 localStorage.getItem('theme')과 비슷한 역할
  void _loadThemeFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // 저장된 테마 설정이 있으면 불러오고, 없으면 다크모드가 기본값
      _isDarkMode = prefs.getBool('isDarkMode') ?? true;
      
      // 화면에 변화를 알려줍니다 (HTML의 DOM 업데이트와 비슷)
      notifyListeners();
      
      print('테마 설정 불러오기 완료: ${_isDarkMode ? '다크모드' : '라이트모드'}');
    } catch (e) {
      print('테마 설정 불러오기 실패: $e');
      // 오류가 발생하면 기본값(다크모드) 사용
      _isDarkMode = true;
    }
  }
  
  // 테마를 변경하는 함수
  // HTML의 setTheme() 함수와 정확히 같은 역할
  void toggleTheme() async {
    try {
      // 현재 테마와 반대로 바꿉니다
      _isDarkMode = !_isDarkMode;
      
      // 바뀐 테마를 기기에 저장합니다
      // HTML의 localStorage.setItem('theme', newTheme)과 비슷
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isDarkMode', _isDarkMode);
      
      // 화면에 변화를 알려줍니다
      notifyListeners();
      
      print('테마 변경 완료: ${_isDarkMode ? '다크모드' : '라이트모드'}');
    } catch (e) {
      print('테마 변경 실패: $e');
      // 오류가 발생하면 이전 상태로 되돌립니다
      _isDarkMode = !_isDarkMode;
    }
  }
  
  // 특정 테마로 설정하는 함수
  void setTheme(bool isDark) async {
    try {
      if (_isDarkMode == isDark) {
        // 이미 같은 테마라면 아무것도 하지 않습니다
        return;
      }
      
      _isDarkMode = isDark;
      
      // 바뀐 테마를 저장합니다
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isDarkMode', _isDarkMode);
      
      // 화면에 변화를 알려줍니다
      notifyListeners();
      
      print('테마 설정 완료: ${_isDarkMode ? '다크모드' : '라이트모드'}');
    } catch (e) {
      print('테마 설정 실패: $e');
    }
  }
  
  // 현재 테마에 맞는 색상을 가져오는 함수들
  // HTML의 CSS 변수들과 비슷한 역할 (var(--primary), var(--bg) 등)
  
  // 기본 배경색
  Color get backgroundColor {
    return _isDarkMode ? Color(0xFF0a0a0a) : Colors.white;
  }
  
  // 카드 배경색
  Color get cardColor {
    return _isDarkMode ? Color(0xFF1a1a1a) : Color(0xFFF8F9FA);
  }
  
  // 기본 텍스트 색상
  Color get textColor {
    return _isDarkMode ? Colors.white : Colors.black;
  }
  
  // 보조 텍스트 색상 (회색 텍스트)
  Color get secondaryTextColor {
    return _isDarkMode ? Colors.grey[400]! : Colors.grey[600]!;
  }
  
  // 기본 강조 색상 (버튼, 링크 등)
  Color get primaryColor {
    return _isDarkMode ? Color(0xFF007AFF) : Color(0xFF007AFF);  // iOS 블루
  }
  
  // 테두리 색상
  Color get borderColor {
    return _isDarkMode ? Color(0xFF333333) : Color(0xFFE5E5E7);
  }
  
  // 성공 색상 (완료된 목표 등)
  Color get successColor {
    return _isDarkMode ? Color(0xFF34C759) : Color(0xFF28A745);
  }
  
  // 경고 색상
  Color get warningColor {
    return _isDarkMode ? Color(0xFFFF9500) : Color(0xFFFFC107);
  }
  
  // 오류 색상
  Color get errorColor {
    return _isDarkMode ? Color(0xFFFF3B30) : Color(0xFFDC3545);
  }
}