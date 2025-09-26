// AI 코치 서비스입니다
// HTML의 성공학 지식 베이스와 generateAIResponse 함수를 Flutter로 만든 것입니다

class AiCoachService {
  // 성공학 지식 베이스 (HTML의 successKnowledgeBase와 같음)
  // 여러 성공학 책에서 가져온 조언들을 저장합니다
  final Map<String, Map<String, String>> _knowledgeBase = {
    
    // 브라이언 트레이시 - "Goals!" (목표 설정)
    'goals': {
      'author': '브라이언 트레이시',
      'book': 'Goals!',
      'mainAdvice': '''목표는 명확하고 구체적이어야 합니다.

🎯 SMART 목표 설정법:
• Specific (구체적): "살을 빼겠다" → "5kg 감량하겠다"
• Measurable (측정 가능): 숫자로 표현 가능해야 함
• Achievable (달성 가능): 현실적이고 도전적인 수준
• Relevant (관련성): 내 인생에 의미 있는 목표
• Time-bound (시간 제한): 명확한 마감일 설정

💡 성공 공식:
1. 목표를 종이에 적어라
2. 매일 읽어라  
3. 행동 계획을 세워라
4. 꾸준히 실행하라''',
    },
    
    // 스티븐 코비 - "7 Habits" (시간 관리)
    'time': {
      'author': '스티븐 코비',
      'book': '성공하는 사람들의 7가지 습관',
      'mainAdvice': '''소중한 것을 먼저 하라.

⏰ 시간 관리 매트릭스:
• 1사분면: 긴급하고 중요 (위기 상황)
• 2사분면: 중요하지만 급하지 않음 ← 여기에 집중!
• 3사분면: 급하지만 중요하지 않음 (위임하라)
• 4사분면: 급하지도 중요하지도 않음 (제거하라)

🎯 2사분면 활동 예시:
• 운동과 건강 관리
• 인간관계 구축
• 학습과 성장
• 계획과 준비''',
    },
    
    // 나폴레온 힐 - "Think and Grow Rich" (동기부여)
    'motivation': {
      'author': '나폴레온 힐',
      'book': 'Think and Grow Rich',
      'mainAdvice': '''불타는 열망이 성공의 출발점입니다.

🔥 성공 마인드셋:
• 간절한 목표 의식을 가져라
• 확신을 가지고 행동하라
• 자기암시로 잠재의식을 프로그래밍하라
• 포기는 실패의 유일한 원인이다

💪 동기부여 방법:
1. 목표를 달성한 모습을 매일 상상하라
2. 성공한 사람들과 교류하라
3. 실패를 학습의 기회로 여겨라
4. 작은 성취도 축하하라''',
    },
    
    // 제임스 클리어 - "Atomic Habits" (습관)
    'habits': {
      'author': '제임스 클리어',
      'book': 'Atomic Habits',
      'mainAdvice': '''1%의 개선이 복리로 쌓이면 놀라운 결과를 만듭니다.

◎ 습관 형성 4단계:
1. 신호 (Cue): 습관을 시작하게 하는 자극
2. 갈망 (Craving): 변화에 대한 동기
3. 반응 (Response): 실제 행동
4. 보상 (Reward): 만족감과 학습

🚀 좋은 습관 만들기:
• 명확하게 만들어라 (신호 설계)
• 매력적으로 만들어라 (갈망 증대)
• 쉽게 만들어라 (마찰 줄이기)
• 만족스럽게 만들어라 (즉시 보상)''',
    },
    
    // 앤젤라 더크워스 - "Grit" (끈기)
    'persistence': {
      'author': '앤젤라 더크워스',
      'book': 'Grit',
      'mainAdvice': '''재능보다 중요한 것은 끈기입니다.

🎯 그릿(GRIT)의 정의:
• 장기적 목표에 대한 열정(Passion)
• 꾸준한 인내(Perseverance)
• 어려움에 굴복하지 않는 정신력
• 실패해도 다시 일어서는 회복력

💎 끈기 기르는 방법:
1. 목적의식을 가져라 (Why 찾기)
2. 의도적 연습을 하라
3. 희망을 품어라 (성장 마인드셋)
4. 좋은 환경에 속하라''',
    },
  };
  
