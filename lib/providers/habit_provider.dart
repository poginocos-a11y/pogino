// 습관 데이터를 관리하는 파일입니다
// HTML의 습관 관련 함수들을 Flutter로 변환한 것입니다

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/habit.dart';

class HabitProvider extends ChangeNotifier {
  // 현재 사용자의 모든 습관들을 담는 리스트
  List<Habit> _habits = [];
  
  // 데이터베이스 연결
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  // 상태 관리 변수들
  bool _isLoading = false;
  String? _errorMessage;
  
  // 외부에서 습관 리스트를 볼 수 있게 해주는 getter
  List<Habit> get habits => _habits;
  
  // 로딩 상태를 확인할 수 있게 해주는 getter
  bool get isLoading => _isLoading;
  
  // 오류 메시지를 확인할 수 있게 해주는 getter
  String? get errorMessage => _errorMessage;
  
  // 오늘 완료한 습관 개수
  int get todayCompletedCount {
    return _habits.where((habit) => habit.isCompletedToday).length;
  }
  
  // 전체 습관 개수
  int get totalHabitsCount => _habits.length;
  
  // 활성 습관 개수 (오늘 해야 하는 습관들)
  int get activeHabitsCount {
    return _habits.where((habit) => habit.shouldDoToday()).length;
  }
  
  // HabitProvider 생성자
  HabitProvider() {
    loadHabits();
  }
  
  // Firebase에서 습관들을 불러오는 함수
  Future<void> loadHabits() async {
    try {
      _setLoading(true);
      
      final user = _auth.currentUser;
      if (user == null) {
        print('로그인하지 않은 사용자입니다. 로컬 습관만 표시합니다.');
        _setLoading(false);
        return;
      }
      
      print('Firebase에서 습관 데이터를 불러오는 중...');
      
      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('habits')
          .orderBy('createdAt', descending: true)
          .get();
      
      _habits = snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return Habit.fromMap(data);
      }).toList();
      
      print('습관 ${_habits.length}개를 성공적으로 불러왔습니다.');
      _clearError();
      
    } catch (e) {
      print('습관 불러오기 오류: $e');
      _setError('습관을 불러오는 중 오류가 발생했습니다: $e');
    } finally {
      _setLoading(false);
    }
  }
  
  // 새로운 습관을 추가하는 함수
  Future<bool> addHabit({
    required String name,
    required String description,
    required DateTime startDate,
    required String time,
    required String frequency,
    String? imageUrl,
    String? imageName,
    String? audioUrl,
    int? audioDuration,
  }) async {
    try {
      _setLoading(true);
      
      // 입력값 검증
      if (name.trim().isEmpty) {
        _setError('습관 이름을 입력해주세요.');
        return false;
      }
      
      final user = _auth.currentUser;
      if (user == null) {
        _setError('로그인이 필요합니다.');
        return false;
      }
      
      print('새로운 습관을 추가하는 중: $name');
      
      // 새로운 습관 객체 생성
      final newHabit = Habit(
        id: '',
        name: name.trim(),
        description: description.trim(),
        startDate: startDate,
        time: time,
        frequency: frequency,
        createdAt: DateTime.now(),
        imageUrl: imageUrl,
        imageName: imageName,
        audioUrl: audioUrl,
        audioDuration: audioDuration,
      );
      
      // Firebase에 습관 저장
      final docRef = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('habits')
          .add(newHabit.toMap());
      
      // 생성된 ID로 습관 객체 업데이트
      final habitWithId = newHabit.copyWith(id: docRef.id);
      
      // 로컬 리스트에도 추가
      _habits.insert(0, habitWithId);
      
      print('습관 추가 완료: ${habitWithId.id}');
      _clearError();
      _notifyListeners();
      
      return true;
      
    } catch (e) {
      print('습관 추가 오류: $e');
      _setError('습관 추가 중 오류가 발생했습니다: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }
  
  // 습관 완료 상태를 토글하는 함수
  Future<bool> toggleHabitCompletion(String habitId) async {
    try {
      final habitIndex = _habits.indexWhere((habit) => habit.id == habitId);
      if (habitIndex == -1) {
        _setError('습관을 찾을 수 없습니다.');
        return false;
      }
      
      final habit = _habits[habitIndex];
      final newCompletedStatus = !habit.isCompletedToday;
      
      print('습관 완료 상태 변경 중: ${habit.name} -> ${newCompletedStatus ? '완료' : '미완료'}');
      
      final user = _auth.currentUser;
      if (user == null) {
        _setError('로그인이 필요합니다.');
        return false;
      }
      
      // 습관 객체 업데이트
      Habit updatedHabit = habit.copyWith(isCompletedToday: newCompletedStatus);
      
      if (newCompletedStatus) {
        // 완료 처리
        updatedHabit.markAsCompleted();
      }
      
      // Firebase에서 습관 상태 업데이트
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('habits')
          .doc(habitId)
          .update(updatedHabit.toMap());
      
      // 로컬 리스트에서도 업데이트
      _habits[habitIndex] = updatedHabit;
      
      print('습관 완료 상태 변경 완료');
      _clearError();
      _notifyListeners();
      
      return true;
      
    } catch (e) {
      print('습관 완료 상태 변경 오류: $e');
      _setError('습관 상태 변경 중 오류가 발생했습니다: $e');
      return false;
    }
  }
  
  // 습관을 삭제하는 함수
  Future<bool> deleteHabit(String habitId) async {
    try {
      final habit = _habits.firstWhere((habit) => habit.id == habitId);
      
      print('습관 삭제 중: ${habit.name}');
      
      final user = _auth.currentUser;
      if (user == null) {
        _setError('로그인이 필요합니다.');
        return false;
      }
      
      // Firebase에서 습관 삭제
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('habits')
          .doc(habitId)
          .delete();
      
      // 로컬 리스트에서도 제거
      _habits.removeWhere((habit) => habit.id == habitId);
      
      print('습관 삭제 완료');
      _clearError();
      _notifyListeners();
      
      return true;
      
    } catch (e) {
      print('습관 삭제 오류: $e');
      _setError('습관 삭제 중 오류가 발생했습니다: $e');
      return false;
    }
  }
  
  // 오늘 해야 하는 습관들만 가져오는 함수
  List<Habit> getTodayHabits() {
    return _habits.where((habit) => habit.shouldDoToday()).toList();
  }
  
  // 완료된 습관들만 가져오는 함수
  List<Habit> getCompletedHabits() {
    return _habits.where((habit) => habit.isCompletedToday).toList();
  }
  
  // 연속 달성 일수가 높은 순으로 정렬된 습관들
  List<Habit> getHabitsByStreak() {
    final sortedHabits = List<Habit>.from(_habits);
    sortedHabits.sort((a, b) => b.streak.compareTo(a.streak));
    return sortedHabits;
  }
  
  // === 내부에서 사용하는 도우미 함수들 ===
  
  void _setLoading(bool loading) {
    _isLoading = loading;
    _notifyListeners();
  }
  
  void _setError(String message) {
    _errorMessage = message;
    print('HabitProvider 오류: $message');
    _notifyListeners();
  }
  
  void _clearError() {
    _errorMessage = null;
    _notifyListeners();
  }
  
  void _notifyListeners() {
    try {
      notifyListeners();
    } catch (e) {
      print('notifyListeners 오류: $e');
    }
  }
}

