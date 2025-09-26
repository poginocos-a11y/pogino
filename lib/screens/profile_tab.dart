// 프로필 탭 화면입니다
// HTML의 프로필 페이지를 Flutter로 변환한 것입니다

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';
import '../providers/user_provider.dart';
import '../providers/goal_provider.dart';

class ProfileTab extends StatefulWidget {
  @override
  _ProfileTabState createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  
  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final userProvider = Provider.of<UserProvider>(context);
    final goalProvider = Provider.of<GoalProvider>(context);
    
    return SingleChildScrollView(
      physics: BouncingScrollPhysics(),
      padding: EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          
          // 제목
          Text(
            '◯ 나의 프로필',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: themeProvider.textColor,
            ),
          ),
          
          SizedBox(height: 30),
          
          // === 사용자 정보 섹션 ===
          _buildUserInfoSection(themeProvider, userProvider),
          
          SizedBox(height: 24),
          
          // === 성취 통계 섹션 ===
          _buildStatsSection(themeProvider, goalProvider),
          
          SizedBox(height: 24),
          
          // === 테마 설정 섹션 ===
          _buildThemeSection(themeProvider),
          
          SizedBox(height: 24),
          
          // === 로그인/로그아웃 섹션 ===
          _buildAuthSection(themeProvider, userProvider),
          
