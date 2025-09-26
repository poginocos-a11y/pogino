// 습관 입력 위젯입니다
// HTML의 습관 생성 폼을 Flutter로 만든 것입니다

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../providers/theme_provider.dart';
import '../providers/habit_provider.dart';
import '../services/media_service.dart';

class HabitInputWidget extends StatefulWidget {
  // 습관이 성공적으로 만들어졌을 때 실행할 함수
  final VoidCallback? onHabitCreated;
  
  HabitInputWidget({this.onHabitCreated});
  
  @override
  _HabitInputWidgetState createState() => _HabitInputWidgetState();
}

class _HabitInputWidgetState extends State<HabitInputWidget> {
  // 입력 폼을 관리하는 컨트롤러들 (HTML의 input 요소와 같은 역할)
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  
  // 선택된 값들을 저장하는 변수들
  DateTime _selectedStartDate = DateTime.now();  // 시작 날짜 (기본값: 오늘)
  TimeOfDay _selectedTime = TimeOfDay.now();     // 알림 시간 (기본값: 현재 시간)
  String _selectedFrequency = '매일';             // 빈도 (기본값: 매일)
  
  // 미디어 관련 변수들 (나중에 구현 예정)
  String? _selectedImagePath;    // 선택된 이미지 경로
  String? _recordedAudioPath;    // 녹음된 음성 경로
  bool _isRecording = false;     // 현재 녹음 중인지 여부
  
