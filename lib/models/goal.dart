// 목표(Goal)의 구조를 정의하는 파일입니다
// HTML의 JavaScript에서 goal 객체와 같은 역할을 합니다

class Goal {
  // 목표의 기본 정보들
  final String id;              // 목표의 고유 번호 (중복되지 않는 ID)
  final String title;           // 목표 제목 (예: "6개월 다이어트")
  final String description;     // 목표 설명 (자세한 내용)
  final String category;        // 목표 분류 (예: "6개월 목표", "1년 목표")
  final DateTime? targetDate;   // 목표 완성 예정일
  final DateTime createdAt;     // 목표를 만든 날짜
  bool isCompleted;             // 목표 완성 여부 (true: 완성, false: 진행중)
  
  // 미디어 관련 정보들 (HTML에서 localStorage에 저장하던 것들)
  final String? imageUrl;       // 목표 관련 사진 주소
  final String? imageName;      // 사진 파일 이름
  final String? audioUrl;       // 목표 관련 음성 주소
  final int? audioDuration;     // 음성 길이 (초)
  
  // 생성자: 새로운 목표를 만들 때 필요한 정보들을 받습니다
  Goal({
    required this.id,           // 필수: ID
    required this.title,        // 필수: 제목
    required this.description,  // 필수: 설명
    required this.category,     // 필수: 분류
    this.targetDate,           // 선택: 완성 예정일
    required this.createdAt,    // 필수: 생성일
    this.isCompleted = false,   // 기본값: 미완성
    this.imageUrl,             // 선택: 사진
    this.imageName,            // 선택: 사진 이름
    this.audioUrl,             // 선택: 음성
    this.audioDuration,        // 선택: 음성 길이
  });
  
  // Firebase에 저장하기 위해 Map(사전) 형태로 변환하는 함수
  // HTML의 JSON.stringify()와 비슷한 역할
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'targetDate': targetDate?.millisecondsSinceEpoch,  // 날짜를 숫자로 변환
      'createdAt': createdAt.millisecondsSinceEpoch,
      'isCompleted': isCompleted,
      'imageUrl': imageUrl,
      'imageName': imageName,
      'audioUrl': audioUrl,
      'audioDuration': audioDuration,
    };
  }
  
  // Firebase에서 가져온 데이터를 Goal 객체로 변환하는 함수
  // HTML의 JSON.parse()와 비슷한 역할
  factory Goal.fromMap(Map<String, dynamic> map) {
    return Goal(
      id: map['id'] ?? '',                    // 값이 없으면 빈 문자열
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      category: map['category'] ?? '',
      targetDate: map['targetDate'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['targetDate'])
          : null,
      createdAt: map['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['createdAt'])
          : DateTime.now(),                   // 값이 없으면 현재 시간
      isCompleted: map['isCompleted'] ?? false,
      imageUrl: map['imageUrl'],
      imageName: map['imageName'],
      audioUrl: map['audioUrl'],
      audioDuration: map['audioDuration'],
    );
  }
  
  // 목표 정보를 복사해서 일부만 수정하는 함수
  // 예: 제목만 바꾸거나, 완성 상태만 바꿀 때 사용
  Goal copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    DateTime? targetDate,
    DateTime? createdAt,
    bool? isCompleted,
    String? imageUrl,
    String? imageName,
    String? audioUrl,
    int? audioDuration,
  }) {
    return Goal(
      id: id ?? this.id,                             // 새 값이 있으면 사용, 없으면 기존 값
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      targetDate: targetDate ?? this.targetDate,
      createdAt: createdAt ?? this.createdAt,
      isCompleted: isCompleted ?? this.isCompleted,
      imageUrl: imageUrl ?? this.imageUrl,
      imageName: imageName ?? this.imageName,
      audioUrl: audioUrl ?? this.audioUrl,
      audioDuration: audioDuration ?? this.audioDuration,
    );
  }
  
  // 목표 정보를 문자열로 표시하는 함수 (디버깅용)
  @override
  String toString() {
    return 'Goal(id: $id, title: $title, category: $category, completed: $isCompleted)';
  }
}

