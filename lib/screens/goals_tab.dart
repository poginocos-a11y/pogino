// 목표 목록 탭 화면입니다
// HTML의 목표 페이지를 Flutter로 변환한 것입니다

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../providers/theme_provider.dart';
import '../providers/goal_provider.dart';
import '../models/goal.dart';

class GoalsTab extends StatefulWidget {
  @override
  _GoalsTabState createState() => _GoalsTabState();
}

class _GoalsTabState extends State<GoalsTab> {
  // 필터 상태 (전체/완료/진행중)
  String _selectedFilter = '전체';
  
  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final goalProvider = Provider.of<GoalProvider>(context);
    
    return Padding(
      padding: EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          
          // === 상단 제목과 필터 ===
          _buildHeader(themeProvider, goalProvider),
          
          SizedBox(height: 20),
          
          // === 목표 목록 ===
          Expanded(
            child: _buildGoalsList(themeProvider, goalProvider),
          ),
        ],
      ),
    );
  }
  
  // 상단 헤더 (제목과 필터)를 만드는 함수
  Widget _buildHeader(ThemeProvider themeProvider, GoalProvider goalProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 제목
        Text(
          '◉ 나의 목표',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: themeProvider.textColor,
          ),
        ),
        
        SizedBox(height: 16),
        
        // 통계 정보
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: themeProvider.cardColor,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('전체', goalProvider.totalGoalsCount, themeProvider.textColor),
              _buildStatItem('완료', goalProvider.completedGoalsCount, themeProvider.successColor),
              _buildStatItem('진행중', goalProvider.activeGoalsCount, themeProvider.primaryColor),
            ],
          ),
        ),
        
        SizedBox(height: 16),
        
        // 필터 버튼들
        Row(
          children: [
            _buildFilterButton('전체', themeProvider),
            SizedBox(width: 8),
            _buildFilterButton('진행중', themeProvider),
            SizedBox(width: 8),
            _buildFilterButton('완료', themeProvider),
          ],
        ),
      ],
    );
  }
  
  // 통계 항목을 만드는 함수
  Widget _buildStatItem(String label, int count, Color color) {
    return Column(
      children: [
        Text(
          '$count',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: color,
          ),
        ),
      ],
    );
  }
  
  // 필터 버튼을 만드는 함수
  Widget _buildFilterButton(String filter, ThemeProvider themeProvider) {
    final isSelected = _selectedFilter == filter;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = filter;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected 
              ? themeProvider.primaryColor 
              : themeProvider.backgroundColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected 
                ? themeProvider.primaryColor 
                : themeProvider.borderColor,
          ),
        ),
        child: Text(
          filter,
          style: TextStyle(
            color: isSelected 
                ? Colors.white 
                : themeProvider.textColor,
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
  
  // 목표 목록을 만드는 함수
  Widget _buildGoalsList(ThemeProvider themeProvider, GoalProvider goalProvider) {
    // 로딩 중일 때
    if (goalProvider.isLoading) {
      return Center(
        child: CircularProgressIndicator(
          color: themeProvider.primaryColor,
        ),
      );
    }
    
    // 오류가 있을 때
    if (goalProvider.errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '❌',
              style: TextStyle(fontSize: 48),
            ),
            SizedBox(height: 16),
            Text(
              goalProvider.errorMessage!,
              style: TextStyle(
                color: themeProvider.errorColor,
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => goalProvider.loadGoals(),
              style: ElevatedButton.styleFrom(
                backgroundColor: themeProvider.primaryColor,
                foregroundColor: Colors.white,
              ),
              child: Text('다시 시도'),
            ),
          ],
        ),
      );
    }
    
    // 필터링된 목표 목록 가져오기
    List<Goal> filteredGoals;
    switch (_selectedFilter) {
      case '완료':
        filteredGoals = goalProvider.getCompletedGoals();
        break;
      case '진행중':
        filteredGoals = goalProvider.getActiveGoals();
        break;
      default:
        filteredGoals = goalProvider.goals;
    }
    
    // 목표가 없을 때
    if (filteredGoals.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '◯',
              style: TextStyle(
                fontSize: 64,
                color: themeProvider.secondaryTextColor,
              ),
            ),
            SizedBox(height: 20),
            Text(
              _selectedFilter == '전체' 
                  ? '아직 설정한 목표가 없습니다'
                  : '$_selectedFilter 목표가 없습니다',
              style: TextStyle(
                fontSize: 18,
                color: themeProvider.secondaryTextColor,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 12),
            Text(
              _selectedFilter == '전체'
                  ? '홈 탭에서 첫 번째 목표를 설정해보세요!'
                  : '다른 필터를 선택해보세요.',
              style: TextStyle(
                fontSize: 14,
                color: themeProvider.secondaryTextColor,
              ),
            ),
          ],
        ),
      );
    }
    
    // 목표 목록 표시
    return ListView.builder(
      physics: BouncingScrollPhysics(),
      itemCount: filteredGoals.length,
      itemBuilder: (context, index) {
        final goal = filteredGoals[index];
        return _buildGoalCard(goal, themeProvider, goalProvider);
      },
    );
  }
  
  // 개별 목표 카드를 만드는 함수
  Widget _buildGoalCard(Goal goal, ThemeProvider themeProvider, GoalProvider goalProvider) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: themeProvider.cardColor,
        borderRadius: BorderRadius.circular(16),
        
        // 3D 효과
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 15,
            offset: Offset(0, 8),
          ),
        ],
        
        // 완료된 목표는 다른 색상 테두리
        border: goal.isCompleted 
            ? Border.all(color: themeProvider.successColor, width: 2)
            : null,
      ),
      
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            
            // 상단: 완료 체크박스와 제목
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 완료 체크박스
                GestureDetector(
                  onTap: () => goalProvider.toggleGoal(goal.id),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: goal.isCompleted 
                          ? themeProvider.successColor 
                          : Colors.transparent,
                      border: Border.all(
                        color: goal.isCompleted 
                            ? themeProvider.successColor 
                            : themeProvider.borderColor,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: goal.isCompleted
                        ? Icon(
                            Icons.check,
                            size: 18,
                            color: Colors.white,
                          )
                        : null,
                  ),
                ),
                
                SizedBox(width: 16),
                
                // 제목과 분류
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        goal.title,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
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
                          color: themeProvider.primaryColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                
                // 삭제 버튼
                IconButton(
                  onPressed: () => _showDeleteDialog(goal, goalProvider),
                  icon: Icon(
                    Icons.delete_outline,
                    color: themeProvider.errorColor,
                    size: 20,
                  ),
                ),
              ],
            ),
            
            SizedBox(height: 16),
            
            // 목표 설명
            Text(
              goal.description,
              style: TextStyle(
                fontSize: 14,
                color: themeProvider.secondaryTextColor,
                height: 1.4,
              ),
            ),
            
            SizedBox(height: 16),
            
            // 하단 정보 (생성일, 완성 예정일 등)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // 생성일
                Text(
                  '생성일: ${DateFormat('yyyy.MM.dd').format(goal.createdAt)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: themeProvider.secondaryTextColor,
                  ),
                ),
                
                // 완성 예정일 (있을 경우)
                if (goal.targetDate != null)
                  Text(
                    '목표일: ${DateFormat('yyyy.MM.dd').format(goal.targetDate!)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: goal.isCompleted 
                          ? themeProvider.successColor 
                          : themeProvider.primaryColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
            
            // 미디어 정보 (있을 경우)
            if (goal.imageUrl != null || goal.audioUrl != null) ...[
              SizedBox(height: 12),
              Row(
                children: [
                  if (goal.imageUrl != null) ...[
                    Text('◻', style: TextStyle(fontSize: 14, color: themeProvider.primaryColor)),
                    SizedBox(width: 4),
                    Text(
                      '이미지',
                      style: TextStyle(
                        fontSize: 12,
                        color: themeProvider.secondaryTextColor,
                      ),
                    ),
                  ],
                  
                  if (goal.imageUrl != null && goal.audioUrl != null)
                    Text(' • ', style: TextStyle(color: themeProvider.secondaryTextColor)),
                  
                  if (goal.audioUrl != null) ...[
                    Text('◉', style: TextStyle(fontSize: 14, color: themeProvider.primaryColor)),
                    SizedBox(width: 4),
                    Text(
                      '음성',
                      style: TextStyle(
                        fontSize: 12,
                        color: themeProvider.secondaryTextColor,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
  
  // 목표 삭제 확인 다이얼로그를 보여주는 함수
  void _showDeleteDialog(Goal goal, GoalProvider goalProvider) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: themeProvider.cardColor,
        title: Text(
          '목표 삭제',
          style: TextStyle(color: themeProvider.textColor),
        ),
        content: Text(
          '"${goal.title}" 목표를 삭제하시겠습니까?\n\n이 작업은 되돌릴 수 없습니다.',
          style: TextStyle(color: themeProvider.secondaryTextColor),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              '취소',
              style: TextStyle(color: themeProvider.secondaryTextColor),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              
              final success = await goalProvider.deleteGoal(goal.id);
              
              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('목표가 삭제되었습니다.'),
                    backgroundColor: themeProvider.successColor,
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(goalProvider.errorMessage ?? '삭제 중 오류가 발생했습니다.'),
                    backgroundColor: themeProvider.errorColor,
                  ),
                );
              }
            },
            child: Text(
              '삭제',
              style: TextStyle(color: themeProvider.errorColor),
            ),
          ),
        ],
      ),
    );
  }
}

