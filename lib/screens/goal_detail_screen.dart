import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'dart:io';
import '../providers/goal_provider.dart';
import '../providers/user_provider.dart';
import '../models/goal_model.dart';

/// 목표 상세 설정 화면
/// 목표의 세부 정보와 알림 설정을 관리하는 화면
class GoalDetailScreen extends StatefulWidget {
  final Goal goal;
  final File? selectedImage;
  final String? audioPath;

  const GoalDetailScreen({
    super.key,
    required this.goal,
    this.selectedImage,
    this.audioPath,
  });

  @override
  State<GoalDetailScreen> createState() => _GoalDetailScreenState();
}

class _GoalDetailScreenState extends State<GoalDetailScreen> {
  final FlutterLocalNotificationsPlugin _notificationsPlugin = 
      FlutterLocalNotificationsPlugin();
  
  late Goal _currentGoal;
  final List<DateTime> _reminderTimes = [];
  int _customYears = 1; // 사용자 정의 연도
  DateTime? _targetDate; // 목표 달성 예정일

  @override
  void initState() {
    super.initState();
    _currentGoal = widget.goal;
    _customYears = widget.goal.customYears;
    _targetDate = widget.goal.targetDate ?? widget.goal.categoryTargetDate;
    _initializeNotifications();
  }

