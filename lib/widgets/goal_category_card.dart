import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/goal_model.dart';
import '../providers/goal_provider.dart';
import '../providers/user_provider.dart';

/// 목표 카테고리 카드 위젯
/// 카테고리별 목표를 표시하는 카드 위젯
class GoalCategoryCard extends StatelessWidget {
  final Goal goal;

  const GoalCategoryCard({
    super.key,
    required this.goal,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: goal.isCompleted
            ? Border.all(color: Colors.green.withOpacity(0.3))
            : goal.isOverdue
            ? Border.all(color: Colors.red.withOpacity(0.3))
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 상단: 상태 배지와 메뉴
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // 상태 배지
              _buildStatusBadge(),
              
              // 메뉴 버튼
              PopupMenuButton<String>(
                onSelected: (value) => _handleMenuAction(context, value),
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined),
                        SizedBox(width: 8),
                        Text('수정'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline, color: Colors.red),
                        SizedBox(width: 8),
                        Text('삭제', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // 목표 제목
          Text(
            goal.title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              decoration: goal.isCompleted 
                  ? TextDecoration.lineThrough 
                  : null,
              color: goal.isCompleted 
                  ? Colors.grey[500] 
                  : null,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          
          // 목표 설명
          if (goal.description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              goal.description,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: goal.isCompleted 
                    ? Colors.grey[400] 
                    : Colors.grey[600],
                decoration: goal.isCompleted 
                    ? TextDecoration.lineThrough 
                    : null,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          
          const SizedBox(height: 16),
          
          // 하단: 진행률과 날짜 정보
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // 미디어 아이콘
              Row(
                children: [
                  if (goal.imageUrl != null)
                    Icon(
                      Icons.image,
                      size: 16,
                      color: Colors.grey[500],
                    ),
                  if (goal.imageUrl != null && goal.audioUrl != null)
                    const SizedBox(width: 8),
                  if (goal.audioUrl != null)
                    Icon(
                      Icons.mic,
                      size: 16,
                      color: Colors.grey[500],
                    ),
                ],
              ),
              
              // 날짜 정보
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (goal.targetDate != null) ...[
                    Text(
                      _getTargetDateText(),
                      style: TextStyle(
                        color: goal.isOverdue 
                            ? Colors.red 
                            : Colors.grey[600],
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                  ],
                  Text(
                    _formatDate(goal.createdAt),
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // 완료 버튼
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _toggleCompletion(context),
              icon: Icon(
                goal.isCompleted 
                    ? Icons.check_circle 
                    : Icons.radio_button_unchecked,
                size: 20,
              ),
              label: Text(
                goal.isCompleted ? '완료됨' : '완료로 표시',
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: goal.isCompleted 
                    ? Colors.green 
                    : Theme.of(context).primaryColor,
                side: BorderSide(
                  color: goal.isCompleted 
                      ? Colors.green 
                      : Theme.of(context).primaryColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 상태 배지 위젯
  Widget _buildStatusBadge() {
    Color color;
    String text;
    IconData icon;
    
    if (goal.isCompleted) {
      color = Colors.green;
      text = '완료';
      icon = Icons.check_circle;
    } else if (goal.isOverdue) {
      color = Colors.red;
      text = '지연';
      icon = Icons.schedule;
    } else {
      color = Colors.blue;
      text = '진행중';
      icon = Icons.play_circle;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  /// 목표 달성일까지 남은 시간 텍스트
  String _getTargetDateText() {
    if (goal.targetDate == null) return '';
    
    final daysUntil = goal.daysUntilTarget;
    if (daysUntil == null) return '';
    
    if (daysUntil < 0) {
      return '${(-daysUntil)}일 지남';
    } else if (daysUntil == 0) {
      return '오늘까지';
    } else if (daysUntil < 30) {
      return '$daysUntil일 남음';
    } else if (daysUntil < 365) {
      final months = (daysUntil / 30).round();
      return '$months개월 남음';
    } else {
      final years = (daysUntil / 365).round();
      return '$years년 남음';
    }
  }

  /// 날짜 포맷팅
  String _formatDate(DateTime date) {
    return '${date.year}.${date.month.toString().padLeft(2, '0')}.${date.day.toString().padLeft(2, '0')}';
  }

  /// 완료 상태 토글
  void _toggleCompletion(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final goalProvider = Provider.of<GoalProvider>(context, listen: false);
    
    if (userProvider.firebaseUser != null) {
      goalProvider.toggleGoalCompletion(
        goal.id,
        userProvider.firebaseUser!.uid,
      );
    }
  }

  /// 메뉴 액션 처리
  void _handleMenuAction(BuildContext context, String action) {
    switch (action) {
      case 'edit':
        // TODO: 목표 편집 화면으로 이동
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('편집 기능은 준비 중입니다')),
        );
        break;
      case 'delete':
        _showDeleteConfirmation(context);
        break;
    }
  }

  /// 삭제 확인 다이얼로그
  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('목표 삭제'),
        content: const Text('이 목표를 삭제하시겠습니까?\n삭제된 목표는 복구할 수 없습니다.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('취소'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteGoal(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('삭제'),
          ),
        ],
      ),
    );
  }

  /// 목표 삭제
  void _deleteGoal(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final goalProvider = Provider.of<GoalProvider>(context, listen: false);
    
    if (userProvider.firebaseUser != null) {
      goalProvider.deleteGoal(goal.id, userProvider.firebaseUser!.uid);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('목표가 삭제되었습니다')),
      );
    }
  }
}


