import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../providers/goal_provider.dart';
import '../providers/user_provider.dart';
import '../models/chat_message.dart';
import '../widgets/chat_message_widget.dart';

/// AI 챗봇 화면
/// 브라이언 트레이시 스타일의 성공 조언을 제공하는 AI 챗봇 화면
class AiChatScreen extends StatefulWidget {
  const AiChatScreen({super.key});

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _addWelcomeMessage();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  /// 환영 메시지 추가
  void _addWelcomeMessage() {
    final welcomeMessage = ChatMessage(
      id: 'welcome',
      content: '''안녕하세요! 저는 당신의 성공을 도와줄 AI 코치입니다. 🌟

브라이언 트레이시의 성공 철학을 바탕으로 목표 달성을 위한 실질적인 조언을 드리겠습니다.

**저에게 이런 것들을 물어보세요:**
• 목표 설정 방법
• 시간 관리 기술
• 동기 부여 방법
• 목표 달성 전략
• 성공 습관 만들기

무엇을 도와드릴까요?''',
      isUser: false,
      timestamp: DateTime.now(),
    );
    
    setState(() {
      _messages.add(welcomeMessage);
    });
  }

  /// 메시지 전송
  Future<void> _sendMessage() async {
    final messageText = _messageController.text.trim();
    if (messageText.isEmpty || _isLoading) return;

    // 사용자 메시지 추가
    final userMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: messageText,
      isUser: true,
      timestamp: DateTime.now(),
    );

    setState(() {
      _messages.add(userMessage);
      _isLoading = true;
    });

    _messageController.clear();
    _scrollToBottom();

