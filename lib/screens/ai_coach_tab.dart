// AI 코치 탭 화면입니다
// HTML의 AI 코치 페이지를 Flutter로 변환한 것입니다

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';
import '../services/ai_coach_service.dart';

class AiCoachTab extends StatefulWidget {
  @override
  _AiCoachTabState createState() => _AiCoachTabState();
}

class _AiCoachTabState extends State<AiCoachTab> {
  // 채팅 관련 변수들
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];  // 채팅 메시지들을 저장하는 리스트
  final AiCoachService _aiService = AiCoachService();  // AI 서비스
  
  // 현재 AI가 답변을 생성 중인지 확인하는 변수
  bool _isAiTyping = false;
  
  @override
  void initState() {
    super.initState();
    // 앱이 시작되면 환영 메시지를 보여줍니다
    _addWelcomeMessage();
  }
  
  @override
  void dispose() {
    // 메모리 누수 방지
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    
    return Column(
      children: [
        
        // === 상단 헤더 ===
        _buildHeader(themeProvider),
        
        // === 빠른 질문 버튼들 ===
        _buildQuickQuestions(themeProvider),
        
        // === 채팅 메시지 영역 ===
        Expanded(
          child: _buildChatArea(themeProvider),
        ),
        
        // === 메시지 입력 영역 ===
        _buildMessageInput(themeProvider),
      ],
    );
  }
  
  // 상단 헤더를 만드는 함수
  Widget _buildHeader(ThemeProvider themeProvider) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      margin: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: themeProvider.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          // 제목과 아이콘
          Row(
            children: [
              Text(
                '◆',  // AI 코치 아이콘 (HTML과 같음)
                style: TextStyle(
                  fontSize: 32,
                  color: themeProvider.primaryColor,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AI 성공 코치',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: themeProvider.textColor,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '목표 달성을 위한 맞춤형 조언과\n실질적인 가이드를 제공합니다.',
                      style: TextStyle(
                        fontSize: 14,
                        color: themeProvider.secondaryTextColor,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              // AI 상태 표시 (활성/비활성)
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: themeProvider.successColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: themeProvider.successColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    SizedBox(width: 6),
                    Text(
                      '온라인',
                      style: TextStyle(
                        fontSize: 12,
                        color: themeProvider.successColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  // 빠른 질문 버튼들을 만드는 함수 (HTML의 quick question buttons와 같음)
  Widget _buildQuickQuestions(ThemeProvider themeProvider) {
    final quickQuestions = [
      {'title': '목표 설정', 'icon': '🎯'},
      {'title': '시간 관리', 'icon': '⏰'},
      {'title': '동기부여', 'icon': '💪'},
      {'title': '습관 만들기', 'icon': '◎'},
      {'title': '계획 전략', 'icon': '📊'},
    ];
    
    return Container(
      height: 60,
      margin: EdgeInsets.symmetric(horizontal: 20),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,  // 가로 스크롤
        itemCount: quickQuestions.length,
        itemBuilder: (context, index) {
          final question = quickQuestions[index];
          return Container(
            margin: EdgeInsets.only(right: 12),
            child: ElevatedButton(
              onPressed: () => _sendQuickQuestion(question['title']!),
              style: ElevatedButton.styleFrom(
                backgroundColor: themeProvider.backgroundColor,
                foregroundColor: themeProvider.textColor,
                side: BorderSide(color: themeProvider.borderColor),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    question['icon']!,
                    style: TextStyle(fontSize: 16),
                  ),
                  SizedBox(width: 6),
                  Text(
                    question['title']!,
                    style: TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
  
  // 채팅 영역을 만드는 함수
  Widget _buildChatArea(ThemeProvider themeProvider) {
    return Container(
      margin: EdgeInsets.all(20),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: themeProvider.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          // 채팅 제목
          Row(
            children: [
              Text(
                '💬',
                style: TextStyle(fontSize: 20),
              ),
              SizedBox(width: 8),
              Text(
                '상담 채팅',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: themeProvider.textColor,
                ),
              ),
            ],
          ),
          
          SizedBox(height: 12),
          
          Divider(color: themeProvider.borderColor),
          
          // 실제 채팅 메시지들
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              itemCount: _messages.length + (_isAiTyping ? 1 : 0),  // AI가 타이핑 중이면 +1
              itemBuilder: (context, index) {
                // AI가 타이핑 중일 때 로딩 표시
                if (index == _messages.length && _isAiTyping) {
                  return _buildTypingIndicator(themeProvider);
                }
                
                // 일반 메시지 표시
                final message = _messages[index];
                return _buildMessageBubble(message, themeProvider);
              },
            ),
          ),
        ],
      ),
    );
  }
  
  // 개별 메시지 말풍선을 만드는 함수
  Widget _buildMessageBubble(ChatMessage message, ThemeProvider themeProvider) {
    final isUser = message.isUser;  // 사용자 메시지인지 AI 메시지인지 확인
    
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: isUser 
            ? MainAxisAlignment.end     // 사용자 메시지는 오른쪽
            : MainAxisAlignment.start,  // AI 메시지는 왼쪽
        children: [
          if (!isUser) ...[
            // AI 아바타
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: themeProvider.primaryColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(
                  '◆',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            SizedBox(width: 8),
          ],
          
          // 메시지 내용
          Flexible(
            child: Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isUser 
                    ? themeProvider.primaryColor      // 사용자 메시지는 파란색
                    : themeProvider.backgroundColor,  // AI 메시지는 배경색
                borderRadius: BorderRadius.circular(12),
                border: isUser 
                    ? null 
                    : Border.all(color: themeProvider.borderColor),
              ),
              child: Text(
                message.content,
                style: TextStyle(
                  color: isUser 
                      ? Colors.white                    // 사용자 메시지는 흰색 글씨
                      : themeProvider.textColor,        // AI 메시지는 테마 색상
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
            ),
          ),
          
          if (isUser) ...[
            SizedBox(width: 8),
            // 사용자 아바타
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: themeProvider.successColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Icon(
                  Icons.person,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
  
  // AI가 타이핑 중일 때 표시할 애니메이션
  Widget _buildTypingIndicator(ThemeProvider themeProvider) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          // AI 아바타
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: themeProvider.primaryColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(
                '◆',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          SizedBox(width: 8),
          
          // 타이핑 애니메이션
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: themeProvider.backgroundColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: themeProvider.borderColor),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'AI가 생각하는 중',
                  style: TextStyle(
                    color: themeProvider.secondaryTextColor,
                    fontSize: 14,
                  ),
                ),
                SizedBox(width: 8),
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(themeProvider.primaryColor),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  // 메시지 입력 영역을 만드는 함수
  Widget _buildMessageInput(ThemeProvider themeProvider) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: themeProvider.cardColor,
        border: Border(
          top: BorderSide(color: themeProvider.borderColor),
        ),
      ),
      child: Row(
        children: [
          // 메시지 입력 필드
          Expanded(
            child: TextField(
              controller: _messageController,
              style: TextStyle(color: themeProvider.textColor),
              decoration: InputDecoration(
                hintText: 'AI 코치에게 질문해보세요...',
                hintStyle: TextStyle(color: themeProvider.secondaryTextColor),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide(color: themeProvider.borderColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide(color: themeProvider.primaryColor, width: 2),
                ),
                filled: true,
                fillColor: themeProvider.backgroundColor,
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              // 엔터를 누르면 메시지 전송
              onSubmitted: (text) => _sendMessage(),
            ),
          ),
          
          SizedBox(width: 12),
          
          // 전송 버튼
          Container(
            width: 48,
            height: 48,
            child: ElevatedButton(
              onPressed: _isAiTyping ? null : _sendMessage,  // AI가 타이핑 중이면 비활성화
              style: ElevatedButton.styleFrom(
                backgroundColor: themeProvider.primaryColor,
                foregroundColor: Colors.white,
                shape: CircularBorder(),  // 원형 버튼
                padding: EdgeInsets.zero,
              ),
              child: Icon(
                Icons.send,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  // === 기능 함수들 ===
  
  // 앱 시작 시 환영 메시지를 추가하는 함수
  void _addWelcomeMessage() {
    final welcomeMessage = ChatMessage(
      content: '안녕하세요! 저는 당신의 성공을 도와드리는 AI 코치입니다. 🚀\n\n'
          '목표 달성, 시간 관리, 동기부여 등 어떤 주제든 편하게 질문해주세요!\n\n'
          '💡 빠른 질문 버튼을 사용하면 더 쉽게 조언을 받을 수 있어요.',
      isUser: false,
      timestamp: DateTime.now(),
    );
    
    setState(() {
      _messages.add(welcomeMessage);
    });
  }
  
  // 사용자가 메시지를 보내는 함수
  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;  // 빈 메시지는 보내지 않음
    
    // 사용자 메시지 추가
    final userMessage = ChatMessage(
      content: text,
      isUser: true,
      timestamp: DateTime.now(),
    );
    
    setState(() {
      _messages.add(userMessage);
      _isAiTyping = true;  // AI가 답변을 생성 중임을 표시
    });
    
    // 입력 필드 초기화
    _messageController.clear();
    
    // 채팅 영역을 아래로 스크롤
    _scrollToBottom();
    
    // AI 답변 생성 (조금 지연 후)
    Future.delayed(Duration(milliseconds: 500), () {
      _generateAiResponse(text);
    });
  }
  
  // 빠른 질문 버튼을 누를 때 실행되는 함수
  void _sendQuickQuestion(String topic) {
    _messageController.text = '${topic}에 대해 조언해주세요';
    _sendMessage();
  }
  
  // AI 답변을 생성하는 함수 (HTML의 generateAIResponse와 같음)
  void _generateAiResponse(String userMessage) async {
    try {
      // AI 서비스를 통해 답변 생성
      final aiResponse = _aiService.generateResponse(userMessage);
      
      // AI 메시지 추가
      final aiMessage = ChatMessage(
        content: aiResponse,
        isUser: false,
        timestamp: DateTime.now(),
      );
      
      setState(() {
        _messages.add(aiMessage);
        _isAiTyping = false;  // AI 타이핑 완료
      });
      
      // 채팅 영역을 아래로 스크롤
      _scrollToBottom();
      
    } catch (e) {
      // 오류가 발생했을 때
      final errorMessage = ChatMessage(
        content: '죄송합니다. 답변을 생성하는 중 오류가 발생했습니다. 다시 시도해주세요.',
        isUser: false,
        timestamp: DateTime.now(),
      );
      
      setState(() {
        _messages.add(errorMessage);
        _isAiTyping = false;
      });
      
      _scrollToBottom();
    }
  }
  
  // 채팅 영역을 맨 아래로 스크롤하는 함수
  void _scrollToBottom() {
    Future.delayed(Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }
}

// 채팅 메시지 클래스 (HTML의 chat message 객체와 같은 역할)
class ChatMessage {
  final String content;     // 메시지 내용
  final bool isUser;        // 사용자 메시지인지 AI 메시지인지
  final DateTime timestamp; // 메시지 보낸 시간
  
  ChatMessage({
    required this.content,
    required this.isUser,
    required this.timestamp,
  });
}