  // 사용자 메시지를 분석해서 적절한 답변을 생성하는 함수
  // HTML의 generateAIResponse 함수와 같은 역할
  String generateResponse(String userMessage) {
    // 메시지를 소문자로 변환해서 키워드 분석하기 쉽게 만듭니다
    final message = userMessage.toLowerCase();
    
    // 🎯 목표 설정 관련 질문인지 확인
    if (_containsKeywords(message, ['목표', '설정', '계획', '꿈', '비전', '성취'])) {
      return _generateGoalAdvice();
    }
    
    // ⏰ 시간 관리 관련 질문인지 확인
    else if (_containsKeywords(message, ['시간', '관리', '효율', '생산성', '우선순위', '스케줄'])) {
      return _generateTimeAdvice();
    }
    
    // 💪 동기부여 관련 질문인지 확인
    else if (_containsKeywords(message, ['동기', '의욕', '포기', '힘들', '그만두', '지칠', '번아웃'])) {
      return _generateMotivationAdvice();
    }
    
    // ◎ 습관 관련 질문인지 확인
    else if (_containsKeywords(message, ['습관', '반복', '꾸준히', '매일', '루틴', '지속'])) {
      return _generateHabitAdvice();
    }
    
    // 🎯 끈기/인내 관련 질문인지 확인
    else if (_containsKeywords(message, ['끈기', '인내', '집중', '노력', '어려움', '힘들어'])) {
      return _generatePersistenceAdvice();
    }
    
    // 📊 계획/전략 관련 질문인지 확인
    else if (_containsKeywords(message, ['계획', '전략', '방법', '어떻게', '단계', '과정'])) {
      return _generatePlanningAdvice();
    }
    
    // 특정 키워드가 없으면 일반적인 조언 제공
    else {
      return _generateGeneralAdvice();
    }
  }
  
  // 키워드가 메시지에 포함되어 있는지 확인하는 함수
  bool _containsKeywords(String message, List<String> keywords) {
    for (String keyword in keywords) {
      if (message.contains(keyword)) {
        return true;  // 하나라도 포함되어 있으면 true
      }
    }
    return false;  // 아무것도 포함되어 있지 않으면 false
  }
  
  // 목표 설정 조언을 생성하는 함수
  String _generateGoalAdvice() {
    final advice = _knowledgeBase['goals']!;
    return '''🎯 **${advice['author']}의 "${advice['book']}" 목표 설정 원리**

${advice['mainAdvice']}

**오늘 실행할 수 있는 한 가지:**
가장 중요한 목표 하나를 구체적으로 적어보세요! ✍️''';
  }
  
  // 시간 관리 조언을 생성하는 함수
  String _generateTimeAdvice() {
    final advice = _knowledgeBase['time']!;
    return '''⏰ **${advice['author']}의 "${advice['book']}" 시간 관리 철학**

${advice['mainAdvice']}

**오늘부터 시작하기:**
내일 할 일을 중요도와 긴급도로 분류해보세요! 📝''';
  }
  
  // 동기부여 조언을 생성하는 함수
  String _generateMotivationAdvice() {
    final advice = _knowledgeBase['motivation']!;
    return '''💪 **${advice['author']}의 "${advice['book']}" 동기부여 원리**

${advice['mainAdvice']}

**포기하고 싶을 때 기억하세요:**
"모든 성공한 사람들의 출발점은 '간절한 목표 의식'이었습니다!" 🔥

**지금 당장 할 수 있는 것:**
목표를 달성한 모습을 5분간 생생하게 상상해보세요! 💭''';
  }
  