  @override
  void dispose() {
    // 메모리 누수를 방지하기 위해 컨트롤러들을 정리합니다
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,  // 왼쪽 정렬
      children: [
        
        // === 습관 이름 입력 ===
        _buildInputField(
          controller: _nameController,
          label: '습관 이름',
          placeholder: '예: 매일 아침 운동하기',
          themeProvider: themeProvider,
        ),
        
        SizedBox(height: 16),
        
        // === 습관 설명 입력 ===
        _buildInputField(
          controller: _descriptionController,
          label: '습관 설명 (선택사항)',
          placeholder: '이 습관에 대한 자세한 설명을 적어보세요',
          maxLines: 2,  // 2줄로 입력 가능
          themeProvider: themeProvider,
        ),
        
        SizedBox(height: 16),
        
        // === 시작 날짜 선택 ===
        _buildDateSelector(themeProvider),
        
        SizedBox(height: 16),
        
        // === 알림 시간 선택 ===
        _buildTimeSelector(themeProvider),
        
        SizedBox(height: 16),
        
        // === 빈도 선택 ===
        _buildFrequencySelector(themeProvider),
        
        SizedBox(height: 16),
        
        // === 미디어 추가 버튼들 (임시로 비활성화) ===
        _buildMediaSection(themeProvider),
        
        SizedBox(height: 20),
        
        // === 습관 만들기 버튼 ===
        _buildCreateButton(themeProvider),
      ],
    );
  }
  
  // 입력 필드를 만드는 함수 (목표 입력과 비슷함)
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
        // 라벨 (제목)
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: themeProvider.textColor,
          ),
        ),
        
        SizedBox(height: 8),
        
        // 실제 입력 필드
        TextField(
          controller: controller,
          maxLines: maxLines,  // 몇 줄까지 입력할 수 있는지
          style: TextStyle(
            color: themeProvider.textColor,
            fontSize: 16,
          ),
          decoration: InputDecoration(
            hintText: placeholder,  // 힌트 텍스트
            hintStyle: TextStyle(
              color: themeProvider.secondaryTextColor,
            ),
            
            // 테두리 스타일
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: themeProvider.borderColor),
            ),
            
            // 포커스된 상태의 테두리 (클릭했을 때)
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
  
  // 날짜 선택기를 만드는 함수
  Widget _buildDateSelector(ThemeProvider themeProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '시작 날짜',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: themeProvider.textColor,
          ),
        ),
        
        SizedBox(height: 8),
        
        // 날짜 선택 버튼
        GestureDetector(
          onTap: () => _selectDate(context),  // 탭하면 날짜 선택 다이얼로그 열기
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: themeProvider.backgroundColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: themeProvider.borderColor),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today,  // 달력 아이콘
                  color: themeProvider.primaryColor,
                  size: 20,
                ),
                SizedBox(width: 12),
                Text(
                  DateFormat('yyyy년 M월 d일').format(_selectedStartDate),  // 선택된 날짜를 한국어로 표시
                  style: TextStyle(
                    fontSize: 16,
                    color: themeProvider.textColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
  
  // 시간 선택기를 만드는 함수
  Widget _buildTimeSelector(ThemeProvider themeProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '알림 시간',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: themeProvider.textColor,
          ),
        ),
        
        SizedBox(height: 8),
        
        // 시간 선택 버튼
        GestureDetector(
          onTap: () => _selectTime(context),  // 탭하면 시간 선택 다이얼로그 열기
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: themeProvider.backgroundColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: themeProvider.borderColor),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.access_time,  // 시계 아이콘
                  color: themeProvider.primaryColor,
                  size: 20,
                ),
                SizedBox(width: 12),
                Text(
                  _selectedTime.format(context),  // 선택된 시간을 표시 (예: 오후 2:30)
                  style: TextStyle(
                    fontSize: 16,
                    color: themeProvider.textColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
  
  // 빈도 선택기를 만드는 함수 (드롭다운)
  Widget _buildFrequencySelector(ThemeProvider themeProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '반복 빈도',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: themeProvider.textColor,
          ),
        ),
        
        SizedBox(height: 8),
        
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: themeProvider.backgroundColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: themeProvider.borderColor),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedFrequency,
              isExpanded: true,  // 전체 너비 사용
              style: TextStyle(color: themeProvider.textColor, fontSize: 16),
              dropdownColor: themeProvider.cardColor,  // 드롭다운 배경색
              
              // 빈도가 변경되었을 때 실행되는 함수
              onChanged: (String? newValue) {
                setState(() {
                  _selectedFrequency = newValue!;
                });
              },
              
              // 선택할 수 있는 빈도 옵션들
              items: [
                DropdownMenuItem(value: '매일', child: Text('매일')),
                DropdownMenuItem(value: '평일', child: Text('평일 (월~금)')),
                DropdownMenuItem(value: '주말', child: Text('주말 (토~일)')),
                DropdownMenuItem(value: '주간', child: Text('일주일에 한 번')),
              ],
            ),
          ),
        ),
      ],
    );
  }
  
  // 미디어 섹션을 만드는 함수 (실제 구현)
  Widget _buildMediaSection(ThemeProvider themeProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '미디어 추가 (선택사항)',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: themeProvider.textColor,  // 활성 색상으로 변경
          ),
        ),
        
        SizedBox(height: 8),
        
        Row(
          children: [
            // 이미지 추가 버튼 (활성화)
            Expanded(
              child: ElevatedButton(
                onPressed: () => _selectImage(),  // 실제 함수 연결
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
                    Text('◻', style: TextStyle(fontSize: 16)),  // HTML과 같은 아이콘
                    SizedBox(width: 8),
                    Text('사진', style: TextStyle(fontSize: 14)),
                  ],
                ),
              ),
            ),
            
            SizedBox(width: 12),
            
            // 음성 녹음 버튼 (활성화)
            Expanded(
              child: ElevatedButton(
                onPressed: () => _toggleRecording(),  // 실제 함수 연결
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isRecording 
                      ? themeProvider.errorColor      // 녹음 중이면 빨간색
                      : themeProvider.backgroundColor,
                  foregroundColor: _isRecording 
                      ? Colors.white 
                      : themeProvider.textColor,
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
                      _isRecording ? '◻' : '◉',  // 녹음 중이면 정지, 아니면 시작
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
  
  // 미디어 미리보기를 만드는 함수
  Widget _buildMediaPreview(ThemeProvider themeProvider) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: themeProvider.backgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: themeProvider.primaryColor, width: 2),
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
                  child: Text(
                    '이미지가 선택되었습니다',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: themeProvider.textColor,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => setState(() => _selectedImagePath = null),
                  icon: Icon(Icons.close, size: 16, color: themeProvider.errorColor),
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
                  child: Text(
                    '음성이 녹음되었습니다',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: themeProvider.textColor,
                    ),
                  ),
                ),
                // 재생 버튼
                IconButton(
                  onPressed: () => _playAudio(),
                  icon: Icon(Icons.play_arrow, size: 20, color: themeProvider.primaryColor),
                ),
                // 삭제 버튼
                IconButton(
                  onPressed: () => setState(() => _recordedAudioPath = null),
                  icon: Icon(Icons.close, size: 16, color: themeProvider.errorColor),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
  
  // 습관 만들기 버튼을 만드는 함수
  Widget _buildCreateButton(ThemeProvider themeProvider) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () => _createHabit(),  // 버튼을 누르면 습관 생성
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
          '습관 만들기',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
  
  // === 기능 함수들 ===
  
  // 날짜 선택 다이얼로그를 여는 함수
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedStartDate,  // 처음에 보여줄 날짜
      firstDate: DateTime.now(),        // 선택 가능한 가장 빠른 날짜 (오늘)
      lastDate: DateTime.now().add(Duration(days: 365)),  // 선택 가능한 가장 늦은 날짜 (1년 후)
    );
    
    // 사용자가 날짜를 선택했으면 저장
    if (picked != null && picked != _selectedStartDate) {
      setState(() {
        _selectedStartDate = picked;
      });
    }
  }
  
  // 시간 선택 다이얼로그를 여는 함수
  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,  // 처음에 보여줄 시간
    );
    
    // 사용자가 시간을 선택했으면 저장
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }
  
  // 습관을 실제로 생성하는 함수 (HTML의 createHabit() 함수와 같은 역할)
  void _createHabit() async {
    final habitProvider = Provider.of<HabitProvider>(context, listen: false);
    
    // 입력값 검증 (필수 항목 확인)
    if (_nameController.text.trim().isEmpty) {
      _showMessage('습관 이름을 입력해주세요.');
      return;
    }
    
    // 시간을 문자열로 변환 (예: "09:30")
    final timeString = '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}';
    
    print('새로운 습관 생성 시도: ${_nameController.text}');
    
    // HabitProvider를 통해 습관 추가
    final success = await habitProvider.addHabit(
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      startDate: _selectedStartDate,
      time: timeString,
      frequency: _selectedFrequency,
      // 미디어는 나중에 추가 예정
      imageUrl: _selectedImagePath,
      audioUrl: _recordedAudioPath,
    );
    
    if (success) {
      // 성공하면 폼 초기화
      _clearForm();
      _showMessage('습관 "${_nameController.text}"가 생성되었습니다! ◎');
      
      // 부모 위젯에게 성공했다고 알려줌
      if (widget.onHabitCreated != null) {
        widget.onHabitCreated!();
      }
    } else {
      // 실패하면 오류 메시지 표시
      _showMessage(habitProvider.errorMessage ?? '습관 생성 중 오류가 발생했습니다.');
    }
  }
  
  // 폼을 초기화하는 함수 (입력한 내용들을 모두 지움)
  void _clearForm() {
    _nameController.clear();
    _descriptionController.clear();
    setState(() {
      _selectedStartDate = DateTime.now();
      _selectedTime = TimeOfDay.now();
      _selectedFrequency = '매일';
      _selectedImagePath = null;
      _recordedAudioPath = null;
      _isRecording = false;
    });
  }
  
  // 이미지를 선택하는 함수
  void _selectImage() async {
    try {
      print('습관용 이미지 선택 시작');
      
      final mediaService = MediaService();
      final imagePath = await mediaService.showImagePickerDialog(context);
      
      if (imagePath != null) {
        setState(() {
          _selectedImagePath = imagePath;
        });
        _showMessage('이미지가 선택되었습니다! ◻');
        print('습관용 이미지 선택 완료: $imagePath');
      }
      
    } catch (e) {
      print('습관용 이미지 선택 오류: $e');
      _showMessage('이미지 선택 중 오류가 발생했습니다.');
    }
  }
  
  // 음성 녹음을 시작/중지하는 함수
  void _toggleRecording() async {
    try {
      final mediaService = MediaService();
      
      if (_isRecording) {
        // 녹음 중지
        final audioPath = await mediaService.stopRecording();
        
        setState(() {
          _isRecording = false;
        });
        
        if (audioPath != null) {
          setState(() {
            _recordedAudioPath = audioPath;
          });
          _showMessage('음성 녹음이 완료되었습니다! ◉');
        } else {
          _showMessage('음성 녹음 저장에 실패했습니다.');
        }
        
      } else {
        // 녹음 시작
        final success = await mediaService.startRecording();
        
        if (success) {
          setState(() {
            _isRecording = true;
          });
          _showMessage('음성 녹음을 시작합니다... (다시 누르면 중지)');
        } else {
          _showMessage('음성 녹음을 시작할 수 없습니다. 마이크 권한을 확인해주세요.');
        }
      }
      
    } catch (e) {
      print('습관용 음성 녹음 오류: $e');
      setState(() {
        _isRecording = false;
      });
      _showMessage('음성 녹음 중 오류가 발생했습니다.');
    }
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
      print('습관용 음성 재생 오류: $e');
      _showMessage('음성 재생 중 오류가 발생했습니다');
    }
  }
  
  // 메시지를 표시하는 함수 (HTML의 showNotification과 같은 역할)
  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: Duration(seconds: 2),  // 2초 동안 표시
        behavior: SnackBarBehavior.floating,  // 화면 위에 떠있는 스타일
      ),
    );
  }
}