    // AI 응답 생성
    await _generateAiResponse(messageText);
  }

  /// AI 응답 생성
  Future<void> _generateAiResponse(String userMessage) async {
    try {
      // 사용자의 목표 정보 수집
      final goalProvider = Provider.of<GoalProvider>(context, listen: false);
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      
      final goals = goalProvider.goals;
      final userStats = userProvider.userModel;
      
      // 브라이언 트레이시 스타일의 AI 응답 생성
      final aiResponse = await _getBrianTracyResponse(
        userMessage,
        goals.map((g) => g.title).toList(),
        userStats?.completionPercentage ?? 0,
      );

      final aiMessage = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        content: aiResponse,
        isUser: false,
        timestamp: DateTime.now(),
      );

      setState(() {
        _messages.add(aiMessage);
      });

      _scrollToBottom();
    } catch (e) {
      debugPrint('AI 응답 생성 오류: $e');
      
      final errorMessage = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        content: '죄송합니다. 현재 AI 서비스에 일시적인 문제가 있습니다. 잠시 후 다시 시도해주세요.',
        isUser: false,
        timestamp: DateTime.now(),
      );

      setState(() {
        _messages.add(errorMessage);
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// 브라이언 트레이시 스타일 응답 생성
  Future<String> _getBrianTracyResponse(
    String userMessage,
    List<String> userGoals,
    int completionRate,
  ) async {
    // 실제 AI API 호출 대신 브라이언 트레이시 스타일의 템플릿 응답 제공
    // TODO: 실제 GPT API 등을 연동하여 개선할 수 있음
    
    final responses = _getBrianTracyTemplateResponses(
      userMessage.toLowerCase(),
      userGoals,
      completionRate,
    );
    
    // 시뮬레이션을 위한 지연
    await Future.delayed(const Duration(seconds: 2));
    
    return responses.isNotEmpty 
        ? responses[DateTime.now().millisecond % responses.length]
        : _getGenericBrianTracyResponse();
  }

  /// 브라이언 트레이시 스타일 템플릿 응답
  List<String> _getBrianTracyTemplateResponses(
    String userMessage,
    List<String> userGoals,
    int completionRate,
  ) {
    final responses = <String>[];

    // 목표 설정 관련
    if (userMessage.contains('목표') || userMessage.contains('설정')) {
      responses.addAll([
        '''🎯 **목표 설정의 황금 법칙**

"명확성이 힘입니다." 목표가 명확할수록 달성 가능성이 높아집니다.

**SMART 목표 설정법:**
• **구체적(Specific)**: 정확히 무엇을 원하는가?
• **측정가능(Measurable)**: 어떻게 측정할 것인가?
• **달성가능(Achievable)**: 현실적으로 가능한가?
• **관련성(Relevant)**: 당신에게 중요한가?
• **시한(Time-bound)**: 언제까지 달성할 것인가?

목표를 종이에 적어보세요. 적힌 목표는 달성될 확률이 10배 높아집니다!''',
        '''🌟 **목표 달성의 비밀**

"성공은 목표가 아니라 방향입니다." 

현재 당신의 목표 달성률이 ${completionRate}%네요. 훌륭합니다!

**목표를 현실로 만드는 3단계:**
1. **명확한 비전**: 달성한 모습을 생생하게 그려보세요
2. **세부 계획**: 큰 목표를 작은 단계로 나누세요  
3. **일일 행동**: 매일 한 걸음씩 나아가세요

"성공은 하루아침에 오지 않지만, 매일의 작은 진전이 모여 기적을 만듭니다."'''
      ]);
    }

    // 시간 관리 관련
    if (userMessage.contains('시간') || userMessage.contains('관리')) {
      responses.addAll([
        '''⏰ **시간 관리의 핵심 원칙**

"시간은 인생 그 자체입니다."

**80/20 법칙을 활용하세요:**
• 20%의 활동이 80%의 결과를 만듭니다
• 가장 중요한 일을 먼저 하세요
• "개구리를 먼저 먹어라" - 어려운 일부터 처리하세요

**시간 관리 실천법:**
1. 전날 밤 다음날 계획 세우기
2. 우선순위별로 할 일 정리하기
3. 집중 시간 블록 만들기
4. 방해요소 제거하기''',
        '''🚀 **생산성 극대화 비법**

"성공하는 사람들은 시간을 소유하지 않고, 시간을 관리합니다."

**효과적인 시간 활용법:**
• **ABCDE 방법**: 일의 중요도별 분류
• **시간 블록킹**: 특정 시간을 특정 활동에 배정
• **포모도로 기법**: 25분 집중 + 5분 휴식
• **배치 처리**: 비슷한 일들을 한 번에 처리

기억하세요: "시간을 통제하는 자가 인생을 통제합니다."'''
      ]);
    }

    // 동기부여 관련
    if (userMessage.contains('동기') || userMessage.contains('의욕') || userMessage.contains('포기')) {
      responses.addAll([
        '''💪 **동기부여의 과학**

"동기부여는 하루의 시작이고, 습관은 평생의 연료입니다."

**내재적 동기 강화법:**
1. **목적 의식**: 왜 이 목표가 중요한가?
2. **진전 확인**: 작은 성취도 축하하세요
3. **긍정적 환경**: 성공을 지지하는 사람들과 함께하세요
4. **자기 대화**: 격려하는 말을 스스로에게 하세요

"실패는 성공의 반대가 아니라, 성공의 일부입니다."
포기하지 마세요. 당신은 이미 많은 것을 성취했습니다!''',
        '''🔥 **열정을 유지하는 방법**

"열정 없이는 위대한 것을 성취할 수 없습니다."

**지속가능한 동기부여:**
• **비전 보드**: 목표 달성 후 모습을 시각화
• **성취 일지**: 매일의 작은 승리 기록
• **롤모델**: 존경하는 인물의 이야기 읽기
• **자기 보상**: 중간 목표 달성 시 스스로 보상

현재 ${userGoals.length}개의 목표를 가지고 계시는군요. 
각각이 당신의 미래를 만들어가는 중요한 씨앗입니다! 🌱'''
      ]);
    }

    // 성공 습관 관련
    if (userMessage.contains('습관') || userMessage.contains('루틴')) {
      responses.addAll([
        '''🏆 **성공 습관의 힘**

"우리는 우리가 반복적으로 하는 것입니다. 따라서 탁월함은 행동이 아니라 습관입니다." - 아리스토텔레스

**성공하는 사람들의 7가지 습관:**
1. **이른 기상**: 하루를 일찍 시작하기
2. **목표 검토**: 매일 목표를 확인하기
3. **독서**: 지속적인 학습과 성장
4. **운동**: 신체와 정신 건강 관리
5. **감사**: 긍정적 마인드셋 유지
6. **계획**: 체계적인 일정 관리
7. **반성**: 하루를 돌아보고 개선점 찾기''',
        '''⚡ **습관 형성의 비밀**

"좋은 습관은 복리처럼 작동합니다. 시간이 지날수록 그 효과가 기하급수적으로 증가합니다."

**21-90 법칙:**
• 21일: 습관이 형성되기 시작
• 90일: 습관이 생활방식이 됨

**습관 만들기 4단계:**
1. **신호**: 습관을 시작하게 하는 트리거
2. **루틴**: 실제 행동
3. **보상**: 긍정적 결과
4. **추적**: 진행상황 모니터링

작은 변화가 큰 결과를 만듭니다. 오늘부터 시작하세요!'''
      ]);
    }

    return responses;
  }

  /// 일반적인 브라이언 트레이시 스타일 응답
  String _getGenericBrianTracyResponse() {
    final responses = [
      '''🌟 **성공의 원칙**

"성공은 우연이 아닙니다. 성공은 당신이 매일 내리는 선택들의 결과입니다."

**기억하세요:**
• 명확한 목표가 성공의 시작입니다
• 계획 없는 목표는 단순한 소망일 뿐입니다
• 매일의 작은 행동이 큰 변화를 만듭니다
• 지속적인 학습이 성공의 열쇠입니다

더 구체적인 질문이 있으시면 언제든 말씀해주세요!''',
      '''💡 **성장 마인드셋**

"당신의 가장 큰 자산은 당신의 마음입니다."

성공하는 사람들의 특징:
• 도전을 기회로 봅니다
• 실패에서 배움을 찾습니다  
• 지속적으로 자신을 개발합니다
• 긍정적인 관점을 유지합니다

어떤 분야에서 더 자세한 조언을 원하시나요?'''
    ];
    
    return responses[DateTime.now().millisecond % responses.length];
  }

  /// 화면 하단으로 스크롤
  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI 성공 코치'),
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () => _showInfoDialog(),
            icon: const Icon(Icons.info_outline),
            tooltip: '정보',
          ),
        ],
      ),
      
      body: Column(
        children: [
          // 메시지 리스트
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length + (_isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (index < _messages.length) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: ChatMessageWidget(message: _messages[index]),
                  );
                } else {
                  // 로딩 인디케이터
                  return const Padding(
                    padding: EdgeInsets.only(bottom: 16),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: Colors.blue,
                          child: Icon(Icons.psychology, color: Colors.white),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Card(
                            child: Padding(
                              padding: EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  ),
                                  SizedBox(width: 12),
                                  Text('조언을 생각하고 있습니다...'),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }
              },
            ),
          ),
          
          // 메시지 입력 영역
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: '성공에 대해 궁금한 것을 물어보세요...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    maxLines: null,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                FloatingActionButton(
                  onPressed: _isLoading ? null : _sendMessage,
                  mini: true,
                  child: Icon(_isLoading ? Icons.hourglass_empty : Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 정보 다이얼로그 표시
  void _showInfoDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('AI 성공 코치'),
        content: const Text(
          '브라이언 트레이시의 성공 철학을 바탕으로 한 AI 코치입니다.\n\n'
          '목표 설정, 시간 관리, 동기 부여, 성공 습관 등에 대한 실질적인 조언을 제공합니다.\n\n'
          '구체적인 질문을 할수록 더 정확한 답변을 받을 수 있습니다.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('확인'),
          ),
        ],
      ),
    );
  }
}