  // 습관 조언을 생성하는 함수
  String _generateHabitAdvice() {
    final advice = _knowledgeBase['habits']!;
    return '''◎ **${advice['author']}의 "${advice['book']}" 습관 형성 비법**

${advice['mainAdvice']}

**습관 만들기 실전 팁:**
• 아주 작게 시작하세요 (2분 규칙)
• 기존 습관에 연결하세요 (습관 스택킹)
• 환경을 설계하세요 (마찰 줄이기)

**오늘의 미션:**
내일 하고 싶은 습관을 2분 버전으로 설계해보세요! ⏱️''';
  }
  
  // 끈기 조언을 생성하는 함수
  String _generatePersistenceAdvice() {
    final advice = _knowledgeBase['persistence']!;
    return '''🎯 **${advice['author']}의 "${advice['book']}" - 끈기의 힘**

${advice['mainAdvice']}

**끈기를 기르는 실천법:**
1. 매일 조금씩이라도 전진하세요
2. 실패를 학습의 기회로 재해석하세요  
3. 장기적 관점을 유지하세요
4. 같은 꿈을 가진 사람들과 함께하세요

**힘들 때 되뇌는 말:**
"다이아몬드는 극한의 압력 속에서 만들어진다" 💎''';
  }
  
  // 계획/전략 조언을 생성하는 함수
  String _generatePlanningAdvice() {
    return '''📊 **체계적인 성공 전략**

**성공하는 사람들의 계획 수립법:**

🗓️ **단계별 계획 세우기:**
1. 최종 목표 설정 (1년 후)
2. 중간 목표 나누기 (분기별, 월별)
3. 주간 목표 구체화
4. 일일 행동 계획

📈 **실행력 높이는 팁:**
• 20% 계획, 80% 실행
• 완벽보다는 꾸준함
• 매주 검토하고 조정
• 작은 성과도 축하하기

**오늘의 액션:**
이번 주 가장 중요한 3가지 일을 정해보세요! ✅''';
  }
  
  // 일반적인 조언을 생성하는 함수
  String _generateGeneralAdvice() {
    return '''🌟 **AI 성공 코치의 종합 조언**

성공은 하루아침에 이루어지지 않습니다. 하지만 매일의 작은 노력이 모여 놀라운 변화를 만들어냅니다!

**💬 이런 주제로 상담해드립니다:**
🎯 **목표 설정** - 명확하고 달성 가능한 목표 수립
⏰ **시간 관리** - 효율적인 시간 활용법
💪 **동기부여** - 포기하지 않는 마음가짐
◎ **습관 만들기** - 성공으로 이끄는 습관 형성
📊 **성공 전략** - 체계적인 실행 계획

**지금 이 순간이 변화의 시작입니다!**
구체적인 주제로 다시 질문해주시면 더 자세한 조언을 드릴게요! 😊

어떤 분야의 도움이 필요하신가요?''';
  }
}

// 빠른 질문 주제별 상세 조언을 제공하는 확장 함수들
extension AiCoachQuickResponses on AiCoachService {
  
  // 빠른 질문: 목표 설정
  String getGoalSettingAdvice() {
    return generateResponse('목표 설정에 대해 조언해주세요');
  }
  
  // 빠른 질문: 시간 관리
  String getTimeManagementAdvice() {
    return generateResponse('시간 관리에 대해 조언해주세요');
  }
  
  // 빠른 질문: 동기부여
  String getMotivationAdvice() {
    return generateResponse('동기부여에 대해 조언해주세요');
  }
  
  // 빠른 질문: 습관 만들기
  String getHabitBuildingAdvice() {
    return generateResponse('습관 만들기에 대해 조언해주세요');
  }
  
  // 빠른 질문: 계획 전략
  String getPlanningAdvice() {
    return generateResponse('계획 전략에 대해 조언해주세요');
  }
}

