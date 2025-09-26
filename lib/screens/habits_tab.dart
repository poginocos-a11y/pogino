// 습관 관리 탭 화면입니다
// HTML의 습관 페이지를 Flutter로 변환한 것입니다

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../providers/theme_provider.dart';
import '../providers/habit_provider.dart';
import '../widgets/habit_input_widget.dart';

class HabitsTab extends StatefulWidget {
  @override
  _HabitsTabState createState() => _HabitsTabState();
}

class _HabitsTabState extends State<HabitsTab> {
  // 새 습관 추가 폼을 보여줄지 결정하는 변수 (처음에는 숨김)
  bool _showAddForm = false;
  
  @override
  Widget build(BuildContext context) {
    // 테마와 습관 데이터를 가져옵니다
    final themeProvider = Provider.of<ThemeProvider>(context);
    final habitProvider = Provider.of<HabitProvider>(context);
    
    return SingleChildScrollView(
      // 화면 전체를 스크롤할 수 있게 만듭니다
      physics: BouncingScrollPhysics(),  // iPhone처럼 통통 튀는 효과
      padding: EdgeInsets.all(20.0),
      
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,  // 왼쪽 정렬
        children: [
          
          // === 상단 제목과 통계 ===
          _buildHeader(themeProvider, habitProvider),
          
          SizedBox(height: 24),
          
          // === 새 습관 추가 버튼 ===
          _buildAddHabitButton(themeProvider),
          
          // === 새 습관 추가 폼 (버튼을 누르면 나타남) ===
          if (_showAddForm) ...[
            SizedBox(height: 20),
            _buildAddHabitForm(themeProvider, habitProvider),
          ],
          
          SizedBox(height: 24),
          
          // === 오늘의 습관들 ===
          _buildTodayHabits(themeProvider, habitProvider),
          
          SizedBox(height: 24),
          
          // === 모든 습관 목록 ===
          _buildAllHabits(themeProvider, habitProvider),
          
          SizedBox(height: 100),  // 맨 아래 여백 (네비게이션 바와 겹치지 않게)
        ],
      ),
    );
  }
  
  // 상단 제목과 통계를 만드는 함수
  Widget _buildHeader(ThemeProvider themeProvider, HabitProvider habitProvider) {
    return Container(
      width: double.infinity,  // 화면 전체 너비 사용
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        // 카드 모양 만들기 (HTML의 .card와 같음)
        color: themeProvider.cardColor,
        borderRadius: BorderRadius.circular(16),  // 모서리를 둥글게
        boxShadow: [
          // 그림자 효과 추가
          BoxShadow(
            color: Colors.black.withOpacity(0.1),  // 반투명 검은색
            blurRadius: 20,  // 블러 정도
            offset: Offset(0, 10),  // 그림자 위치
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 제목
          Row(
            children: [
              Text(
                '◎',  // 습관을 나타내는 기호 (HTML과 같음)
                style: TextStyle(
                  fontSize: 32,
                  color: themeProvider.primaryColor,  // 메인 색상
                ),
              ),
              SizedBox(width: 12),
              Text(
                '습관 관리',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,  // 굵은 글씨
                  color: themeProvider.textColor,
                ),
              ),
            ],
          ),
          
          SizedBox(height: 16),
          
          // 간단한 설명
          Text(
            '매일 반복하는 좋은 습관을 만들어보세요!',
            style: TextStyle(
              fontSize: 16,
              color: themeProvider.secondaryTextColor,  // 연한 글씨색
            ),
          ),
          
          SizedBox(height: 20),
          
          // 통계 정보를 가로로 나열
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,  // 균등하게 배치
            children: [
              // 전체 습관 개수
              _buildStatCard(
                '전체 습관',
                '${habitProvider.totalHabitsCount}',
                themeProvider.textColor,
                themeProvider,
              ),
              // 오늘 완료한 습관 개수
              _buildStatCard(
                '오늘 완료',
                '${habitProvider.todayCompletedCount}',
                themeProvider.successColor,  // 성공 색상 (초록색)
                themeProvider,
              ),
              // 오늘 해야 하는 습관 개수
              _buildStatCard(
                '오늘 할 일',
                '${habitProvider.activeHabitsCount}',
                themeProvider.primaryColor,  // 메인 색상 (파란색)
                themeProvider,
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  // 작은 통계 카드를 만드는 함수
  Widget _buildStatCard(String title, String value, Color color, ThemeProvider themeProvider) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: themeProvider.backgroundColor,  // 배경색
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: themeProvider.borderColor),  // 테두리
      ),
      child: Column(
        children: [
          // 숫자 (크게)
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          SizedBox(height: 4),
          // 제목 (작게)
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: themeProvider.secondaryTextColor,
            ),
          ),
        ],
      ),
    );
  }
  
  // 새 습관 추가 버튼을 만드는 함수
  Widget _buildAddHabitButton(ThemeProvider themeProvider) {
    return SizedBox(
      width: double.infinity,  // 버튼이 화면 전체 너비를 차지
      child: ElevatedButton(
        // 버튼을 눌렀을 때 실행되는 함수
        onPressed: () {
          setState(() {
            _showAddForm = !_showAddForm;  // 폼 보이기/숨기기 토글
          });
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: themeProvider.primaryColor,  // 버튼 배경색
          foregroundColor: Colors.white,  // 버튼 글자색
          padding: EdgeInsets.symmetric(vertical: 16),  // 위아래 여백
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),  // 둥근 모서리
          ),
          elevation: 8,  // 그림자 높이
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,  // 가운데 정렬
          children: [
            Icon(
              _showAddForm ? Icons.close : Icons.add,  // 폼이 열려있으면 X, 아니면 +
              size: 20,
            ),
            SizedBox(width: 8),
            Text(
              _showAddForm ? '취소' : '새 습관 추가',  // 상태에 따라 텍스트 변경
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  // 새 습관 추가 폼을 만드는 함수
  Widget _buildAddHabitForm(ThemeProvider themeProvider, HabitProvider habitProvider) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: themeProvider.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: themeProvider.primaryColor, width: 2),  // 메인 색상 테두리
        boxShadow: [
          BoxShadow(
            color: themeProvider.primaryColor.withOpacity(0.1),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 폼 제목
          Text(
            '✨ 새로운 습관 만들기',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: themeProvider.primaryColor,
            ),
          ),
          SizedBox(height: 16),
          
          // 실제 입력 폼 (별도 위젯으로 분리)
          HabitInputWidget(
            onHabitCreated: () {
              // 습관이 성공적으로 만들어지면 폼을 숨깁니다
              setState(() {
                _showAddForm = false;
              });
            },
          ),
        ],
      ),
    );
  }
  
  // 오늘의 습관들을 보여주는 함수
  Widget _buildTodayHabits(ThemeProvider themeProvider, HabitProvider habitProvider) {
    // 오늘 해야 하는 습관들만 가져오기
    final todayHabits = habitProvider.getTodayHabits();
    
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
                '🌅',  // 아침을 나타내는 이모지
                style: TextStyle(fontSize: 24),
              ),
              SizedBox(width: 8),
              Text(
                '오늘의 습관',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: themeProvider.textColor,
                ),
              ),
              Spacer(),  // 오른쪽으로 밀어냄
              // 완료 진행률 표시
              Text(
                '${habitProvider.todayCompletedCount}/${todayHabits.length}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: themeProvider.primaryColor,
                ),
              ),
            ],
          ),
          
          SizedBox(height: 16),
          
          // 습관이 없을 때 메시지
          if (todayHabits.isEmpty)
            _buildEmptyHabitsMessage('오늘 할 습관이 없습니다', '새 습관을 추가해보세요!', themeProvider)
          else
            // 습관 목록
            Column(
              children: todayHabits
                  .map((habit) => _buildHabitCard(habit, themeProvider, habitProvider, true))
                  .toList(),
            ),
        ],
      ),
    );
  }
  
  // 모든 습관 목록을 보여주는 함수
  Widget _buildAllHabits(ThemeProvider themeProvider, HabitProvider habitProvider) {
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
                '📋',  // 목록을 나타내는 이모지
                style: TextStyle(fontSize: 24),
              ),
              SizedBox(width: 8),
              Text(
                '모든 습관',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: themeProvider.textColor,
                ),
              ),
            ],
          ),
          
          SizedBox(height: 16),
          
          // 습관이 없을 때 메시지
          if (habitProvider.habits.isEmpty)
            _buildEmptyHabitsMessage('아직 만든 습관이 없습니다', '첫 번째 습관을 만들어보세요!', themeProvider)
          else
            // 모든 습관 목록
            Column(
              children: habitProvider.habits
                  .map((habit) => _buildHabitCard(habit, themeProvider, habitProvider, false))
                  .toList(),
            ),
        ],
      ),
    );
  }
  
  // 습관이 없을 때 보여줄 메시지를 만드는 함수
  Widget _buildEmptyHabitsMessage(String title, String subtitle, ThemeProvider themeProvider) {
    return Container(
      padding: EdgeInsets.all(30),
      child: Column(
        children: [
          Text(
            '◯',  // 빈 원 (습관이 없음을 나타냄)
            style: TextStyle(
              fontSize: 48,
              color: themeProvider.secondaryTextColor,
            ),
          ),
          SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: themeProvider.textColor,
            ),
          ),
          SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 14,
              color: themeProvider.secondaryTextColor,
            ),
          ),
        ],
      ),
    );
  }
  
  // 개별 습관 카드를 만드는 함수
  Widget _buildHabitCard(habit, ThemeProvider themeProvider, HabitProvider habitProvider, bool isToday) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),  // 카드 사이 간격
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: themeProvider.backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          // 완료된 습관은 성공 색상 테두리
          color: habit.isCompletedToday 
              ? themeProvider.successColor 
              : themeProvider.borderColor,
          width: habit.isCompletedToday ? 2 : 1,
        ),
        boxShadow: habit.isCompletedToday ? [
          // 완료된 습관은 그림자 추가
          BoxShadow(
            color: themeProvider.successColor.withOpacity(0.2),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ] : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 상단: 체크박스, 이름, 연속 일수
          Row(
            children: [
              // 완료 체크박스
              GestureDetector(
                onTap: () {
                  // 체크박스를 누르면 완료 상태 변경
                  habitProvider.toggleHabitCompletion(habit.id);
                },
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: habit.isCompletedToday 
                        ? themeProvider.successColor  // 완료됐으면 초록색
                        : Colors.transparent,  // 미완료면 투명
                    border: Border.all(
                      color: habit.isCompletedToday 
                          ? themeProvider.successColor 
                          : themeProvider.borderColor,
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(14),  // 원형에 가깝게
                  ),
                  child: habit.isCompletedToday
                      ? Icon(
                          Icons.check,  // 체크 표시
                          size: 18,
                          color: Colors.white,
                        )
                      : null,
                ),
              ),
              
              SizedBox(width: 12),
              
              // 습관 이름과 설명
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.name,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: themeProvider.textColor,
                        // 완료된 습관은 줄 그어서 표시
                        decoration: habit.isCompletedToday 
                            ? TextDecoration.lineThrough 
                            : null,
                      ),
                    ),
                    if (habit.description.isNotEmpty) ...[
                      SizedBox(height: 4),
                      Text(
                        habit.description,
                        style: TextStyle(
                          fontSize: 14,
                          color: themeProvider.secondaryTextColor,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              
              // 연속 달성 일수 (오른쪽)
              if (habit.streak > 0)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: themeProvider.successColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '🔥 ${habit.streak}일',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: themeProvider.successColor,
                    ),
                  ),
                ),
            ],
          ),
          
          SizedBox(height: 12),
          
          // 하단: 시간, 빈도, 생성일 정보
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // 왼쪽: 시간과 빈도
              Row(
                children: [
                  Text(
                    '◑',  // 시간 아이콘 (HTML과 같음)
                    style: TextStyle(
                      fontSize: 14,
                      color: themeProvider.primaryColor,
                    ),
                  ),
                  SizedBox(width: 4),
                  Text(
                    habit.time,  // 예: "09:00"
                    style: TextStyle(
                      fontSize: 12,
                      color: themeProvider.secondaryTextColor,
                    ),
                  ),
                  SizedBox(width: 12),
                  Text(
                    '◎',  // 빈도 아이콘 (HTML과 같음)
                    style: TextStyle(
                      fontSize: 14,
                      color: themeProvider.primaryColor,
                    ),
                  ),
                  SizedBox(width: 4),
                  Text(
                    habit.frequency,  // 예: "매일"
                    style: TextStyle(
                      fontSize: 12,
                      color: themeProvider.secondaryTextColor,
                    ),
                  ),
                ],
              ),
              
              // 오른쪽: 생성일
              Text(
                DateFormat('MM.dd').format(habit.createdAt),  // 월.일 형식
                style: TextStyle(
                  fontSize: 12,
                  color: themeProvider.secondaryTextColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
