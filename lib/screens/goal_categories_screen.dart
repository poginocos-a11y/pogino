import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/goal_provider.dart';
import '../models/goal_model.dart';
import '../widgets/goal_category_card.dart';

/// 목표 카테고리 화면
/// 1년후, 5년후, 10년후, 인생목표 등 카테고리별로 목표를 관리하는 화면
class GoalCategoriesScreen extends StatefulWidget {
  const GoalCategoriesScreen({super.key});

  @override
  State<GoalCategoriesScreen> createState() => _GoalCategoriesScreenState();
}

class _GoalCategoriesScreenState extends State<GoalCategoriesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  final List<GoalCategory> _categories = [
    GoalCategory.yearly,
    GoalCategory.fiveYear,
    GoalCategory.tenYear,
    GoalCategory.lifetime,
    GoalCategory.custom,
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _categories.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('목표 카테고리'),
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: _categories.map((category) {
            return Tab(text: category.displayName);
          }).toList(),
        ),
      ),
      
      body: Consumer<GoalProvider>(
        builder: (context, goalProvider, child) {
          return TabBarView(
            controller: _tabController,
            children: _categories.map((category) {
              final categoryGoals = goalProvider.getGoalsByCategory(category);
              
              return Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 카테고리 설명
                    _buildCategoryDescription(category),
                    
                    const SizedBox(height: 20),
                    
                    // 목표 리스트
                    Expanded(
                      child: categoryGoals.isEmpty
                          ? _buildEmptyState(category)
                          : ListView.builder(
                              itemCount: categoryGoals.length,
                              itemBuilder: (context, index) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: GoalCategoryCard(
                                    goal: categoryGoals[index],
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              );
            }).toList(),
          );
        },
      ),
      
      // 새 목표 추가 버튼
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddGoalDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }

  /// 카테고리 설명 위젯
  Widget _buildCategoryDescription(GoalCategory category) {
    String description;
    IconData icon;
    Color color;
    
    switch (category) {
      case GoalCategory.yearly:
        description = '올해 안에 달성하고 싶은 목표들을 설정해보세요';
        icon = Icons.calendar_today;
        color = Colors.green;
        break;
      case GoalCategory.fiveYear:
        description = '5년 후의 모습을 그려보고 중장기 목표를 세워보세요';
        icon = Icons.trending_up;
        color = Colors.orange;
        break;
      case GoalCategory.tenYear:
        description = '10년 후 어떤 사람이 되고 싶은지 장기 비전을 세워보세요';
        icon = Icons.rocket_launch;
        color = Colors.purple;
        break;
      case GoalCategory.lifetime:
        description = '인생에서 꼭 이루고 싶은 궁극적인 목표들을 적어보세요';
        icon = Icons.star;
        color = Colors.red;
        break;
      case GoalCategory.custom:
        description = '원하는 기간을 직접 설정하여 나만의 목표를 만들어보세요';
        icon = Icons.tune;
        color = Colors.teal;
        break;
      default:
        description = '';
        icon = Icons.flag;
        color = Colors.blue;
    }
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: color,
            size: 32,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              description,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: color.withOpacity(0.8),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 빈 상태 위젯
  Widget _buildEmptyState(GoalCategory category) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.flag_outlined,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            '아직 ${category.displayName}이 없습니다',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '새로운 목표를 추가해보세요',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _showAddGoalDialog(),
            icon: const Icon(Icons.add),
            label: const Text('목표 추가하기'),
          ),
        ],
      ),
    );
  }

  /// 새 목표 추가 다이얼로그
  void _showAddGoalDialog() {
    final currentCategory = _categories[_tabController.index];
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${currentCategory.displayName} 추가'),
        content: const Text('새로운 목표를 추가하시겠습니까?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('취소'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // TODO: 목표 추가 화면으로 이동
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('목표 추가 기능은 메인 화면에서 이용해주세요')),
              );
            },
            child: const Text('추가'),
          ),
        ],
      ),
    );
  }
}


