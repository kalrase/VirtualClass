import 'package:flutter/material.dart';
import '../utils/color_scheme.dart';

class TopBadge extends StatelessWidget {
  final int rank;
  final String name;
  final String? avatar;
  final int duration;

  const TopBadge({
    Key? key,
    required this.rank,
    required this.name,
    this.avatar,
    required this.duration,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 排名徽章
        Text(
          rank == 1 ? '🥇' : rank == 2 ? '🥈' : '🥉',
          style: const TextStyle(fontSize: 14),
        ),
        const SizedBox(height: 4),

        // 头像
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.amber, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.amber.withOpacity(0.4),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipOval(
            child: avatar != null && avatar!.isNotEmpty
                ? Image.memory(
                    Uri.parse('data:image/png;base64,$avatar')
                        .data!
                        .contentAsBytes(),
                    fit: BoxFit.cover,
                  )
                : Container(
                    color: AppColors.primary,
                    child: Center(
                      child: Text(
                        name.isNotEmpty ? name[0] : '?',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 4),

        // 名字
        Text(
          name,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),

        // 学习时长
        Text(
          _formatDuration(duration),
          style: TextStyle(
            color: Colors.white.withOpacity(0.8),
            fontSize: 10,
          ),
        ),
      ],
    );
  }

  String _formatDuration(int seconds) {
    if (seconds == 0) return '0分钟';
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    if (hours > 0) {
      return '$hours小时$minutes分钟';
    }
    return '$minutes分钟';
  }
}