  /// 알림 초기화
  Future<void> _initializeNotifications() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );
    
    await _notificationsPlugin.initialize(initSettings);
  }

  /// 알림 시간 추가
  Future<void> _addReminderTime() async {
    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (time != null) {
      final DateTime? date = await showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: DateTime.now(),
        lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
      );

      if (date != null) {
        final DateTime reminderDateTime = DateTime(
          date.year,
          date.month,
          date.day,
          time.hour,
          time.minute,
        );

        setState(() {
          _reminderTimes.add(reminderDateTime);
        });
      }
    }
  }

  /// 알림 시간 제거
  void _removeReminderTime(int index) {
    setState(() {
      _reminderTimes.removeAt(index);
    });
  }

  /// 사용자 정의 연도 설정
  void _setCustomYears() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('목표 달성 기간 설정'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('몇 년 후에 달성하고 싶으신가요?'),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: '연도',
                      suffixText: '년',
                    ),
                    controller: TextEditingController(
                      text: _customYears.toString(),
                    ),
                    onChanged: (value) {
                      final years = int.tryParse(value);
                      if (years != null && years > 0 && years <= 50) {
                        _customYears = years;
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('취소'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _targetDate = DateTime(
                  DateTime.now().year + _customYears,
                  DateTime.now().month,
                  DateTime.now().day,
                );
              });
              Navigator.pop(context);
            },
            child: const Text('설정'),
          ),
        ],
      ),
    );
  }

  /// 목표 저장
  Future<void> _saveGoal() async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final goalProvider = Provider.of<GoalProvider>(context, listen: false);

    if (userProvider.firebaseUser == null) return;

    // TODO: 이미지와 오디오 파일을 Firebase Storage에 업로드
    String? imageUrl;
    String? audioUrl;

    if (widget.selectedImage != null) {
      // 이미지 업로드 로직 구현 필요
      imageUrl = null; // 임시로 null 설정
    }

    if (widget.audioPath != null) {
      // 오디오 업로드 로직 구현 필요
      audioUrl = null; // 임시로 null 설정
    }

    // 목표 업데이트
    final updatedGoal = _currentGoal.copyWith(
      reminderTimes: _reminderTimes,
      targetDate: _targetDate,
      customYears: widget.goal.category == GoalCategory.custom ? _customYears : 1,
      imageUrl: imageUrl,
      audioUrl: audioUrl,
    );

    final success = await goalProvider.addGoal(
      updatedGoal,
      userProvider.firebaseUser!.uid,
    );

    if (success) {
      // 알림 스케줄링
      await _scheduleNotifications(updatedGoal);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('목표가 성공적으로 저장되었습니다')),
      );
      
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('목표 저장에 실패했습니다')),
      );
    }
  }

  /// 알림 스케줄링
  Future<void> _scheduleNotifications(Goal goal) async {
    for (int i = 0; i < goal.reminderTimes.length; i++) {
      final reminderTime = goal.reminderTimes[i];
      
      await _notificationsPlugin.zonedSchedule(
        goal.hashCode + i, // 고유 ID
        '목표 알림',
        goal.title,
        _convertToTZDateTime(reminderTime),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'goal_reminders',
            '목표 알림',
            channelDescription: '설정한 목표를 알려드립니다',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    }
  }

  /// DateTime을 TZDateTime으로 변환
  dynamic _convertToTZDateTime(DateTime dateTime) {
    // TODO: timezone 패키지를 사용하여 올바른 TZDateTime 반환
    return dateTime; // 임시 구현
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('목표 상세 설정'),
        elevation: 0,
      ),
      
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 목표 정보 표시
            _buildGoalInfo(),
            
            const SizedBox(height: 30),
            
            // 목표 기간 설정
            _buildTargetDateSection(),
            
            const SizedBox(height: 30),
            
            // 알림 설정
            _buildReminderSection(),
            
            const SizedBox(height: 30),
            
            // 첨부 파일 미리보기
            _buildAttachmentsPreview(),
            
            const SizedBox(height: 40),
            
            // 저장 버튼
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _saveGoal,
                child: const Text(
                  '목표 저장하기',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 목표 정보 섹션
  Widget _buildGoalInfo() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _currentGoal.title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          
          if (_currentGoal.description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              _currentGoal.description,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.grey[600],
              ),
            ),
          ],
          
          const SizedBox(height: 12),
          
          // 카테고리 배지
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _currentGoal.category.displayName,
              style: TextStyle(
                color: Theme.of(context).primaryColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 목표 기간 설정 섹션
  Widget _buildTargetDateSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '목표 달성 예정일',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        
        const SizedBox(height: 16),
        
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.withOpacity(0.2)),
          ),
          child: Row(
            children: [
              Icon(
                Icons.event,
                color: Theme.of(context).primaryColor,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _targetDate != null
                          ? '${_targetDate!.year}년 ${_targetDate!.month}월 ${_targetDate!.day}일'
                          : '날짜를 선택해주세요',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    if (_targetDate != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${_targetDate!.difference(DateTime.now()).inDays}일 남음',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (widget.goal.category == GoalCategory.custom)
                TextButton(
                  onPressed: _setCustomYears,
                  child: const Text('변경'),
                ),
            ],
          ),
        ),
      ],
    );
  }

  /// 알림 설정 섹션
  Widget _buildReminderSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '알림 설정',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            TextButton.icon(
              onPressed: _addReminderTime,
              icon: const Icon(Icons.add),
              label: const Text('추가'),
            ),
          ],
        ),
        
        const SizedBox(height: 16),
        
        if (_reminderTimes.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.withOpacity(0.2)),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.notifications_off_outlined,
                  size: 48,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 8),
                Text(
                  '설정된 알림이 없습니다',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '알림을 추가하여 목표를 잊지 마세요',
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          )
        else
          ..._reminderTimes.asMap().entries.map((entry) {
            final index = entry.key;
            final reminderTime = entry.value;
            
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.notifications_active,
                    color: Theme.of(context).primaryColor,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${reminderTime.year}년 ${reminderTime.month}월 ${reminderTime.day}일',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        Text(
                          '${reminderTime.hour.toString().padLeft(2, '0')}:${reminderTime.minute.toString().padLeft(2, '0')}',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => _removeReminderTime(index),
                    icon: const Icon(Icons.delete_outline),
                    color: Colors.red,
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }

  /// 첨부 파일 미리보기 섹션
  Widget _buildAttachmentsPreview() {
    if (widget.selectedImage == null && widget.audioPath == null) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '첨부 파일',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        
        const SizedBox(height: 16),
        
        if (widget.selectedImage != null) ...[
          Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              image: DecorationImage(
                image: FileImage(widget.selectedImage!),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        
        if (widget.audioPath != null)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.audiotrack,
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text('음성 메모가 첨부되었습니다'),
                ),
                Icon(
                  Icons.play_arrow,
                  color: Theme.of(context).primaryColor,
                ),
              ],
            ),
          ),
      ],
    );
  }
}


