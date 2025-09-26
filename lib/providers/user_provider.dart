// 사용자 정보를 관리하는 파일입니다
// HTML의 사용자 관련 데이터와 Firebase 인증을 처리합니다

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserProvider extends ChangeNotifier {
  // Firebase 인증과 데이터베이스 연결
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // 현재 로그인한 사용자 정보
  User? _currentUser;
  
  // 사용자 추가 정보 (이름, 프로필 등)
  String? _userName;
  String? _userEmail;
  String? _profileImageUrl;
  
  // 로딩 상태와 오류 메시지
  bool _isLoading = false;
  String? _errorMessage;
  
  // 외부에서 사용자 정보를 확인할 수 있게 해주는 getters
  User? get currentUser => _currentUser;
  String? get userName => _userName;
  String? get userEmail => _userEmail;
  String? get profileImageUrl => _profileImageUrl;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  
  // 로그인 상태 확인
  bool get isLoggedIn => _currentUser != null;
  
  // UserProvider 생성자 - 앱 시작할 때 현재 로그인 상태 확인
  UserProvider() {
    // Firebase 인증 상태 변화를 감지합니다
    _auth.authStateChanges().listen((User? user) {
      _currentUser = user;
      if (user != null) {
        _loadUserData();  // 로그인되어 있으면 사용자 데이터 불러오기
      } else {
        _clearUserData();  // 로그아웃되어 있으면 데이터 초기화
      }
      notifyListeners();
    });
  }
  
  // 이메일과 비밀번호로 회원가입하는 함수
  Future<bool> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      _setLoading(true);
      
      print('회원가입 시도: $email');
      
      // 입력값 검증
      if (email.trim().isEmpty || !email.contains('@')) {
        _setError('올바른 이메일 주소를 입력해주세요.');
        return false;
      }
      
      if (password.length < 6) {
        _setError('비밀번호는 최소 6자 이상이어야 합니다.');
        return false;
      }
      
      if (name.trim().isEmpty) {
        _setError('이름을 입력해주세요.');
        return false;
      }
      
      // Firebase에 회원가입
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      
      // 사용자 추가 정보를 Firestore에 저장
      await _firestore.collection('users').doc(userCredential.user!.uid).set({
        'name': name.trim(),
        'email': email.trim(),
        'createdAt': DateTime.now().millisecondsSinceEpoch,
        'profileImageUrl': null,
      });
      
      print('회원가입 성공: ${userCredential.user!.uid}');
      _clearError();
      
      return true;
      
    } catch (e) {
      print('회원가입 오류: $e');
      
      // Firebase 오류 메시지를 사용자 친화적으로 변환
      String errorMessage = '회원가입 중 오류가 발생했습니다.';
      
      if (e.toString().contains('email-already-in-use')) {
        errorMessage = '이미 사용중인 이메일 주소입니다.';
      } else if (e.toString().contains('weak-password')) {
        errorMessage = '비밀번호가 너무 약합니다.';
      } else if (e.toString().contains('invalid-email')) {
        errorMessage = '올바르지 않은 이메일 형식입니다.';
      }
      
      _setError(errorMessage);
      return false;
      
    } finally {
      _setLoading(false);
    }
  }
  
  // 이메일과 비밀번호로 로그인하는 함수
  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    try {
      _setLoading(true);
      
      print('로그인 시도: $email');
      
      // 입력값 검증
      if (email.trim().isEmpty || !email.contains('@')) {
        _setError('올바른 이메일 주소를 입력해주세요.');
        return false;
      }
      
      if (password.isEmpty) {
        _setError('비밀번호를 입력해주세요.');
        return false;
      }
      
      // Firebase에 로그인
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      
      print('로그인 성공: ${userCredential.user!.uid}');
      _clearError();
      
      return true;
      
    } catch (e) {
      print('로그인 오류: $e');
      
      // Firebase 오류 메시지를 사용자 친화적으로 변환
      String errorMessage = '로그인 중 오류가 발생했습니다.';
      
      if (e.toString().contains('user-not-found')) {
        errorMessage = '등록되지 않은 이메일 주소입니다.';
      } else if (e.toString().contains('wrong-password')) {
        errorMessage = '비밀번호가 틀렸습니다.';
      } else if (e.toString().contains('invalid-email')) {
        errorMessage = '올바르지 않은 이메일 형식입니다.';
      } else if (e.toString().contains('too-many-requests')) {
        errorMessage = '너무 많은 로그인 시도가 있었습니다. 잠시 후 다시 시도해주세요.';
      }
      
      _setError(errorMessage);
      return false;
      
    } finally {
      _setLoading(false);
    }
  }
  
  // 익명 로그인하는 함수 (앱을 체험해보고 싶은 사용자용)
  Future<bool> signInAnonymously() async {
    try {
      _setLoading(true);
      
      print('익명 로그인 시도');
      
      final userCredential = await _auth.signInAnonymously();
      
      // 익명 사용자 정보 저장
      await _firestore.collection('users').doc(userCredential.user!.uid).set({
        'name': '익명 사용자',
        'email': null,
        'isAnonymous': true,
        'createdAt': DateTime.now().millisecondsSinceEpoch,
        'profileImageUrl': null,
      });
      
      print('익명 로그인 성공: ${userCredential.user!.uid}');
      _clearError();
      
      return true;
      
    } catch (e) {
      print('익명 로그인 오류: $e');
      _setError('익명 로그인 중 오류가 발생했습니다: $e');
      return false;
      
    } finally {
      _setLoading(false);
    }
  }
  
  // 로그아웃하는 함수
  Future<bool> signOut() async {
    try {
      _setLoading(true);
      
      print('로그아웃 시도');
      
      await _auth.signOut();
      
      print('로그아웃 성공');
      _clearError();
      
      return true;
      
    } catch (e) {
      print('로그아웃 오류: $e');
      _setError('로그아웃 중 오류가 발생했습니다: $e');
      return false;
      
    } finally {
      _setLoading(false);
    }
  }
  
  // 사용자 추가 정보를 Firestore에서 불러오는 함수
  Future<void> _loadUserData() async {
    try {
      if (_currentUser == null) return;
      
      print('사용자 데이터 불러오는 중: ${_currentUser!.uid}');
      
      final doc = await _firestore
          .collection('users')
          .doc(_currentUser!.uid)
          .get();
      
      if (doc.exists) {
        final data = doc.data()!;
        _userName = data['name'];
        _userEmail = data['email'];
        _profileImageUrl = data['profileImageUrl'];
        
        print('사용자 데이터 불러오기 완료: $_userName');
      } else {
        print('사용자 문서가 존재하지 않습니다.');
        // 문서가 없으면 기본 정보로 생성
        await _createUserDocument();
      }
      
    } catch (e) {
      print('사용자 데이터 불러오기 오류: $e');
    }
  }
  
  // 사용자 문서가 없을 때 기본 정보로 생성하는 함수
  Future<void> _createUserDocument() async {
    try {
      if (_currentUser == null) return;
      
      await _firestore.collection('users').doc(_currentUser!.uid).set({
        'name': _currentUser!.displayName ?? '사용자',
        'email': _currentUser!.email,
        'createdAt': DateTime.now().millisecondsSinceEpoch,
        'profileImageUrl': _currentUser!.photoURL,
      });
      
      // 생성한 정보를 로컬 변수에도 저장
      _userName = _currentUser!.displayName ?? '사용자';
      _userEmail = _currentUser!.email;
      _profileImageUrl = _currentUser!.photoURL;
      
      print('사용자 문서 생성 완료');
      
    } catch (e) {
      print('사용자 문서 생성 오류: $e');
    }
  }
  
  // 사용자 정보를 초기화하는 함수
  void _clearUserData() {
    _userName = null;
    _userEmail = null;
    _profileImageUrl = null;
    print('사용자 데이터 초기화 완료');
  }
  
  // 사용자 이름을 업데이트하는 함수
  Future<bool> updateUserName(String newName) async {
    try {
      if (_currentUser == null) return false;
      
      _setLoading(true);
      
      await _firestore
          .collection('users')
          .doc(_currentUser!.uid)
          .update({'name': newName.trim()});
      
      _userName = newName.trim();
      _clearError();
      
      print('사용자 이름 업데이트 완료: $newName');
      
      return true;
      
    } catch (e) {
      print('사용자 이름 업데이트 오류: $e');
      _setError('이름 업데이트 중 오류가 발생했습니다: $e');
      return false;
      
    } finally {
      _setLoading(false);
    }
  }
  
  // === 내부에서 사용하는 도우미 함수들 ===
  
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
  
  void _setError(String message) {
    _errorMessage = message;
    print('UserProvider 오류: $message');
    notifyListeners();
  }
  
  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}