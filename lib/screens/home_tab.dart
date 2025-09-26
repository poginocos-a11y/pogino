// 홈 탭 화면입니다
// HTML의 홈 페이지와 목표 설정 기능을 Flutter로 변환한 것입니다

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../providers/theme_provider.dart';
import '../providers/goal_provider.dart';
import '../providers/user_provider.dart';
import '../widgets/goal_input_widget.dart';    // 목표 입력 위젯 (따로 만들 예정)
import '../widgets/daily_goals_widget.dart';   // 오늘의 목표 위젯 (따로 만들 예정)

class HomeTab extends StatefulWidget {
  @override
  _HomeTabState createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  
  @override
  Widget build(BuildContext context) {
    // 테마와 데이터 Provider들을 가져옵니다
    final themeProvider = Provider.of<ThemeProvider>(context);
    final goalProvider = Provider.of<GoalProvider>(context);
    final userProvider = Provider.of<UserProvider>(context);
    
    return SingleChildScrollView(
      // 전체 화면을 스크롤 가능하게 만듭니다
      physics: BouncingScrollPhysics(),  // iOS 스타일 바운스 효과
      
      child: Padding(
        padding: EdgeInsets.all(20.0),  // 전체 여백
        
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,  // 왼쪽 정렬
          children: [
            
            // === 상단 환영 메시지 영역 ===
            // HTML의 상단 greeting 부분과 같음
            _buildWelcomeSection(themeProvider, userProvider),
            
            SizedBox(height: 30),  // 간격
            
            // === 목표 설정 영역 ===
            // HTML의 목표 입력 폼과 같은 역할
            _buildGoalInputSection(themeProvider, goalProvider),
            
            SizedBox(height: 30),  // 간격
            
            // === 오늘의 목표 영역 ===
            // HTML의 최근 목표 표시 부분과 같음
            _buildTodayGoalsSection(themeProvider, goalProvider),
            
            SizedBox(height: 30),  // 간격
            
            // === 성취 현황 요약 ===
            // HTML의 통계 정보와 같음
            _buildStatsSection(themeProvider, goalProvider),
            
            SizedBox(height: 100),  // 하단 여백 (네비게이션 바와 겹치지 않게)
          ],
        ),
      ),
    );
  }
  
  // 상단 환영 메시지를 만드는 함수
  Widget _buildWelcomeSection(ThemeProvider themeProvider, UserProvider userProvider) {
    // 현재 시간에 따라 인사말 결정 (HTML의 greeting 로직과 같음)
    final hour = DateTime.now().hour;
    String greeting;
    
    if (hour < 12) {
      greeting = '좋은 아침이에요';
    } else if (hour < 18) {
      greeting = '좋은 오후에요';
    } else {
      greeting = '좋은 저녁이에요';
    }
    
    // 사용자 이름 (로그인했으면 실제 이름, 아니면 기본값)
    final userName = userProvider.userName ?? '목표 달성자';
    
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        // 카드 스타일 (HTML의 .card CSS와 같음)
        color: themeProvider.cardColor,
        borderRadius: BorderRadius.circular(16),
        
        // 그라데이션 배경 (HTML의 linear-gradient와 같음)
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: themeProvider.isDarkMode 
              ? [Color(0xFF1a1a1a), Color(0xFF2d2d2d)]
              : [Colors.white, Color(0xFFF8F9FA)],
        ),
        
        // 그림자 효과
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 인사말
          Text(
            greeting,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: themeProvider.textColor,
            ),
          ),
          
          SizedBox(height: 8),
          
          // 사용자 이름
          Text(
            '$userName님!',
            style: TextStyle(
              fontSize: 20,
              color: themeProvider.primaryColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          
          SizedBox(height: 12),
          
          // 오늘 날짜
          Text(
            DateFormat('yyyy년 M월 d일 EEEE', 'ko_KR').format(DateTime.now()),
            style: TextStyle(
              fontSize: 14,
              color: themeProvider.secondaryTextColor,
            ),
          ),
        ],
      ),
    );
  }
  
  // 목표 설정 영역을 만드는 함수
  Widget _buildGoalInputSection(ThemeProvider themeProvider, GoalProvider goalProvider) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: themeProvider.cardColor,
        borderRadius: BorderRadius.circular(16),
        
        // 3D 효과 (HTML의 transform과 같음)
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 섹션 제목
          Row(
            children: [
              Text(
                '◈',  // HTML의 아이콘과 같음
                style: TextStyle(fontSize: 24, color: themeProvider.primaryColor),
              ),
              SizedBox(width: 8),
              Text(
                '새로운 목표 설정',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: themeProvider.textColor,
                ),
              ),
            ],
          ),
          
          SizedBox(height: 20),
          
          // 목표 입력 위젯 (별도 파일에서 구현)
          GoalInputWidget(),
        ],
      ),
    );
  }
  
  // 오늘의 목표 섹션을 만드는 함수
  Widget _buildTodayGoalsSection(ThemeProvider themeProvider, GoalProvider goalProvider) {
    // 최근 목표 3개 가져오기
    final recentGoals = goalProvider.goals.take(3).toList();
    
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: themeProvider.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 섹션 제목
          Row(
            children: [
              Text(
                '⌂',
                style: TextStyle(fontSize: 24, color: themeProvider.primaryColor),
              ),
              SizedBox(width: 8),
              Text(
                '최근 목표',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: themeProvider.textColor,
                ),
              ),
            ],
          ),
          
          SizedBox(height: 20),
          
          // 목표가 있으면 목록 표시, 없으면 안내 메시지
          recentGoals.isEmpty
              ? _buildEmptyGoalsMessage(themeProvider)
              : Column(
                  children: recentGoals.map((goal) => 
                    _buildGoalCard(goal, themeProvider, goalProvider)
                  ).toList(),
                ),
        ],
      ),
    );
  }
  
  // 목표가 없을 때 표시할 메시지
  Widget _buildEmptyGoalsMessage(ThemeProvider themeProvider) {
    return Container(
      padding: EdgeInsets.all(20),
      child: Column(
        children: [
          Text(
            '◯',
            style: TextStyle(
              fontSize: 48,
              color: themeProvider.secondaryTextColor,
            ),
          ),
          SizedBox(height: 12),
          Text(
            '아직 설정한 목표가 없습니다',
            style: TextStyle(
              fontSize: 16,
              color: themeProvider.secondaryTextColor,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 8),
          Text(
            '위에서 첫 번째 목표를 설정해보세요!',
            style: TextStyle(
              fontSize: 14,
              color: themeProvider.secondaryTextColor,
            ),
          ),
        ],
      ),
    );
  }
  
  // 개별 목표 카드를 만드는 함수
  Widget _buildGoalCard(goal, ThemeProvider themeProvider, GoalProvider goalProvider) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: themeProvider.backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: themeProvider.borderColor,
          width: 1,
        ),
      ),
      
      child: Row(
        children: [
          // 완료 체크박스
          GestureDetector(
            onTap: () => goalProvider.toggleGoal(goal.id),
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: goal.isCompleted 
                    ? themeProvider.primaryColor 
                    : Colors.transparent,
                border: Border.all(
                  color: themeProvider.primaryColor,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: goal.isCompleted
                  ? Icon(
                      Icons.check,
                      size: 16,
                      color: Colors.white,
                    )
                  : null,
            ),
          ),
          
          SizedBox(width: 12),
          
          // 목표 정보
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  goal.title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: themeProvider.textColor,
                    decoration: goal.isCompleted 
                        ? TextDecoration.lineThrough 
                        : null,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  goal.category,
                  style: TextStyle(
                    fontSize: 12,
                    color: themeProvider.secondaryTextColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  // 성취 현황 섹션을 만드는 함수
  Widget _buildStatsSection(ThemeProvider themeProvider, GoalProvider goalProvider) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: themeProvider.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '📊 성취 현황',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: themeProvider.textColor,
            ),
          ),
          
          SizedBox(height: 20),
          
          // 통계 정보 그리드
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('전체 목표', goalProvider.totalGoalsCount.toString(), themeProvider),
              _buildStatItem('완료된 목표', goalProvider.completedGoalsCount.toString(), themeProvider),
              _buildStatItem('진행중 목표', goalProvider.activeGoalsCount.toString(), themeProvider),
            ],
          ),
        ],
      ),
    );
  }
  
  // 개별 통계 항목을 만드는 함수
  Widget _buildStatItem(String title, String value, ThemeProvider themeProvider) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: themeProvider.primaryColor,
          ),
        ),
        SizedBox(height: 4),
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            color: themeProvider.secondaryTextColor,
          ),
        ),
      ],
    );
  }
}

