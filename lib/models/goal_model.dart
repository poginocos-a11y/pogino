import 'package:cloud_firestore/cloud_firestore.dart';

/// 목표 카테고리 열거형
/// 사용자가 설정할 수 있는 다양한 목표 기간
enum GoalCategory {
  daily('일일 목표'),
  yearly('1년 목표'),
  fiveYear('5년 목표'),
  tenYear('10년 목표'),
  lifetime('인생 목표'),
  custom('사용자 정의');

  const GoalCategory(this.displayName);
  final String displayName;
}

/// 목표 모델 클래스
/// 사용자의 목표 정보를 담는 데이터 모델
class Goal {
  final String id;
  final String title; // 목표 제목
  final String description; // 목표 설명
  final GoalCategory category; // 목표 카테고리
  final String? imageUrl; // 첨부 이미지 URL
  final String? audioUrl; // 첨부 음성 URL
  final List<DateTime> reminderTimes; // 알림 시간 목록
  final bool isCompleted; // 완료 여부
  final DateTime createdAt; // 생성 일시
  final DateTime? completedAt; // 완료 일시
  final DateTime? targetDate; // 목표 달성 예정일
  final int customYears; // 사용자 정의 연도 (카테고리가 custom일 때)

  Goal({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    this.imageUrl,
    this.audioUrl,
    required this.reminderTimes,
    this.isCompleted = false,
    required this.createdAt,
    this.completedAt,
    this.targetDate,
    this.customYears = 1,
  });

  /// Firestore 문서에서 Goal 객체 생성
  factory Goal.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    return Goal(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      category: GoalCategory.values.firstWhere(
        (cat) => cat.name == data['category'],
        orElse: () => GoalCategory.daily,
      ),
      imageUrl: data['imageUrl'],
      audioUrl: data['audioUrl'],
      reminderTimes: (data['reminderTimes'] as List<dynamic>?)
          ?.map((timestamp) => (timestamp as Timestamp).toDate())
          .toList() ?? [],
      isCompleted: data['isCompleted'] ?? false,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      completedAt: data['completedAt'] != null 
          ? (data['completedAt'] as Timestamp).toDate() 
          : null,
      targetDate: data['targetDate'] != null 
          ? (data['targetDate'] as Timestamp).toDate() 
          : null,
      customYears: data['customYears'] ?? 1,
    );
  }

  /// Goal 객체를 Firestore 문서로 변환
  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'category': category.name,
      'imageUrl': imageUrl,
      'audioUrl': audioUrl,
      'reminderTimes': reminderTimes
          .map((dateTime) => Timestamp.fromDate(dateTime))
          .toList(),
      'isCompleted': isCompleted,
      'createdAt': Timestamp.fromDate(createdAt),
      'completedAt': completedAt != null 
          ? Timestamp.fromDate(completedAt!) 
          : null,
      'targetDate': targetDate != null 
          ? Timestamp.fromDate(targetDate!) 
          : null,
      'customYears': customYears,
    };
  }

  /// Goal 객체 복사 (일부 필드 수정)
  Goal copyWith({
    String? id,
    String? title,
    String? description,
    GoalCategory? category,
    String? imageUrl,
    String? audioUrl,
    List<DateTime>? reminderTimes,
    bool? isCompleted,
    DateTime? createdAt,
    DateTime? completedAt,
    DateTime? targetDate,
    int? customYears,
  }) {
    return Goal(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
      audioUrl: audioUrl ?? this.audioUrl,
      reminderTimes: reminderTimes ?? this.reminderTimes,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      targetDate: targetDate ?? this.targetDate,
      customYears: customYears ?? this.customYears,
    );
  }

  /// 목표 달성까지 남은 일수 계산
  int? get daysUntilTarget {
    if (targetDate == null) return null;
    
    final now = DateTime.now();
    final difference = targetDate!.difference(now);
    
    return difference.inDays;
  }

  /// 목표가 지났는지 확인
  bool get isOverdue {
    if (targetDate == null || isCompleted) return false;
    
    return DateTime.now().isAfter(targetDate!);
  }

  /// 목표 카테고리에 따른 표시 기간 계산
  DateTime get categoryTargetDate {
    switch (category) {
      case GoalCategory.daily:
        return DateTime(
          createdAt.year,
          createdAt.month,
          createdAt.day + 1,
        );
      case GoalCategory.yearly:
        return DateTime(
          createdAt.year + 1,
          createdAt.month,
          createdAt.day,
        );
      case GoalCategory.fiveYear:
        return DateTime(
          createdAt.year + 5,
          createdAt.month,
          createdAt.day,
        );
      case GoalCategory.tenYear:
        return DateTime(
          createdAt.year + 10,
          createdAt.month,
          createdAt.day,
        );
      case GoalCategory.custom:
        return DateTime(
          createdAt.year + customYears,
          createdAt.month,
          createdAt.day,
        );
      case GoalCategory.lifetime:
        return DateTime(
          createdAt.year + 50, // 50년 후로 설정
          createdAt.month,
          createdAt.day,
        );
    }
  }
}


