// Pogino 앱의 메인 화면입니다
// HTML의 전체 구조와 하단 네비게이션을 Flutter로 변환한 것입니다

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// 우리가 만든 Provider들 (데이터 관리자들)
import '../providers/theme_provider.dart';
import '../providers/user_provider.dart';
import '../providers/goal_provider.dart';

// 각 탭에서 보여줄 화면들
import 'home_tab.dart';          // 홈 탭 (목표 설정)
import 'goals_tab.dart';         // 목표 탭 (목표 목록)
import 'habits_tab.dart';        // 습관 탭 (습관 관리)
import 'ai_coach_tab.dart';      // AI 코치 탭 (상담)
import 'profile_tab.dart';       // 프로필 탭 (사용자 정보)

class MainScreen extends StatefulWidget {
  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  // 현재 선택된 탭의 번호 (0: 홈, 1: 목표, 2: 습관, 3: AI코치, 4: 프로필)
  // HTML의 loadPage() 함수에서 관리하던 현재 페이지와 같은 역할
  int _currentTabIndex = 0;
  
  // 각 탭에서 보여줄 화면들의 리스트
  // HTML의 getHomePage(), getGoalsPage() 등과 같은 역할
  final List<Widget> _tabScreens = [
    HomeTab(),        // 0: 홈 화면 (목표 설정)
    GoalsTab(),       // 1: 목표 화면 (목표 목록 보기)
    HabitsTab(),      // 2: 습관 화면 (습관 관리)
    AiCoachTab(),     // 3: AI 코치 화면 (상담)
    ProfileTab(),     // 4: 프로필 화면 (사용자 정보)
  ];
  
  @override
  Widget build(BuildContext context) {
    // 테마 정보를 가져옵니다 (다크모드/라이트모드)
    final themeProvider = Provider.of<ThemeProvider>(context);
    
    return Scaffold(
      // 앱의 기본 배경색
      backgroundColor: themeProvider.backgroundColor,
      
      // 상단 앱바 (HTML의 header와 같은 역할)
      appBar: AppBar(
        // 앱바의 높이를 조금 높게 설정
        toolbarHeight: 70,
        
        // 앱바 배경색 (테마에 따라 변경)
        backgroundColor: themeProvider.cardColor,
        
        // 앱바 제목 중앙 정렬
        centerTitle: true,
        
        // 앱 제목 (HTML의 <h1>POGINO</h1>과 같음)
        title: Text(
          'POGINO',
          style: TextStyle(
            color: themeProvider.textColor,        // 테마에 맞는 글자색
            fontSize: 24,                          // 글자 크기
            fontWeight: FontWeight.bold,           // 굵은 글씨
            letterSpacing: 2.0,                    // 글자 간격 (스타일리시하게)
          ),
        ),
        
        // 앱바 그림자 효과 제거 (깔끔한 디자인을 위해)
        elevation: 0,
        
        // 앱바 하단에 얇은 테두리 추가
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(1.0),
          child: Container(
            color: themeProvider.borderColor,
            height: 1.0,
          ),
        ),
      ),
      
      // 메인 콘텐츠 영역 (HTML의 <main>과 같은 역할)
      body: Container(
        width: double.infinity,         // 화면 전체 너비 사용
        height: double.infinity,        // 화면 전체 높이 사용
        
        // 3D 효과를 위한 Transform (HTML의 CSS transform과 같음)
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)     // 원근법 설정
            ..rotateX(0.02),            // 살짝 회전 (3D 효과)
          
          // 현재 선택된 탭의 화면을 보여줍니다
          child: _tabScreens[_currentTabIndex],
        ),
      ),
      
      // 하단 네비게이션 바 (HTML의 .bottom-nav와 같은 역할)
      bottomNavigationBar: Container(
        // 하단 네비게이션의 배경 및 그림자 효과
        decoration: BoxDecoration(
          color: themeProvider.cardColor,
          border: Border(
            top: BorderSide(
              color: themeProvider.borderColor,
              width: 1.0,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: Offset(0, -5),
            ),
          ],
        ),
        
        // 실제 네비게이션 바
        child: BottomNavigationBar(
          // 현재 선택된 탭
          currentIndex: _currentTabIndex,
          
          // 탭을 클릭했을 때 실행되는 함수
          // HTML의 loadPage() 함수와 같은 역할
          onTap: (index) {
            setState(() {
              _currentTabIndex = index;
            });
          },
          
          // 네비게이션 바 스타일 설정
          type: BottomNavigationBarType.fixed,    // 5개 탭 모두 고정 표시
          backgroundColor: Colors.transparent,    // 투명 배경 (위에서 설정한 배경 사용)
          elevation: 0,                          // 그림자 제거
          
          // 선택된 탭의 색상
          selectedItemColor: themeProvider.primaryColor,
          
          // 선택되지 않은 탭의 색상
          unselectedItemColor: themeProvider.secondaryTextColor,
          
          // 탭 아이템들의 크기
          selectedFontSize: 12,
          unselectedFontSize: 10,
          
          // 각 탭의 정보들 (HTML의 nav-item들과 같음)
          items: [
            // 홈 탭 (HTML의 ⌂ Home)
            BottomNavigationBarItem(
              icon: _buildNavIcon('⌂', 0),
              label: 'Home',
            ),
            
            // 목표 탭 (HTML의 ◉ Goals)
            BottomNavigationBarItem(
              icon: _buildNavIcon('◉', 1),
              label: 'Goals',
            ),
            
            // 습관 탭 (HTML의 ◎ Habits)
            BottomNavigationBarItem(
              icon: _buildNavIcon('◎', 2),
              label: 'Habits',
            ),
            
            // AI 코치 탭 (HTML의 ◆ AI Coach)
            BottomNavigationBarItem(
              icon: _buildNavIcon('◆', 3),
              label: 'AI Coach',
            ),
            
            // 프로필 탭 (HTML의 ◯ Profile)
            BottomNavigationBarItem(
              icon: _buildNavIcon('◯', 4),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
  
  // 네비게이션 아이콘을 만드는 함수
  // HTML의 CSS 호버 효과와 비슷한 애니메이션을 추가합니다
  Widget _buildNavIcon(String emoji, int index) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isSelected = _currentTabIndex == index;  // 현재 선택된 탭인지 확인
    
    return AnimatedContainer(
      // 애니메이션 지속 시간
      duration: Duration(milliseconds: 200),
      
      // 3D 효과를 위한 Transform
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.001)
        ..translate(0.0, 0.0, isSelected ? 5.0 : 0.0),  // 선택된 탭은 앞으로 나옴
      
      // 아이콘 컨테이너 스타일
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isSelected 
            ? themeProvider.primaryColor.withOpacity(0.1)  // 선택된 탭은 배경색 추가
            : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        
        // 선택된 탭에만 그림자 효과
        boxShadow: isSelected ? [
          BoxShadow(
            color: themeProvider.primaryColor.withOpacity(0.3),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ] : null,
      ),
      
      // 아이콘 텍스트
      child: Text(
        emoji,
        style: TextStyle(
          fontSize: isSelected ? 20 : 18,  // 선택된 탭은 더 크게
          color: isSelected 
              ? themeProvider.primaryColor 
              : themeProvider.secondaryTextColor,
        ),
      ),
    );
  }
}