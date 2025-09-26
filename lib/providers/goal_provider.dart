// 목표 데이터를 관리하는 파일입니다
// HTML의 goals 배열과 addGoal(), toggleGoal() 함수들과 같은 역할을 합니다

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/goal.dart';

class GoalProvider extends ChangeNotifier {
  // 현재 사용자의 모든 목표들을 담는 리스트
  // HTML의 let goals = [] 배열과 같은 역할
  List<Goal> _goals = [];
  
  // 데이터베이스 연결 (Firebase Firestore)
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  // 현재 데이터를 불러오는 중인지 확인하는 변수
  bool _isLoading = false;
  
  // 오류 메시지를 담는 변수
  String? _errorMessage;
  
  // 외부에서 목표 리스트를 볼 수 있게 해주는 getter
  List<Goal> get goals => _goals;
  
  // 로딩 상태를 확인할 수 있게 해주는 getter
  bool get isLoading => _isLoading;
  
  // 오류 메시지를 확인할 수 있게 해주는 getter
  String? get errorMessage => _errorMessage;
  
  // 완료된 목표 개수를 계산하는 getter
  // HTML의 updateStats() 함수에서 계산하던 것과 같음
  int get completedGoalsCount {
    return _goals.where((goal) => goal.isCompleted).length;
  }
  
  // 진행중인 목표 개수를 계산하는 getter
  int get activeGoalsCount {
    return _goals.where((goal) => !goal.isCompleted).length;
  }
  
  // 전체 목표 개수를 계산하는 getter
  int get totalGoalsCount => _goals.length;
  
  // GoalProvider 생성자 - 시작할 때 목표들을 불러옵니다
  GoalProvider() {
    loadGoals();
  }
  
  // Firebase에서 목표들을 불러오는 함수
  // HTML의 localStorage에서 데이터를 불러오는 것과 비슷하지만 클라우드에서 가져옴
  Future<void> loadGoals() async {
    try {
      _setLoading(true);  // 로딩 시작
      
      // 현재 로그인한 사용자 확인
      final user = _auth.currentUser;
      if (user == null) {
        print('로그인하지 않은 사용자입니다. 로컬 목표만 표시합니다.');
        _setLoading(false);
        return;
      }
      
      print('Firebase에서 목표 데이터를 불러오는 중...');
      
      // 사용자의 목표 컬렉션에서 데이터 가져오기
      final snapshot = await _firestore
          .collection('users')           // users 컬렉션
          .doc(user.uid)                // 현재 사용자 문서
          .collection('goals')          // 목표 하위 컬렉션
          .orderBy('createdAt', descending: true)  // 최신순 정렬
          .get();
      
      // 가져온 데이터를 Goal 객체로 변환
      _goals = snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;  // 문서 ID를 목표 ID로 사용
        return Goal.fromMap(data);
      }).toList();
      
