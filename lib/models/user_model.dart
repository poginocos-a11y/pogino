import 'package:cloud_firestore/cloud_firestore.dart';

/// 사용자 모델 클래스
/// Firebase에서 관리되는 사용자 정보를 담는 데이터 모델
class UserModel {
  final String id; // 사용자 고유 ID
  final String email; // 이메일 주소
  final String displayName; // 표시 이름
  final String photoUrl; // 프로필 사진 URL
  final DateTime createdAt; // 계정 생성 일시
  final DateTime lastLoginAt; // 마지막 로그인 일시
  final int totalGoals; // 총 목표 개수
  final int completedGoals; // 완료된 목표 개수
  final int currentStreak; // 현재 연속 달성 일수
  final int longestStreak; // 최대 연속 달성 일수

  UserModel({
    required this.id,
    required this.email,
    required this.displayName,
    required this.photoUrl,
    required this.createdAt,
    required this.lastLoginAt,
    required this.totalGoals,
    required this.completedGoals,
    required this.currentStreak,
    required this.longestStreak,
  });

  /// Firestore 문서에서 UserModel 객체 생성
  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    return UserModel(
      id: doc.id,
      email: data['email'] ?? '',
      displayName: data['displayName'] ?? '사용자',
      photoUrl: data['photoUrl'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      lastLoginAt: (data['lastLoginAt'] as Timestamp).toDate(),
      totalGoals: data['totalGoals'] ?? 0,
      completedGoals: data['completedGoals'] ?? 0,
      currentStreak: data['currentStreak'] ?? 0,
      longestStreak: data['longestStreak'] ?? 0,
    );
  }

  /// UserModel 객체를 Firestore 문서로 변환
  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastLoginAt': Timestamp.fromDate(lastLoginAt),
      'totalGoals': totalGoals,
      'completedGoals': completedGoals,
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
    };
  }

  /// UserModel 객체 복사 (일부 필드 수정)
  UserModel copyWith({
    String? id,
    String? email,
    String? displayName,
    String? photoUrl,
    DateTime? createdAt,
    DateTime? lastLoginAt,
    int? totalGoals,
    int? completedGoals,
    int? currentStreak,
    int? longestStreak,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      totalGoals: totalGoals ?? this.totalGoals,
      completedGoals: completedGoals ?? this.completedGoals,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
    );
  }

  /// 목표 달성률 계산 (0.0 ~ 1.0)
  double get completionRate {
    if (totalGoals == 0) return 0.0;
    return completedGoals / totalGoals;
  }

  /// 목표 달성률을 퍼센트로 반환 (0 ~ 100)
  int get completionPercentage {
    return (completionRate * 100).round();
  }

  /// 사용자 레벨 계산 (완료된 목표 수 기반)
  int get userLevel {
    // 목표 10개마다 레벨 1 증가
    return (completedGoals ~/ 10) + 1;
  }

  /// 다음 레벨까지 필요한 목표 수
  int get goalsToNextLevel {
    final currentLevelGoals = (userLevel - 1) * 10;
    final nextLevelGoals = userLevel * 10;
    return nextLevelGoals - completedGoals;
  }

  /// 계정 생성 후 경과 일수
  int get daysSinceCreated {
    final now = DateTime.now();
    return now.difference(createdAt).inDays;
  }

  /// 마지막 로그인 후 경과 일수
  int get daysSinceLastLogin {
    final now = DateTime.now();
    return now.difference(lastLoginAt).inDays;
  }

  /// 활성 사용자 여부 (지난 7일 내 로그인)
  bool get isActiveUser {
    return daysSinceLastLogin <= 7;
  }
}


