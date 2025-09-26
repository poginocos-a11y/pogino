// 습관(Habit)의 구조를 정의하는 파일입니다
// HTML의 JavaScript에서 habit 객체와 같은 역할을 합니다

class Habit {
  // 습관의 기본 정보들
  final String id;              // 습관의 고유 번호
  final String name;            // 습관 이름 (예: "매일 아침 운동")
  final String description;     // 습관 설명
  final DateTime startDate;     // 습관 시작 날짜
  final String time;            // 알림 시간 (예: "07:00")
  final String frequency;       // 빈도 (예: "매일", "주말만", "평일만")
  final DateTime createdAt;     // 습관을 만든 날짜
  
  // 습관 진행 상황
  int streak;                   // 연속 달성 일수 (몇 일 연속으로 했는지)
  bool isCompletedToday;        // 오늘 완료했는지 여부
  List<DateTime> completedDates; // 완료한 날짜들의 목록
  
  // 미디어 관련 정보들
  final String? imageUrl;       // 습관 관련 사진 주소
  final String? imageName;      // 사진 파일 이름
  final String? audioUrl;       // 습관 관련 음성 주소
  final int? audioDuration;     // 음성 길이 (초)
  
  // 생성자: 새로운 습관을 만들 때 필요한 정보들을 받습니다
  Habit({
    required this.id,
    required this.name,
    required this.description,
    required this.startDate,
    required this.time,
    required this.frequency,
    required this.createdAt,
    this.streak = 0,              // 기본값: 0일 연속
    this.isCompletedToday = false, // 기본값: 오늘 미완료
    this.completedDates = const [], // 기본값: 빈 목록
    this.imageUrl,
    this.imageName,
    this.audioUrl,
    this.audioDuration,
  });
  
  // Firebase에 저장하기 위해 Map 형태로 변환하는 함수
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'startDate': startDate.millisecondsSinceEpoch,    // 날짜를 숫자로 변환
      'time': time,
      'frequency': frequency,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'streak': streak,
      'isCompletedToday': isCompletedToday,
      'completedDates': completedDates.map((date) => date.millisecondsSinceEpoch).toList(),
      'imageUrl': imageUrl,
      'imageName': imageName,
      'audioUrl': audioUrl,
      'audioDuration': audioDuration,
    };
  }
  
  // Firebase에서 가져온 데이터를 Habit 객체로 변환하는 함수
  factory Habit.fromMap(Map<String, dynamic> map) {
    return Habit(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      startDate: map['startDate'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['startDate'])
          : DateTime.now(),
      time: map['time'] ?? '09:00',             // 기본값: 오전 9시
      frequency: map['frequency'] ?? '매일',    // 기본값: 매일
      createdAt: map['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['createdAt'])
          : DateTime.now(),
      streak: map['streak'] ?? 0,
      isCompletedToday: map['isCompletedToday'] ?? false,
      completedDates: map['completedDates'] != null
          ? (map['completedDates'] as List)
              .map((timestamp) => DateTime.fromMillisecondsSinceEpoch(timestamp))
              .toList()
          : [],
      imageUrl: map['imageUrl'],
      imageName: map['imageName'],
      audioUrl: map['audioUrl'],
      audioDuration: map['audioDuration'],
    );
  }
  
  // 습관 정보를 복사해서 일부만 수정하는 함수
  Habit copyWith({
    String? id,
    String? name,
    String? description,
    DateTime? startDate,
    String? time,
    String? frequency,
    DateTime? createdAt,
    int? streak,
    bool? isCompletedToday,
    List<DateTime>? completedDates,
    String? imageUrl,
    String? imageName,
    String? audioUrl,
    int? audioDuration,
  }) {
    return Habit(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      startDate: startDate ?? this.startDate,
      time: time ?? this.time,
      frequency: frequency ?? this.frequency,
      createdAt: createdAt ?? this.createdAt,
      streak: streak ?? this.streak,
      isCompletedToday: isCompletedToday ?? this.isCompletedToday,
      completedDates: completedDates ?? this.completedDates,
      imageUrl: imageUrl ?? this.imageUrl,
      imageName: imageName ?? this.imageName,
      audioUrl: audioUrl ?? this.audioUrl,
      audioDuration: audioDuration ?? this.audioDuration,
    );
  }
  
  // 오늘이 이 습관을 해야 하는 날인지 확인하는 함수
  bool shouldDoToday() {
    final today = DateTime.now();
    final weekday = today.weekday; // 1=월요일, 7=일요일
    
    switch (frequency) {
      case '매일':
        return true;                    // 매일 해야 함
      case '평일':
        return weekday <= 5;            // 월~금 (1~5)
      case '주말':
        return weekday > 5;             // 토~일 (6~7)
      case '주간':
        return true;                    // 일주일에 한 번 (매일 체크 가능)
      default:
        return true;
    }
  }
  
  // 습관을 완료 처리하는 함수
  void markAsCompleted() {
    final today = DateTime.now();
    final todayStart = DateTime(today.year, today.month, today.day);
    
    // 오늘 이미 완료했다면 중복 처리하지 않음
    if (!completedDates.any((date) => 
        date.year == today.year && 
        date.month == today.month && 
        date.day == today.day)) {
      
      completedDates.add(todayStart);   // 완료 날짜에 오늘 추가
      isCompletedToday = true;          // 오늘 완료 표시
      
      // 연속 달성 일수 계산
      _calculateStreak();
    }
  }
  
  // 연속 달성 일수를 계산하는 private 함수 (내부에서만 사용)
  void _calculateStreak() {
    if (completedDates.isEmpty) {
      streak = 0;
      return;
    }
    
    // 날짜순으로 정렬
    completedDates.sort();
    
    int currentStreak = 1;    // 최소 1일 (마지막 완료일)
    
    // 뒤에서부터 연속된 날짜 확인
    for (int i = completedDates.length - 2; i >= 0; i--) {
      final current = completedDates[i + 1];
      final previous = completedDates[i];
      
      // 하루 차이인지 확인
      final difference = current.difference(previous).inDays;
      
      if (difference == 1) {
        currentStreak++;          // 연속이면 카운트 증가
      } else {
        break;                    // 연속이 끊어지면 중단
      }
    }
    
    streak = currentStreak;
  }
  
  // 습관 정보를 문자열로 표시하는 함수 (디버깅용)
  @override
  String toString() {
    return 'Habit(id: $id, name: $name, streak: $streak, completed: $isCompletedToday)';
  }
}

