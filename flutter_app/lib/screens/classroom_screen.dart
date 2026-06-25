import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/classroom_provider.dart';
import '../widgets/seat_widget.dart';
import '../widgets/top_badge.dart';
import '../utils/color_scheme.dart';
import '../config.dart';

class ClassroomScreen extends StatefulWidget {
  const ClassroomScreen({Key? key}) : super(key: key);

  @override
  State<ClassroomScreen> createState() => _ClassroomScreenState();
}

class _ClassroomScreenState extends State<ClassroomScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ClassroomProvider>().fetchActiveClassroom();
    });
  }

  Future<void> _handleJoin() async {
    final authProvider = context.read<AuthProvider>();
    final classroomProvider = context.read<ClassroomProvider>();

    if (authProvider.student == null) return;

    final success = await classroomProvider.joinClassroom(authProvider.student!.id);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('成功加入教室！'),
          backgroundColor: AppColors.success,
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(classroomProvider.error ?? '加入教室失败'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  Future<void> _handleLeave() async {
    final authProvider = context.read<AuthProvider>();
    final classroomProvider = context.read<ClassroomProvider>();

    if (authProvider.student == null) return;

    final success = await classroomProvider.leaveClassroom(authProvider.student!.id);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('已离开教室'),
          backgroundColor: AppColors.info,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext buildContext) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.primaryGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // 顶部栏
              _buildHeader(),

              // Top3 展示
              _buildTop3(),

              // 座位网格
              Expanded(child: _buildSeatsGrid()),

              // 底部操作栏
              _buildFooter(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Consumer<ClassroomProvider>(
      builder: (context, provider, child) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // 所有班级按钮
              TextButton.icon(
                onPressed: () => Navigator.pushNamed(context, '/classrooms'),
                icon: const Icon(Icons.list, color: Colors.white),
                label: const Text('所有班级', style: TextStyle(color: Colors.white)),
              ),

              // 班级名称和人数
              Expanded(
                child: Column(
                  children: [
                    Text(
                      provider.classroom?.name ?? '虚拟教室',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.people, color: Colors.white70, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          '${provider.studentCount}/${AppConfig.maxStudentsPerClass}',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // 我的按钮
              TextButton.icon(
                onPressed: () => Navigator.pushNamed(context, '/my'),
                icon: const Icon(Icons.person, color: Colors.white),
                label: const Text('我的', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTop3() {
    return Consumer<ClassroomProvider>(
      builder: (context, provider, child) {
        if (provider.top3.isEmpty) {
          return const SizedBox.shrink();
        }

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: provider.top3.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              return TopBadge(
                rank: index + 1,
                name: item['name'] ?? '',
                avatar: item['avatar'],
                duration: item['duration'] ?? 0,
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildSeatsGrid() {
    return Consumer2<ClassroomProvider, AuthProvider>(
      builder: (context, classroomProvider, authProvider, child) {
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: AppConfig.gridColumns,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 0.75,
          ),
          itemCount: AppConfig.maxStudentsPerClass,
          itemBuilder: (context, index) {
              final seatNumber = index + 1;
              final seat = classroomProvider.students
                  .where((s) => s.seatNumber == seatNumber)
                  .firstOrNull;

              final isTop3 = seat != null &&
                  classroomProvider.top3
                      .any((t) => t['student_id'] == seat.studentId);

              final isMySeat = seat != null &&
                  authProvider.student != null &&
                  seat.studentId == authProvider.student!.id;

              return SeatWidget(
                seat: seat,
                seatNumber: seatNumber,
                isTop3: isTop3,
                isMySeat: isMySeat,
              );
            },
          );
      },
    );
  }

  Widget _buildFooter() {
    return Consumer<ClassroomProvider>(
      builder: (context, provider, child) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Center(
            child: SizedBox(
              width: 200,
              height: 56,
              child: provider.isInClass
                  ? ElevatedButton.icon(
                      onPressed: provider.isLoading ? null : _handleLeave,
                      icon: const Icon(Icons.stop),
                      label: const Text(
                        '下课',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w600),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.danger,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                        elevation: 8,
                        shadowColor: AppColors.danger.withOpacity(0.4),
                      ),
                    )
                  : ElevatedButton.icon(
                      onPressed: provider.isLoading ? null : _handleJoin,
                      icon: const Icon(Icons.play_arrow),
                      label: provider.isLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              '开始学习',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w600),
                            ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.success,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                        elevation: 8,
                        shadowColor: AppColors.success.withOpacity(0.4),
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }
}
