import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:provider/provider.dart';
import '../providers/goal_provider.dart';
import '../models/diary_entry.dart';
import '../widgets/diary_entry_widget.dart';

/// 목표 달성 일기장 화면
/// 달력과 함께 일기를 작성하고 목표 달성 과정을 기록하는 화면
class DiaryScreen extends StatefulWidget {
  const DiaryScreen({super.key});

  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends State<DiaryScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  final Map<DateTime, List<DiaryEntry>> _diaryEntries = {}; // 임시 데이터
  final TextEditingController _entryController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedDay = DateTime.now();
    _loadDiaryEntries();
  }

  @override
  void dispose() {
    _entryController.dispose();
    super.dispose();
  }

  /// 일기 데이터 로드 (임시 구현)
  void _loadDiaryEntries() {
    // TODO: Firebase에서 실제 데이터 로드
    final today = DateTime.now();
    final yesterday = today.subtract(const Duration(days: 1));
    
    _diaryEntries[_normalizeDate(today)] = [
      DiaryEntry(
        id: '1',
        date: today,
        content: '오늘은 영어 공부를 30분 했다. 새로운 단어 10개를 외웠고, 듣기 연습도 조금 해봤다. 꾸준히 하는 것이 중요하다는 것을 다시 한번 느꼈다.',
        mood: 4,
        goals: ['영어 공부하기'],
        createdAt: today,
      ),
    ];
    
    _diaryEntries[_normalizeDate(yesterday)] = [
      DiaryEntry(
        id: '2',
        date: yesterday,
        content: '운동을 1시간 했다. 러닝머신으로 20분 뛰고 웨이트 트레이닝을 40분 했다. 몸이 한결 가벼워진 느낌이다.',
        mood: 5,
        goals: ['운동하기'],
        createdAt: yesterday,
      ),
    ];
  }

  /// 날짜 정규화 (시간 제거)
  DateTime _normalizeDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  /// 선택된 날짜의 일기 목록 반환
  List<DiaryEntry> _getEntriesForDay(DateTime day) {
    return _diaryEntries[_normalizeDate(day)] ?? [];
  }

  /// 새 일기 추가
  void _addDiaryEntry() {
    if (_entryController.text.trim().isEmpty || _selectedDay == null) return;

    final newEntry = DiaryEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      date: _selectedDay!,
      content: _entryController.text.trim(),
      mood: 3, // 기본 기분
      goals: [], // TODO: 사용자가 선택한 목표들
      createdAt: DateTime.now(),
    );

    setState(() {
      final normalizedDate = _normalizeDate(_selectedDay!);
      if (_diaryEntries[normalizedDate] == null) {
        _diaryEntries[normalizedDate] = [];
      }
      _diaryEntries[normalizedDate]!.add(newEntry);
    });

    _entryController.clear();
    Navigator.pop(context);
  }

  /// 일기 작성 다이얼로그
  void _showAddEntryDialog() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 제목
              Text(
                '일기 작성',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              
              const SizedBox(height: 8),
              
              Text(
                _selectedDay != null
                    ? '${_selectedDay!.year}년 ${_selectedDay!.month}월 ${_selectedDay!.day}일'
                    : '',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
              ),
              
              const SizedBox(height: 20),
              
              // 일기 내용 입력
              TextField(
                controller: _entryController,
                maxLines: 8,
                decoration: const InputDecoration(
                  hintText: '오늘 목표 달성을 위해 어떤 노력을 했나요?\n느낀 점이나 배운 점을 적어보세요.',
                  border: OutlineInputBorder(),
                ),
              ),
              
              const SizedBox(height: 20),
              
              // 버튼들
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('취소'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _addDiaryEntry,
                    child: const Text('저장'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('목표 일기'),
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _showAddEntryDialog,
            icon: const Icon(Icons.add),
            tooltip: '일기 작성',
          ),
        ],
      ),
      
      body: Column(
        children: [
          // 달력
          Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: TableCalendar<DiaryEntry>(
              firstDay: DateTime.utc(2020, 1, 1),
              lastDay: DateTime.utc(2030, 12, 31),
              focusedDay: _focusedDay,
              selectedDayPredicate: (day) {
                return isSameDay(_selectedDay, day);
              },
              eventLoader: _getEntriesForDay,
              calendarStyle: CalendarStyle(
                outsideDaysVisible: false,
                weekendTextStyle: TextStyle(color: Colors.red[400]),
                holidayTextStyle: TextStyle(color: Colors.red[400]),
                selectedDecoration: BoxDecoration(
                  color: Theme.of(context).primaryColor,
                  shape: BoxShape.circle,
                ),
                todayDecoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                markerDecoration: BoxDecoration(
                  color: Colors.green[400],
                  shape: BoxShape.circle,
                ),
              ),
              headerStyle: const HeaderStyle(
                formatButtonVisible: false,
                titleCentered: true,
                leftChevronIcon: Icon(Icons.chevron_left),
                rightChevronIcon: Icon(Icons.chevron_right),
              ),
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
              },
              onPageChanged: (focusedDay) {
                _focusedDay = focusedDay;
              },
            ),
          ),
          
          // 선택된 날짜 표시
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _selectedDay != null
                      ? '${_selectedDay!.year}년 ${_selectedDay!.month}월 ${_selectedDay!.day}일의 기록'
                      : '날짜를 선택해주세요',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (_selectedDay != null)
                  Text(
                    '${_getEntriesForDay(_selectedDay!).length}개',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // 일기 목록
          Expanded(
            child: _selectedDay == null
                ? const Center(
                    child: Text('날짜를 선택하여 일기를 확인해보세요'),
                  )
                : _buildDiaryList(),
          ),
        ],
      ),
      
      // 일기 작성 버튼
      floatingActionButton: _selectedDay != null
          ? FloatingActionButton(
              onPressed: _showAddEntryDialog,
              child: const Icon(Icons.edit),
            )
          : null,
    );
  }

  /// 일기 목록 위젯
  Widget _buildDiaryList() {
    final entries = _getEntriesForDay(_selectedDay!);
    
    if (entries.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.book_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              '이 날의 일기가 없습니다',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '새로운 일기를 작성해보세요',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[500],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _showAddEntryDialog,
              icon: const Icon(Icons.add),
              label: const Text('일기 작성하기'),
            ),
          ],
        ),
      );
    }
    
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: entries.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: DiaryEntryWidget(entry: entries[index]),
        );
      },
    );
  }
}


