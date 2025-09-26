import 'package:flutter/material.dart';
import '../models/diary_entry.dart';

/// 일기 항목 위젯
/// 개별 일기 항목을 표시하는 카드 위젯
class DiaryEntryWidget extends StatelessWidget {
  final DiaryEntry entry;

  const DiaryEntryWidget({
    super.key,
    required this.entry,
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
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 상단: 기분과 시간
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // 기분 표시
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getMoodColor().withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      entry.moodEmoji,
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      entry.moodText,
                      style: TextStyle(
                        color: _getMoodColor(),
                        fontWeight: FontWeight.w500,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              
              // 작성 시간
              Text(
                _formatTime(entry.createdAt),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // 일기 내용
          Text(
            entry.content,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              height: 1.5,
            ),
          ),
          
          const SizedBox(height: 16),
          
          // 관련 목표들 (있을 경우)
          if (entry.goals.isNotEmpty) ...[
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: entry.goals.map((goal) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    goal,
                    style: TextStyle(
                      color: Theme.of(context).primaryColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
          ],
          
          // 하단 정보
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // 글자 수
              Text(
                '${entry.wordCount}글자',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[500],
                ),
              ),
              
              // 액션 버튼들
              Row(
                children: [
                  IconButton(
                    onPressed: () => _editEntry(context),
                    icon: const Icon(Icons.edit_outlined),
                    iconSize: 20,
                    tooltip: '수정',
                  ),
                  IconButton(
                    onPressed: () => _deleteEntry(context),
                    icon: const Icon(Icons.delete_outline),
                    iconSize: 20,
                    color: Colors.red[400],
                    tooltip: '삭제',
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 기분에 따른 색상 반환
  Color _getMoodColor() {
    switch (entry.mood) {
      case 1:
        return Colors.red;
      case 2:
        return Colors.orange;
      case 3:
        return Colors.amber;
      case 4:
        return Colors.green;
      case 5:
        return Colors.blue;
      default:
        return Colors.amber;
    }
  }

  /// 시간 포맷팅
  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.inDays == 0) {
      // 오늘
      return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays == 1) {
      // 어제
      return '어제 ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays < 7) {
      // 일주일 이내
      final weekdays = ['월', '화', '수', '목', '금', '토', '일'];
      final weekday = weekdays[dateTime.weekday - 1];
      return '$weekday요일 ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } else {
      // 그 외
      return '${dateTime.month}/${dateTime.day} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    }
  }

  /// 일기 수정
  void _editEntry(BuildContext context) {
    // TODO: 일기 수정 기능 구현
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('일기 수정 기능은 준비 중입니다')),
    );
  }

  /// 일기 삭제
  void _deleteEntry(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('일기 삭제'),
        content: const Text('이 일기를 삭제하시겠습니까?\n삭제된 일기는 복구할 수 없습니다.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('취소'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // TODO: 실제 삭제 로직 구현
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('일기가 삭제되었습니다')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('삭제'),
          ),
        ],
      ),
    );
  }
}


