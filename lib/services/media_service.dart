// 미디어 서비스입니다
// 사진 촬영, 음성 녹음 등의 기능을 쉽게 사용할 수 있게 해주는 서비스입니다

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';

class MediaService {
  // 이미지 선택을 위한 ImagePicker
  final ImagePicker _imagePicker = ImagePicker();
  
  // 음성 녹음을 위한 Record
  final Record _record = Record();
  
  // 오디오 재생을 위한 AudioPlayer
  final AudioPlayer _audioPlayer = AudioPlayer();
  
  // 현재 녹음 중인지 확인하는 변수
  bool _isRecording = false;
  
  // 현재 녹음 중인지 확인할 수 있게 해주는 getter
  bool get isRecording => _isRecording;
  
  // === 사진 관련 기능들 ===
  
  /// 갤러리에서 사진을 선택하는 함수
  /// 사용하기 쉽게 만든 함수입니다
  Future<String?> pickImageFromGallery() async {
    try {
      print('갤러리에서 사진 선택 시작');
      
      // 갤러리에서 이미지 선택
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,  // 갤러리에서 선택
        maxWidth: 1024,              // 최대 너비 (용량 줄이기)
        maxHeight: 1024,             // 최대 높이 (용량 줄이기)
        imageQuality: 80,            // 이미지 품질 (80% - 용량과 품질의 균형)
      );
      
      if (image != null) {
        print('사진 선택 성공: ${image.path}');
        return image.path;  // 선택된 이미지의 경로 반환
      } else {
        print('사진 선택이 취소되었습니다');
        return null;
      }
      
    } catch (e) {
      print('갤러리에서 사진 선택 오류: $e');
      return null;
    }
  }
  
  /// 카메라로 사진을 촬영하는 함수
  /// 카메라 권한이 필요합니다
  Future<String?> takePictureWithCamera() async {
    try {
      print('카메라 권한 확인 중');
      
      // 카메라 권한 확인 및 요청
      final cameraPermission = await Permission.camera.request();
      
      if (cameraPermission != PermissionStatus.granted) {
        print('카메라 권한이 거부되었습니다');
        return null;
      }
      
      print('카메라로 사진 촬영 시작');
      
      // 카메라로 사진 촬영
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,   // 카메라 사용
        maxWidth: 1024,              // 최대 너비
        maxHeight: 1024,             // 최대 높이
        imageQuality: 80,            // 이미지 품질
      );
      
      if (image != null) {
        print('사진 촬영 성공: ${image.path}');
        return image.path;
      } else {
        print('사진 촬영이 취소되었습니다');
        return null;
      }
      
    } catch (e) {
      print('카메라로 사진 촬영 오류: $e');
      return null;
    }
  }
  
  /// 사용자에게 사진 선택 방법을 물어보는 다이얼로그를 보여주는 함수
  /// 갤러리 또는 카메라 중에서 선택할 수 있습니다
  Future<String?> showImagePickerDialog(BuildContext context) async {
    // 어떤 방법으로 사진을 가져올지 선택하는 다이얼로그
    final result = await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('사진 추가'),
          content: Text('사진을 어떻게 추가하시겠어요?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop('cancel'),
              child: Text('취소'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop('gallery'),
              child: Text('갤러리'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop('camera'),
              child: Text('카메라'),
            ),
          ],
        );
      },
    );
    
    // 사용자의 선택에 따라 해당 함수 실행
    switch (result) {
      case 'gallery':
        return await pickImageFromGallery();
      case 'camera':
        return await takePictureWithCamera();
      default:
        return null;  // 취소하거나 다른 값이면 null 반환
    }
  }
  
  // === 음성 관련 기능들 ===
  
  /// 음성 녹음을 시작하는 함수
  /// 마이크 권한이 필요합니다
  Future<bool> startRecording() async {
    try {
      print('마이크 권한 확인 중');
      
      // 마이크 권한 확인 및 요청
      final microphonePermission = await Permission.microphone.request();
      
      if (microphonePermission != PermissionStatus.granted) {
        print('마이크 권한이 거부되었습니다');
        return false;
      }
      
      // 이미 녹음 중이면 시작하지 않음
      if (_isRecording) {
        print('이미 녹음 중입니다');
        return false;
      }
      
      print('음성 녹음 시작');
      
      // 녹음 파일을 저장할 경로 생성
      final directory = await getApplicationDocumentsDirectory();
      final fileName = 'recording_${DateTime.now().millisecondsSinceEpoch}.m4a';
      final filePath = '${directory.path}/$fileName';
      
      // 녹음 시작
      await _record.start(
        path: filePath,
        encoder: AudioEncoder.aacLc,  // AAC 형식으로 녹음 (호환성 좋음)
        bitRate: 128000,             // 비트레이트 (음질과 용량의 균형)
        samplingRate: 44100,         // 샘플링 레이트 (CD 음질)
      );
      
      _isRecording = true;
      print('음성 녹음 시작됨: $filePath');
      return true;
      
    } catch (e) {
      print('음성 녹음 시작 오류: $e');
      return false;
    }
  }
  
  /// 음성 녹음을 중지하고 파일 경로를 반환하는 함수
  Future<String?> stopRecording() async {
    try {
      if (!_isRecording) {
        print('녹음 중이 아닙니다');
        return null;
      }
      
      print('음성 녹음 중지');
      
      // 녹음 중지
      final filePath = await _record.stop();
      _isRecording = false;
      
      if (filePath != null) {
        print('음성 녹음 완료: $filePath');
        return filePath;
      } else {
        print('녹음 파일 저장 실패');
        return null;
      }
      
    } catch (e) {
      print('음성 녹음 중지 오류: $e');
      _isRecording = false;  // 오류가 나도 녹음 상태는 리셋
      return null;
    }
  }
  
  /// 오디오 파일을 재생하는 함수
  Future<bool> playAudio(String filePath) async {
    try {
      print('오디오 재생 시작: $filePath');
      
      // 파일이 존재하는지 확인
      final file = File(filePath);
      if (!file.existsSync()) {
        print('오디오 파일이 존재하지 않습니다: $filePath');
        return false;
      }
      
      // 오디오 재생
      await _audioPlayer.play(DeviceFileSource(filePath));
      print('오디오 재생 시작됨');
      return true;
      
    } catch (e) {
      print('오디오 재생 오류: $e');
      return false;
    }
  }
  
  /// 오디오 재생을 중지하는 함수
  Future<void> stopAudio() async {
    try {
      await _audioPlayer.stop();
      print('오디오 재생 중지됨');
    } catch (e) {
      print('오디오 재생 중지 오류: $e');
    }
  }
  
  /// 오디오 재생을 일시정지하는 함수
  Future<void> pauseAudio() async {
    try {
      await _audioPlayer.pause();
      print('오디오 재생 일시정지됨');
    } catch (e) {
      print('오디오 재생 일시정지 오류: $e');
    }
  }
  
  /// 오디오 재생을 재개하는 함수
  Future<void> resumeAudio() async {
    try {
      await _audioPlayer.resume();
      print('오디오 재생 재개됨');
    } catch (e) {
      print('오디오 재생 재개 오류: $e');
    }
  }
  
  /// 현재 오디오가 재생 중인지 확인하는 함수
  bool get isPlaying {
    return _audioPlayer.state == PlayerState.playing;
  }
  
  /// 현재 오디오가 일시정지 중인지 확인하는 함수
  bool get isPaused {
    return _audioPlayer.state == PlayerState.paused;
  }
  
  // === 파일 관리 기능들 ===
  
  /// 파일 크기를 사람이 읽기 쉬운 형태로 변환하는 함수
  /// 예: 1024 → "1.0 KB"
  String getFileSize(String filePath) {
    try {
      final file = File(filePath);
      if (!file.existsSync()) {
        return '파일 없음';
      }
      
      final bytes = file.lengthSync();
      
      if (bytes < 1024) {
        return '$bytes B';
      } else if (bytes < 1024 * 1024) {
        return '${(bytes / 1024).toStringAsFixed(1)} KB';
      } else {
        return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
      }
      
    } catch (e) {
      print('파일 크기 확인 오류: $e');
      return '알 수 없음';
    }
  }
  
  /// 오디오 파일의 재생 시간을 확인하는 함수 (대략적)
  Future<String> getAudioDuration(String filePath) async {
    try {
      // 실제로는 오디오 라이브러리를 사용해서 정확한 길이를 구할 수 있지만,
      // 여기서는 간단하게 파일 크기를 기반으로 추정합니다
      final file = File(filePath);
      if (!file.existsSync()) {
        return '0초';
      }
      
      final bytes = file.lengthSync();
      // 대략적인 계산: AAC 128kbps 기준
      final seconds = (bytes / 16000).round();  // 128kbps = 16KB/s
      
      if (seconds < 60) {
        return '${seconds}초';
      } else {
        final minutes = seconds ~/ 60;
        final remainingSeconds = seconds % 60;
        return '${minutes}분 ${remainingSeconds}초';
      }
      
    } catch (e) {
      print('오디오 길이 확인 오류: $e');
      return '알 수 없음';
    }
  }
  
  /// 파일을 삭제하는 함수
  Future<bool> deleteFile(String filePath) async {
    try {
      final file = File(filePath);
      if (file.existsSync()) {
        await file.delete();
        print('파일 삭제 완료: $filePath');
        return true;
      } else {
        print('삭제할 파일이 존재하지 않습니다: $filePath');
        return false;
      }
    } catch (e) {
      print('파일 삭제 오류: $e');
      return false;
    }
  }
  
  // === 메모리 정리 ===
  
  /// MediaService 사용이 끝났을 때 호출하는 정리 함수
  /// 메모리 누수를 방지합니다
  void dispose() {
    try {
      _record.dispose();
      _audioPlayer.dispose();
      print('MediaService 정리 완료');
    } catch (e) {
      print('MediaService 정리 오류: $e');
    }
  }
}

