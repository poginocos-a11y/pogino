import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/chat_message.dart';

/// 채팅 메시지 위젯
/// 개별 채팅 메시지를 표시하는 위젯
class ChatMessageWidget extends StatelessWidget {
  final ChatMessage message;

  const ChatMessageWidget({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!message.isUser) ...[
          // AI 아바타
          CircleAvatar(
            backgroundColor: Colors.blue,
            radius: 20,
            child: const Icon(
              Icons.psychology,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
        ],
        
        // 메시지 내용
        Expanded(
          child: Column(
            crossAxisAlignment: message.isUser 
                ? CrossAxisAlignment.end 
                : CrossAxisAlignment.start,
            children: [
              // 메시지 카드
              Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.8,
                ),
                child: Card(
                  color: message.isUser 
                      ? Theme.of(context).primaryColor 
                      : Theme.of(context).cardColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 메시지 내용
                        SelectableText(
                          message.content,
                          style: TextStyle(
                            color: message.isUser 
                                ? Colors.white 
                                : Theme.of(context).textTheme.bodyLarge?.color,
                            fontSize: 14,
                            height: 1.4,
                          ),
                        ),
                        
                        const SizedBox(height: 8),
                        
                        // 시간과 액션 버튼
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // 시간
                            Text(
                              _formatTime(message.timestamp),
                              style: TextStyle(
                                color: message.isUser 
                                    ? Colors.white70 
                                    : Colors.grey[600],
                                fontSize: 12,
                              ),
                            ),
                            
                            // 복사 버튼 (AI 메시지만)
                            if (!message.isUser)
                              GestureDetector(
                                onTap: () => _copyToClipboard(context),
                                child: Icon(
                                  Icons.copy,
                                  size: 16,
                                  color: Colors.grey[600],
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              
              // 사용자 메시지의 경우 아바타를 오른쪽에 표시
              if (message.isUser) ...[
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    CircleAvatar(
                      backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                      radius: 16,
                      child: Icon(
                        Icons.person,
                        color: Theme.of(context).primaryColor,
                        size: 16,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        
        if (message.isUser) const SizedBox(width: 12),
      ],
    );
  }

  /// 시간 포맷팅
  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.inMinutes < 1) {
      return '방금 전';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}분 전';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}시간 전';
    } else if (difference.inDays == 1) {
      return '어제 ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } else {
      return '${dateTime.month}/${dateTime.day} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    }
  }

  /// 클립보드에 복사
  void _copyToClipboard(BuildContext context) {
    Clipboard.setData(ClipboardData(text: message.content));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('메시지가 복사되었습니다'),
        duration: Duration(seconds: 2),
      ),
    );
  }
}