      print('목표 ${_goals.length}개를 성공적으로 불러왔습니다.');
      _clearError();  // 오류 메시지 제거
      
    } catch (e) {
      print('목표 불러오기 오류: $e');
      _setError('목표를 불러오는 중 오류가 발생했습니다: $e');
    } finally {
      _setLoading(false);  // 로딩 종료
    }
  }
  
  // 새로운 목표를 추가하는 함수
  // HTML의 addGoal() 함수와 같은 역할
  Future<bool> addGoal({
    required String title,           // 목표 제목 (필수)
    required String description,     // 목표 설명 (필수)
    required String category,        // 목표 분류 (필수)
    DateTime? targetDate,           // 목표 완성 예정일 (선택)
    String? imageUrl,               // 목표 관련 사진 (선택)
    String? imageName,              // 사진 파일 이름 (선택)
    String? audioUrl,               // 목표 관련 음성 (선택)
    int? audioDuration,             // 음성 길이 (선택)
  }) async {
    try {
      _setLoading(true);
      
      // 입력값 검증 (필수 항목 확인)
      if (title.trim().isEmpty) {
        _setError('목표 제목을 입력해주세요.');
        return false;
      }
      
      if (description.trim().isEmpty) {
        _setError('목표 설명을 입력해주세요.');
        return false;
      }
      
      // 현재 로그인한 사용자 확인
      final user = _auth.currentUser;
      if (user == null) {
        _setError('로그인이 필요합니다.');
        return false;
      }
      
      print('새로운 목표를 추가하는 중: $title');
      
      // 새로운 목표 객체 생성
      final newGoal = Goal(
        id: '',  // Firebase에서 자동으로 생성될 예정
        title: title.trim(),
        description: description.trim(),
        category: category,
        targetDate: targetDate,
        createdAt: DateTime.now(),
        imageUrl: imageUrl,
        imageName: imageName,
        audioUrl: audioUrl,
        audioDuration: audioDuration,
      );
      
      // Firebase에 목표 저장
      final docRef = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('goals')
          .add(newGoal.toMap());
      
      // 생성된 ID로 목표 객체 업데이트
      final goalWithId = newGoal.copyWith(id: docRef.id);
      
      // 로컬 리스트에도 추가 (화면에 즉시 표시하기 위해)
      _goals.insert(0, goalWithId);  // 맨 앞에 추가 (최신 목표가 위에 표시)
      
      print('목표 추가 완료: ${goalWithId.id}');
      _clearError();
      _notifyListeners();  // 화면 업데이트
      
      return true;  // 성공
      
    } catch (e) {
      print('목표 추가 오류: $e');
      _setError('목표 추가 중 오류가 발생했습니다: $e');
      return false;  // 실패
    } finally {
      _setLoading(false);
    }
  }
  
  // 목표의 완성 상태를 변경하는 함수
  // HTML의 toggleGoal() 함수와 같은 역할
  Future<bool> toggleGoal(String goalId) async {
    try {
      // 해당 목표 찾기
      final goalIndex = _goals.indexWhere((goal) => goal.id == goalId);
      if (goalIndex == -1) {
        _setError('목표를 찾을 수 없습니다.');
        return false;
      }
      
      final goal = _goals[goalIndex];
      final newCompletedStatus = !goal.isCompleted;  // 현재 상태의 반대로 변경
      
      print('목표 상태 변경 중: ${goal.title} -> ${newCompletedStatus ? '완료' : '진행중'}');
      
      // 현재 로그인한 사용자 확인
      final user = _auth.currentUser;
      if (user == null) {
        _setError('로그인이 필요합니다.');
        return false;
      }
      
      // Firebase에서 목표 상태 업데이트
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('goals')
          .doc(goalId)
          .update({'isCompleted': newCompletedStatus});
      
      // 로컬 리스트에서도 업데이트
      _goals[goalIndex] = goal.copyWith(isCompleted: newCompletedStatus);
      
      print('목표 상태 변경 완료');
      _clearError();
      _notifyListeners();  // 화면 업데이트
      
      return true;
      
    } catch (e) {
      print('목표 상태 변경 오류: $e');
      _setError('목표 상태 변경 중 오류가 발생했습니다: $e');
      return false;
    }
  }
  
  // 목표를 삭제하는 함수
  Future<bool> deleteGoal(String goalId) async {
    try {
      // 해당 목표 찾기
      final goal = _goals.firstWhere((goal) => goal.id == goalId);
      
      print('목표 삭제 중: ${goal.title}');
      
      // 현재 로그인한 사용자 확인
      final user = _auth.currentUser;
      if (user == null) {
        _setError('로그인이 필요합니다.');
        return false;
      }
      
      // Firebase에서 목표 삭제
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('goals')
          .doc(goalId)
          .delete();
      
      // 로컬 리스트에서도 제거
      _goals.removeWhere((goal) => goal.id == goalId);
      
      print('목표 삭제 완료');
      _clearError();
      _notifyListeners();  // 화면 업데이트
      
      return true;
      
    } catch (e) {
      print('목표 삭제 오류: $e');
      _setError('목표 삭제 중 오류가 발생했습니다: $e');
      return false;
    }
  }
  
  // 특정 분류의 목표들만 가져오는 함수
  List<Goal> getGoalsByCategory(String category) {
    return _goals.where((goal) => goal.category == category).toList();
  }
  
  // 완료된 목표들만 가져오는 함수
  List<Goal> getCompletedGoals() {
    return _goals.where((goal) => goal.isCompleted).toList();
  }
  
  // 진행중인 목표들만 가져오는 함수
  List<Goal> getActiveGoals() {
    return _goals.where((goal) => !goal.isCompleted).toList();
  }
  
  // === 내부에서 사용하는 도우미 함수들 ===
  
  // 로딩 상태를 설정하는 함수
  void _setLoading(bool loading) {
    _isLoading = loading;
    _notifyListeners();
  }
  
  // 오류 메시지를 설정하는 함수
  void _setError(String message) {
    _errorMessage = message;
    print('GoalProvider 오류: $message');
    _notifyListeners();
  }
  
  // 오류 메시지를 제거하는 함수
  void _clearError() {
    _errorMessage = null;
    _notifyListeners();
  }
  
  // 화면에 변화를 알리는 함수 (오류가 발생하지 않도록 안전하게 처리)
  void _notifyListeners() {
    try {
      notifyListeners();
    } catch (e) {
      print('notifyListeners 오류: $e');
    }
  }
}