// 미디어 관련 예외 처리를 위한 클래스
class MediaException implements Exception {
  final String message;
  final String? details;
  
  MediaException(this.message, [this.details]);
  
  @override
  String toString() {
    return details != null 
        ? 'MediaException: $message ($details)' 
        : 'MediaException: $message';
  }
}

// 미디어 파일 정보를 담는 클래스
class MediaFileInfo {
  final String path;        // 파일 경로
  final String name;        // 파일 이름
  final String size;        // 파일 크기 (예: "1.2 MB")
  final DateTime created;   // 생성 시간
  final String? duration;   // 재생 시간 (오디오 파일인 경우)
  
  MediaFileInfo({
    required this.path,
    required this.name,
    required this.size,
    required this.created,
    this.duration,
  });
  
  // 이미지 파일인지 확인하는 함수
  bool get isImage {
    final extension = path.toLowerCase();
    return extension.endsWith('.jpg') || 
           extension.endsWith('.jpeg') || 
           extension.endsWith('.png') ||
           extension.endsWith('.gif');
  }
  
  // 오디오 파일인지 확인하는 함수
  bool get isAudio {
    final extension = path.toLowerCase();
    return extension.endsWith('.m4a') || 
           extension.endsWith('.mp3') || 
           extension.endsWith('.wav') ||
           extension.endsWith('.aac');
  }
}

