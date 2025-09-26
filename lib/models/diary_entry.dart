import 'package:cloud_firestore/cloud_firestore.dart';

/// 일기 항목 모델 클래스
/// 사용자의 목표 달성 일기를 담는 데이터 모델
class DiaryEntry {
  final String id; // 일기 고유 ID
  final DateTime date; // 일기 날짜
  final String content; // 일기 내용
  final int mood; // 기분 점수 (1-5)
  final List<String> goals; // 관련 목표들
  final DateTime createdAt; // 작성 일시
  final DateTime? updatedAt; // 수정 일시

  DiaryEntry({
    required this.id,
    required this.date,
    required this.content,
    required this.mood,
    required this.goals,
    required this.createdAt,
    this.updatedAt,
  });

  /// Firestore 문서에서 DiaryEntry 객체 생성
  factory DiaryEntry.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    return DiaryEntry(
      id: doc.id,
      date: (data['date'] as Timestamp).toDate(),
      content: data['content'] ?? '',
      mood: data['mood'] ?? 3,
      goals: List<String>.from(data['goals'] ?? []),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: data['updatedAt'] != null 
          ? (data['updatedAt'] as Timestamp).toDate() 
          : null,
    );
  }

  /// DiaryEntry 객체를 Firestore 문서로 변환
  Map<String, dynamic> toFirestore() {
    return {
      'date': Timestamp.fromDate(date),
      'content': content,
      'mood': mood,
      'goals': goals,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null 
          ? Timestamp.fromDate(updatedAt!) 
          : null,
    };
  }

  /// DiaryEntry 객체 복사 (일부 필드 수정)
  DiaryEntry copyWith({
    String? id,
    DateTime? date,
    String? content,
    int? mood,
    List<String>? goals,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DiaryEntry(
      id: id ?? this.id,
      date: date ?? this.date,
      content: content ?? this.content,
      mood: mood ?? this.mood,
      goals: goals ?? this.goals,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// 기분 점수에 따른 이모지 반환
  String get moodEmoji {
    switch (mood) {
      case 1:
        return '😢'; // 매우 나쁨
      case 2:
        return '😕'; // 나쁨
      case 3:
        return '😐'; // 보통
      case 4:
        return '😊'; // 좋음
      case 5:
        return '😄'; // 매우 좋음
      default:
        return '😐'; // 기본값
    }
  }

  /// 기분 점수에 따른 텍스트 반환
  String get moodText {
    switch (mood) {
      case 1:
        return '매우 나쁨';
      case 2:
        return '나쁨';
      case 3:
        return '보통';
      case 4:
        return '좋음';
      case 5:
        return '매우 좋음';
      default:
        return '보통';
    }
  }

  /// 기분 점수에 따른 색상 반환
  String get moodColor {
    switch (mood) {
      case 1:
        return '#F44336'; // 빨간색
      case 2:
        return '#FF9800'; // 주황색
      case 3:
        return '#FFC107'; // 노란색
      case 4:
        return '#4CAF50'; // 초록색
      case 5:
        return '#2196F3'; // 파란색
      default:
        return '#FFC107'; // 기본값 (노란색)
    }
  }

  /// 일기 내용의 글자 수
  int get wordCount {
    return content.length;
  }

  /// 일기가 오늘 작성되었는지 확인
  bool get isToday {
    final now = DateTime.now();
    return date.year == now.year &&
           date.month == now.month &&
           date.day == now.day;
  }

  /// 일기 작성 후 경과 시간 (일 단위)
  int get daysAgo {
    final now = DateTime.now();
    return now.difference(date).inDays;
  }

  /// 일기 내용 요약 (처음 100글자)
  String get summary {
    if (content.length <= 100) {
      return content;
    }
    return '${content.substring(0, 100)}...';
  }
}


