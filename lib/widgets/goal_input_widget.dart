// 목표 입력 위젯입니다
// HTML의 목표 설정 폼과 미디어 추가 기능을 Flutter로 변환한 것입니다

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../providers/theme_provider.dart';
import '../providers/goal_provider.dart';
import '../services/media_service.dart';

class GoalInputWidget extends StatefulWidget {
  @override
  _GoalInputWidgetState createState() => _GoalInputWidgetState();
}

class _GoalInputWidgetState extends State<GoalInputWidget> {
  // 입력 폼 컨트롤러들 (HTML의 input 요소들과 같은 역할)
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _customNumberController = TextEditingController();
  
  // 선택된 값들을 저장하는 변수들
  String _selectedCategory = 'custom';           // 목표 분류 (HTML의 goalCategory와 같음)
  String _selectedUnit = 'days';                 // 기간 단위 (일/주/개월/년)
  bool _showCustomPeriod = true;                 // 사용자 정의 기간 표시 여부
  
  // 미디어 관련 변수들
  String? _selectedImagePath;                    // 선택된 이미지 경로
  String? _recordedAudioPath;                    // 녹음된 음성 경로
  bool _isRecording = false;                     // 현재 녹음 중인지 여부
  
  @override
  void dispose() {
    // 메모리 누수 방지를 위해 컨트롤러들을 정리합니다
    _titleController.dispose();
    _descriptionController.dispose();
    _customNumberController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        
        // === 목표 제목 입력 ===
        _buildInputField(
          controller: _titleController,
          label: '목표 제목',
          placeholder: '예: 6개월 다이어트 성공하기',
          themeProvider: themeProvider,
        ),
        
        SizedBox(height: 16),
        
        // === 목표 설명 입력 ===
        _buildInputField(
          controller: _descriptionController,
          label: '목표 설명',
          placeholder: '목표에 대한 자세한 설명을 입력해주세요',
          maxLines: 3,  // 여러 줄 입력 가능
          themeProvider: themeProvider,
        ),
        
        SizedBox(height: 16),
        
        // === 목표 기간 설정 ===
        _buildPeriodSelector(themeProvider),
        
        SizedBox(height: 16),
        
        // === 미디어 추가 버튼들 ===
        _buildMediaButtons(themeProvider),
        
        SizedBox(height: 20),
        
        // === 목표 설정 버튼 ===
        _buildSubmitButton(themeProvider),
      ],
    );
  }
  
  // 입력 필드를 만드는 함수 (HTML의 input, textarea와 같은 역할)
  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String placeholder,
    required ThemeProvider themeProvider,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 라벨
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: themeProvider.textColor,
          ),
        ),
        
        SizedBox(height: 8),
        
        // 입력 필드
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: TextStyle(
            color: themeProvider.textColor,
            fontSize: 16,
          ),
          decoration: InputDecoration(
            hintText: placeholder,
            hintStyle: TextStyle(
              color: themeProvider.secondaryTextColor,
            ),
            
            // 테두리 스타일
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: themeProvider.borderColor),
            ),
            
            // 포커스된 상태의 테두리
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: themeProvider.primaryColor, width: 2),
            ),
            
            // 배경색
            filled: true,
            fillColor: themeProvider.backgroundColor,
            
            // 내부 여백
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ],
    );
  }
  
  // 목표 기간 선택기를 만드는 함수 (HTML의 기간 설정 부분과 같음)
  Widget _buildPeriodSelector(ThemeProvider themeProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '목표 완성 기간',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: themeProvider.textColor,
          ),
        ),
        
        SizedBox(height: 8),
        
        // 기간 분류 선택 (1년, 5년, 10년, 인생, 사용자정의)
        Container(
          padding: EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: themeProvider.backgroundColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: themeProvider.borderColor),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedCategory,
              isExpanded: true,
              style: TextStyle(color: themeProvider.textColor),
              dropdownColor: themeProvider.cardColor,
              
              onChanged: (String? newValue) {
                setState(() {
                  _selectedCategory = newValue!;
                  _showCustomPeriod = newValue == 'custom';  // 사용자정의일 때만 세부 설정 표시
                });
              },
              
              items: [
                DropdownMenuItem(value: 'shortterm', child: Text('1년 목표')),
                DropdownMenuItem(value: 'midterm', child: Text('5년 목표')),
                DropdownMenuItem(value: 'longterm', child: Text('10년 목표')),
                DropdownMenuItem(value: 'lifetime', child: Text('인생 목표')),
                DropdownMenuItem(value: 'custom', child: Text('사용자 정의')),
              ],
            ),
          ),
        ),
        
        // 사용자 정의 기간 설정 (HTML의 customPeriod 부분과 같음)
        if (_showCustomPeriod) ...[
          SizedBox(height: 12),
          Row(
            children: [
              // 숫자 입력
              Expanded(
                flex: 2,
                child: TextField(
                  controller: _customNumberController,
                  keyboardType: TextInputType.number,
                  style: TextStyle(color: themeProvider.textColor),
                  decoration: InputDecoration(
                    hintText: '예: 30',
                    hintStyle: TextStyle(color: themeProvider.secondaryTextColor),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: themeProvider.borderColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: themeProvider.primaryColor, width: 2),
                    ),
                    filled: true,
                    fillColor: themeProvider.backgroundColor,
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              ),
              
              SizedBox(width: 8),
              
              // 단위 선택
              Expanded(
                flex: 3,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: themeProvider.backgroundColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: themeProvider.borderColor),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedUnit,
                      isExpanded: true,
                      style: TextStyle(color: themeProvider.textColor, fontSize: 14),
                      dropdownColor: themeProvider.cardColor,
                      
                      onChanged: (String? newValue) {
                        setState(() {
                          _selectedUnit = newValue!;
                        });
                      },
                      
                      items: [
                        DropdownMenuItem(value: 'days', child: Text('일')),
                        DropdownMenuItem(value: 'weeks', child: Text('주')),
                        DropdownMenuItem(value: 'months', child: Text('개월')),
                        DropdownMenuItem(value: 'years', child: Text('년')),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          
          // 예상 완성일 미리보기 (HTML의 targetDatePreview와 같음)
          if (_customNumberController.text.isNotEmpty) ...[
            SizedBox(height: 8),
            _buildTargetDatePreview(themeProvider),
          ],
        ],
      ],
    );
  }
  
  // 예상 완성일 미리보기를 만드는 함수
  Widget _buildTargetDatePreview(ThemeProvider themeProvider) {
    try {
      final number = int.parse(_customNumberController.text);
      final today = DateTime.now();
      DateTime targetDate = today;
      
      // 단위에 따라 예상 완성일 계산 (HTML 로직과 동일)
      switch (_selectedUnit) {
        case 'days':
          targetDate = today.add(Duration(days: number));
          break;
        case 'weeks':
          targetDate = today.add(Duration(days: number * 7));
          break;
        case 'months':
          targetDate = DateTime(today.year, today.month + number, today.day);
          break;
        case 'years':
          targetDate = DateTime(today.year + number, today.month, today.day);
          break;
      }
      
      return Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: themeProvider.primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          '예상 완성일: ${DateFormat('yyyy년 M월 d일').format(targetDate)}',
          style: TextStyle(
            fontSize: 12,
            color: themeProvider.primaryColor,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    } catch (e) {
      return SizedBox.shrink();  // 오류가 있으면 아무것도 표시하지 않음
    }
  }
  
  // 미디어 추가 버튼들을 만드는 함수 (HTML의 이미지/음성 버튼과 같음)
  Widget _buildMediaButtons(ThemeProvider themeProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '미디어 추가 (선택사항)',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: themeProvider.textColor,
          ),
        ),
        
        SizedBox(height: 8),
        
        Row(
          children: [
            // 이미지 추가 버튼 (이제 실제로 작동함!)
            Expanded(
              child: ElevatedButton(
                onPressed: () => _selectImage(),  // 실제 이미지 선택 함수 연결
                style: ElevatedButton.styleFrom(
                  backgroundColor: themeProvider.backgroundColor,
                  foregroundColor: themeProvider.textColor,
                  side: BorderSide(color: themeProvider.borderColor),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: EdgeInsets.symmetric(vertical: 12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('◻', style: TextStyle(fontSize: 16)),  // HTML의 ◻ 아이콘과 같음
                    SizedBox(width: 8),
                    Text('이미지', style: TextStyle(fontSize: 14)),
                  ],
                ),
              ),
            ),
            
            SizedBox(width: 12),
            
            // 음성 녹음 버튼 (이제 실제로 작동함!)
            Expanded(
              child: ElevatedButton(
                onPressed: () => _toggleRecording(),  // 실제 음성 녹음 함수 연결
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isRecording 
                      ? themeProvider.errorColor      // 녹음 중이면 빨간색
                      : themeProvider.backgroundColor, // 아니면 기본 배경색
                  foregroundColor: _isRecording 
                      ? Colors.white                   // 녹음 중이면 흰색 글씨
                      : themeProvider.textColor,       // 아니면 기본 글씨색
                  side: BorderSide(
                    color: _isRecording 
                        ? themeProvider.errorColor 
                        : themeProvider.borderColor
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: EdgeInsets.symmetric(vertical: 12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _isRecording ? '◻' : '◉',  // 녹음 중이면 정지, 아니면 시작 아이콘
                      style: TextStyle(fontSize: 16),
                    ),
                    SizedBox(width: 8),
                    Text(
                      _isRecording ? '중지' : '음성',
                      style: TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        
        // 선택된 미디어 미리보기
        if (_selectedImagePath != null || _recordedAudioPath != null) ...[
          SizedBox(height: 12),
          _buildMediaPreview(themeProvider),
        ],
      ],
    );
  }
  
  // 선택된 미디어 미리보기를 만드는 함수 (향상된 버전)
  Widget _buildMediaPreview(ThemeProvider themeProvider) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: themeProvider.backgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: themeProvider.primaryColor, width: 2),  // 선택됨을 나타내는 파란색 테두리
        boxShadow: [
          BoxShadow(
            color: themeProvider.primaryColor.withOpacity(0.1),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // 이미지 미리보기
          if (_selectedImagePath != null) ...[
            Row(
              children: [
                Text('◻', style: TextStyle(fontSize: 16, color: themeProvider.primaryColor)),
                SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '이미지가 선택되었습니다',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: themeProvider.textColor,
                        ),
                      ),
                      SizedBox(height: 2),
                      FutureBuilder<String>(
                        // 파일 크기를 비동기로 가져오기
                        future: _getImageInfo(),
                        builder: (context, snapshot) {
                          return Text(
                            snapshot.data ?? '파일 정보 확인 중...',
                            style: TextStyle(
                              fontSize: 12,
                              color: themeProvider.secondaryTextColor,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                // 재생 버튼 (이미지 보기)
                IconButton(
                  onPressed: () => _previewImage(),
                  icon: Icon(Icons.visibility, size: 20, color: themeProvider.primaryColor),
                  tooltip: '이미지 미리보기',
                ),
                // 삭제 버튼
                IconButton(
                  onPressed: () => setState(() => _selectedImagePath = null),
                  icon: Icon(Icons.close, size: 16, color: themeProvider.errorColor),
                  tooltip: '이미지 제거',
                ),
              ],
            ),
          ],
          
          // 오디오 미리보기
          if (_recordedAudioPath != null) ...[
            if (_selectedImagePath != null) SizedBox(height: 8),
            Row(
              children: [
                Text('◉', style: TextStyle(fontSize: 16, color: themeProvider.primaryColor)),
                SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '음성이 녹음되었습니다',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: themeProvider.textColor,
                        ),
                      ),
                      SizedBox(height: 2),
                      FutureBuilder<String>(
                        // 오디오 파일 정보를 비동기로 가져오기
                        future: _getAudioInfo(),
                        builder: (context, snapshot) {
                          return Text(
                            snapshot.data ?? '파일 정보 확인 중...',
                            style: TextStyle(
                              fontSize: 12,
                              color: themeProvider.secondaryTextColor,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                // 재생 버튼
                IconButton(
                  onPressed: () => _playAudio(),
                  icon: Icon(Icons.play_arrow, size: 20, color: themeProvider.primaryColor),
                  tooltip: '음성 재생',
                ),
                // 삭제 버튼
                IconButton(
                  onPressed: () => setState(() => _recordedAudioPath = null),
                  icon: Icon(Icons.close, size: 16, color: themeProvider.errorColor),
                  tooltip: '음성 제거',
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
  
  // 이미지 파일 정보를 가져오는 함수
  Future<String> _getImageInfo() async {
    if (_selectedImagePath == null) return '';
    
    try {
      final mediaService = MediaService();
      final fileSize = mediaService.getFileSize(_selectedImagePath!);
      final fileName = _selectedImagePath!.split('/').last;
      return '$fileName ($fileSize)';
    } catch (e) {
      return '파일 정보 확인 실패';
    }
  }
  
  // 오디오 파일 정보를 가져오는 함수
  Future<String> _getAudioInfo() async {
    if (_recordedAudioPath == null) return '';
    
    try {
      final mediaService = MediaService();
      final fileSize = mediaService.getFileSize(_recordedAudioPath!);
      final duration = await mediaService.getAudioDuration(_recordedAudioPath!);
      return '길이: $duration ($fileSize)';
    } catch (e) {
      return '파일 정보 확인 실패';
    }
  }
  
  // 이미지 미리보기를 보여주는 함수
  void _previewImage() {
    if (_selectedImagePath == null) return;
    
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Container(
          padding: EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '선택된 이미지',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 16),
              Image.file(
                File(_selectedImagePath!),
                fit: BoxFit.contain,
                height: 300,
              ),
              SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text('닫기'),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  // 오디오를 재생하는 함수
  void _playAudio() async {
    if (_recordedAudioPath == null) return;
    
    try {
      final mediaService = MediaService();
      final success = await mediaService.playAudio(_recordedAudioPath!);
      
      if (success) {
        _showMessage('음성을 재생합니다 ◉');
      } else {
        _showMessage('음성 재생에 실패했습니다');
      }
    } catch (e) {
      print('음성 재생 오류: $e');
      _showMessage('음성 재생 중 오류가 발생했습니다');
    }
  }
  
  // 목표 설정 버튼을 만드는 함수
  Widget _buildSubmitButton(ThemeProvider themeProvider) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () => _submitGoal(),
        style: ElevatedButton.styleFrom(
          backgroundColor: themeProvider.primaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: EdgeInsets.symmetric(vertical: 16),
          elevation: 8,  // 그림자 효과
        ),
        child: Text(
          '목표 설정하기',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
  
  // === 기능 함수들 ===
  
  // 이미지를 선택하는 함수 (실제 구현)
  void _selectImage() async {
    try {
      print('이미지 선택 시작');
      
      // MediaService를 사용해서 이미지 선택 다이얼로그 표시
      final mediaService = MediaService();
      final imagePath = await mediaService.showImagePickerDialog(context);
      
      if (imagePath != null) {
        setState(() {
          _selectedImagePath = imagePath;
        });
        _showMessage('이미지가 선택되었습니다! ◻');
        print('이미지 선택 완료: $imagePath');
      } else {
        print('이미지 선택이 취소되었습니다');
      }
      
    } catch (e) {
      print('이미지 선택 오류: $e');
      _showMessage('이미지 선택 중 오류가 발생했습니다.');
    }
  }
  
  // 음성 녹음을 시작/중지하는 함수 (실제 구현)
  void _toggleRecording() async {
    try {
      final mediaService = MediaService();
      
      if (_isRecording) {
        // 녹음 중지
        print('음성 녹음 중지 시도');
        final audioPath = await mediaService.stopRecording();
        
        setState(() {
          _isRecording = false;
        });
        
        if (audioPath != null) {
          setState(() {
            _recordedAudioPath = audioPath;
          });
          _showMessage('음성 녹음이 완료되었습니다! ◉');
          print('음성 녹음 완료: $audioPath');
        } else {
          _showMessage('음성 녹음 저장에 실패했습니다.');
        }
        
      } else {
        // 녹음 시작
        print('음성 녹음 시작 시도');
        final success = await mediaService.startRecording();
        
        if (success) {
          setState(() {
            _isRecording = true;
          });
          _showMessage('음성 녹음을 시작합니다... (다시 누르면 중지)');
          print('음성 녹음 시작됨');
        } else {
          _showMessage('음성 녹음을 시작할 수 없습니다. 마이크 권한을 확인해주세요.');
        }
      }
      
    } catch (e) {
      print('음성 녹음 오류: $e');
      setState(() {
        _isRecording = false;
      });
      _showMessage('음성 녹음 중 오류가 발생했습니다.');
    }
  }
  
  // 목표를 제출하는 함수 (HTML의 addGoal() 함수와 같은 역할)
  void _submitGoal() async {
    final goalProvider = Provider.of<GoalProvider>(context, listen: false);
    
    // 입력값 검증
    if (_titleController.text.trim().isEmpty) {
      _showMessage('목표 제목을 입력해주세요.');
      return;
    }
    
    if (_descriptionController.text.trim().isEmpty) {
      _showMessage('목표 설명을 입력해주세요.');
      return;
    }
    
    // 목표 분류 결정
    String category;
    DateTime? targetDate;
    
    if (_selectedCategory == 'custom') {
      if (_customNumberController.text.isEmpty) {
        _showMessage('목표 완성 기간을 입력해주세요.');
        return;
      }
      
      final number = int.tryParse(_customNumberController.text);
      if (number == null || number <= 0) {
        _showMessage('올바른 숫자를 입력해주세요.');
        return;
      }
      
      // 사용자 정의 분류 생성
      final unitNames = {
        'days': '일',
        'weeks': '주',
        'months': '개월',
        'years': '년',
      };
      category = '$number${unitNames[_selectedUnit]} 목표';
      
      // 목표 완성 예정일 계산
      final today = DateTime.now();
      switch (_selectedUnit) {
        case 'days':
          targetDate = today.add(Duration(days: number));
          break;
        case 'weeks':
          targetDate = today.add(Duration(days: number * 7));
          break;
        case 'months':
          targetDate = DateTime(today.year, today.month + number, today.day);
          break;
        case 'years':
          targetDate = DateTime(today.year + number, today.month, today.day);
          break;
      }
    } else {
      // 미리 정의된 분류 사용
      final categoryNames = {
        'shortterm': '1년 목표',
        'midterm': '5년 목표',
        'longterm': '10년 목표',
        'lifetime': '인생 목표',
      };
      category = categoryNames[_selectedCategory]!;
    }
    
    // 목표 추가 시도
    final success = await goalProvider.addGoal(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      category: category,
      targetDate: targetDate,
      imageUrl: _selectedImagePath,      // 나중에 실제 URL로 변경
      audioUrl: _recordedAudioPath,      // 나중에 실제 URL로 변경
    );
    
    if (success) {
      // 성공하면 폼 초기화
      _clearForm();
      
      String mediaInfo = '';
      if (_selectedImagePath != null) mediaInfo += ' ◻';
      if (_recordedAudioPath != null) mediaInfo += ' ◉';
      
      _showMessage('목표 "${_titleController.text}"가 추가되었습니다!$mediaInfo ◈');
    } else {
      // 실패하면 오류 메시지 표시
      _showMessage(goalProvider.errorMessage ?? '목표 추가 중 오류가 발생했습니다.');
    }
  }
  
  // 폼을 초기화하는 함수
  void _clearForm() {
    _titleController.clear();
    _descriptionController.clear();
    _customNumberController.clear();
    setState(() {
      _selectedCategory = 'custom';
      _selectedUnit = 'days';
      _showCustomPeriod = true;
      _selectedImagePath = null;
      _recordedAudioPath = null;
      _isRecording = false;
    });
  }
  
  // 메시지를 표시하는 함수 (HTML의 showNotification과 같은 역할)
  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}