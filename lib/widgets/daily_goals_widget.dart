// 일일 목표를 표시하는 위젯입니다
// 현재는 간단한 플레이스홀더로, 나중에 확장할 예정입니다

import 'package:flutter/material.dart';

class DailyGoalsWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20),
      child: Text(
        '일일 목표 위젯 - 나중에 구현 예정',
        style: TextStyle(
          fontSize: 16,
          color: Colors.grey,
        ),
      ),
    );
  }
}