          SizedBox(height: 100),  // 하단 여백
        ],
      ),
    );
  }
  
  // 사용자 정보 섹션을 만드는 함수
  Widget _buildUserInfoSection(ThemeProvider themeProvider, UserProvider userProvider) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24),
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
          // 프로필 이미지 (원형)
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: themeProvider.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(40),
              border: Border.all(
                color: themeProvider.primaryColor,
                width: 3,
              ),
            ),
            child: Icon(
              Icons.person,
              size: 40,
              color: themeProvider.primaryColor,
            ),
          ),
          
          SizedBox(height: 16),
          
          // 사용자 이름
          Text(
            userProvider.userName ?? '익명 사용자',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: themeProvider.textColor,
            ),
          ),
          
          SizedBox(height: 8),
          
          // 이메일 (있을 경우)
          if (userProvider.userEmail != null)
            Text(
              userProvider.userEmail!,
              style: TextStyle(
                fontSize: 14,
                color: themeProvider.secondaryTextColor,
              ),
            ),
          
          SizedBox(height: 8),
          
          // 로그인 상태
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: userProvider.isLoggedIn 
                  ? themeProvider.successColor.withOpacity(0.1)
                  : themeProvider.warningColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              userProvider.isLoggedIn ? '로그인됨' : '게스트 모드',
              style: TextStyle(
                fontSize: 12,
                color: userProvider.isLoggedIn 
                    ? themeProvider.successColor 
                    : themeProvider.warningColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  // 성취 통계 섹션을 만드는 함수
  Widget _buildStatsSection(ThemeProvider themeProvider, GoalProvider goalProvider) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '📊 성취 현황',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: themeProvider.textColor,
            ),
          ),
          
          SizedBox(height: 20),
          
          // 통계 그리드
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatCard(
                '전체 목표',
                goalProvider.totalGoalsCount.toString(),
                themeProvider.textColor,
                themeProvider,
              ),
              _buildStatCard(
                '완료된 목표',
                goalProvider.completedGoalsCount.toString(),
                themeProvider.successColor,
                themeProvider,
              ),
              _buildStatCard(
                '진행중',
                goalProvider.activeGoalsCount.toString(),
                themeProvider.primaryColor,
                themeProvider,
              ),
            ],
          ),
          
          SizedBox(height: 20),
          
          // 성공률 표시
          if (goalProvider.totalGoalsCount > 0) ...[
            Text(
              '성공률',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: themeProvider.textColor,
              ),
            ),
            SizedBox(height: 8),
            LinearProgressIndicator(
              value: goalProvider.completedGoalsCount / goalProvider.totalGoalsCount,
              backgroundColor: themeProvider.borderColor,
              valueColor: AlwaysStoppedAnimation<Color>(themeProvider.successColor),
            ),
            SizedBox(height: 8),
            Text(
              '${(goalProvider.completedGoalsCount / goalProvider.totalGoalsCount * 100).toStringAsFixed(1)}%',
              style: TextStyle(
                fontSize: 14,
                color: themeProvider.successColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
  
  // 개별 통계 카드를 만드는 함수
  Widget _buildStatCard(String title, String value, Color color, ThemeProvider themeProvider) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: themeProvider.backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: themeProvider.borderColor),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: themeProvider.secondaryTextColor,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
  
  // 테마 설정 섹션을 만드는 함수 (HTML의 다크/라이트 모드 토글과 같음)
  Widget _buildThemeSection(ThemeProvider themeProvider) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '🎨 테마 설정',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: themeProvider.textColor,
            ),
          ),
          
          SizedBox(height: 16),
          
          Row(
            children: [
              // 다크 모드 카드
              Expanded(
                child: GestureDetector(
                  onTap: () => themeProvider.setTheme(true),
                  child: Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: themeProvider.isDarkMode 
                          ? themeProvider.primaryColor.withOpacity(0.1)
                          : themeProvider.backgroundColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: themeProvider.isDarkMode 
                            ? themeProvider.primaryColor 
                            : themeProvider.borderColor,
                        width: themeProvider.isDarkMode ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '●',
                          style: TextStyle(
                            fontSize: 24,
                            color: themeProvider.isDarkMode 
                                ? themeProvider.primaryColor 
                                : themeProvider.secondaryTextColor,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          '다크 모드',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: themeProvider.isDarkMode ? FontWeight.w600 : FontWeight.normal,
                            color: themeProvider.isDarkMode 
                                ? themeProvider.primaryColor 
                                : themeProvider.textColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              
              SizedBox(width: 12),
              
              // 라이트 모드 카드
              Expanded(
                child: GestureDetector(
                  onTap: () => themeProvider.setTheme(false),
                  child: Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: !themeProvider.isDarkMode 
                          ? themeProvider.primaryColor.withOpacity(0.1)
                          : themeProvider.backgroundColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: !themeProvider.isDarkMode 
                            ? themeProvider.primaryColor 
                            : themeProvider.borderColor,
                        width: !themeProvider.isDarkMode ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '○',
                          style: TextStyle(
                            fontSize: 24,
                            color: !themeProvider.isDarkMode 
                                ? themeProvider.primaryColor 
                                : themeProvider.secondaryTextColor,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          '라이트 모드',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: !themeProvider.isDarkMode ? FontWeight.w600 : FontWeight.normal,
                            color: !themeProvider.isDarkMode 
                                ? themeProvider.primaryColor 
                                : themeProvider.textColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  // 로그인/로그아웃 섹션을 만드는 함수
  Widget _buildAuthSection(ThemeProvider themeProvider, UserProvider userProvider) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '🔐 계정 관리',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: themeProvider.textColor,
            ),
          ),
          
          SizedBox(height: 16),
          
          if (userProvider.isLoggedIn) ...[
            // 로그인된 상태: 로그아웃 버튼
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: userProvider.isLoading ? null : () => _handleSignOut(userProvider),
                style: ElevatedButton.styleFrom(
                  backgroundColor: themeProvider.errorColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: EdgeInsets.symmetric(vertical: 16),
                ),
                child: userProvider.isLoading
                    ? SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        '로그아웃',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ] else ...[
            // 로그인되지 않은 상태: 로그인 안내
            Text(
              '로그인하면 클라우드에 데이터를 저장하고\n여러 기기에서 동기화할 수 있습니다.',
              style: TextStyle(
                fontSize: 14,
                color: themeProvider.secondaryTextColor,
                height: 1.4,
              ),
            ),
            SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _showLoginDialog(themeProvider, userProvider),
                style: ElevatedButton.styleFrom(
                  backgroundColor: themeProvider.primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  '로그인 / 회원가입',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
  
  // 로그아웃을 처리하는 함수
  void _handleSignOut(UserProvider userProvider) async {
    final success = await userProvider.signOut();
    
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('로그아웃되었습니다.'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(userProvider.errorMessage ?? '로그아웃 중 오류가 발생했습니다.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
  
  // 로그인 다이얼로그를 보여주는 함수
  void _showLoginDialog(ThemeProvider themeProvider, UserProvider userProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: themeProvider.cardColor,
        title: Text(
          '로그인',
          style: TextStyle(color: themeProvider.textColor),
        ),
        content: Text(
          '로그인 기능은 곧 추가됩니다!\n\n현재는 익명 모드로 앱을 체험할 수 있습니다.',
          style: TextStyle(color: themeProvider.secondaryTextColor),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              '확인',
              style: TextStyle(color: themeProvider.primaryColor),
            ),
          ),
        ],
      ),
    );
  }
}

