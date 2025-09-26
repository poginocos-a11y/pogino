/// 채팅 메시지 모델 클래스
/// AI 챗봇과의 대화 메시지를 담는 데이터 모델
class ChatMessage {
  final String id; // 메시지 고유 ID
  final String content; // 메시지 내용
  final bool isUser; // 사용자 메시지 여부 (true: 사용자, false: AI)
  final DateTime timestamp; // 메시지 전송 시간

  ChatMessage({
    required this.id,
    required this.content,
    required this.isUser,
    required this.timestamp,
  });

  /// ChatMessage 객체 복사 (일부 필드 수정)
  ChatMessage copyWith({
    String? id,
    String? content,
    bool? isUser,
    DateTime? timestamp,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      content: content ?? this.content,
      isUser: isUser ?? this.isUser,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  /// JSON에서 ChatMessage 객체 생성
  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] ?? '',
      content: json['content'] ?? '',
      isUser: json['isUser'] ?? false,
      timestamp: DateTime.parse(json['timestamp']),
    );
  }

  /// ChatMessage 객체를 JSON으로 변환
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'isUser': isUser,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  /// 메시지가 오늘 전송되었는지 확인
  bool get isToday {
    final now = DateTime.now();
    return timestamp.year == now.year &&
           timestamp.month == now.month &&
           timestamp.day == now.day;
  }

  /// 메시지 전송 후 경과 시간 (분 단위)
  int get minutesAgo {
    final now = DateTime.now();
    return now.difference(timestamp).inMinutes;
  }

  /// 메시지 내용의 글자 수
  int get characterCount {
    return content.length;
  }

  /// 메시지가 길어서 요약이 필요한지 확인
  bool get needsSummary {
    return content.length > 500;
  }

  /// 메시지 요약 (처음 100글자)
  String get summary {
    if (content.length <= 100) {
      return content;
    }
    return '${content.substring(0, 100)}...';
  }

  /// 메시지 타입에 따른 아바타 아이콘
  String get avatarIcon {
    return isUser ? '👤' : '🤖';
  }

  /// 메시지 타입에 따른 배경색 (헥스 코드)
  String get backgroundColor {
    return isUser ? '#2196F3' : '#4CAF50';
  }
}


