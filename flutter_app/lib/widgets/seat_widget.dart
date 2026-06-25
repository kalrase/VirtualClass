import 'package:flutter/material.dart';
import '../models/seat.dart';
import '../utils/color_scheme.dart';

class SeatWidget extends StatelessWidget {
  final Seat? seat;
  final int seatNumber;
  final bool isTop3;
  final bool isMySeat;

  const SeatWidget({
    Key? key,
    this.seat,
    required this.seatNumber,
    this.isTop3 = false,
    this.isMySeat = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isOccupied = seat != null;

    return Container(
      decoration: BoxDecoration(
        color: isOccupied
            ? (isMySeat
                ? AppColors.primary.withOpacity(0.3)
                : Colors.white.withOpacity(0.25))
            : Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
        border: isTop3
            ? Border.all(color: Colors.amber.withOpacity(0.5), width: 2)
            : isMySeat
                ? Border.all(color: AppColors.primary, width: 2)
                : null,
        boxShadow: isOccupied
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 头像区域
          Stack(
            clipBehavior: Clip.none,
            children: [
              _buildAvatar(isOccupied),
              if (isTop3)
                Positioned(
                  top: -8,
                  right: -6,
                  child: Text(
                    seatNumber == 1 ? '🥇' : seatNumber == 2 ? '🥈' : '🥉',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 2),

          // 名字
          if (isOccupied) ...[
            Text(
              seat!.studentName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                height: 1.0,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              '在线',
              style: TextStyle(
                color: AppColors.success,
                fontSize: 9,
                height: 1.0,
              ),
            ),
          ] else ...[
            Text(
              '$seatNumber',
              style: TextStyle(
                color: Colors.white.withOpacity(0.3),
                fontSize: 12,
                fontWeight: FontWeight.w600,
                height: 1.0,
              ),
            ),
            Text(
              '空座',
              style: TextStyle(
                color: Colors.white.withOpacity(0.4),
                fontSize: 9,
                height: 1.0,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAvatar(bool isOccupied) {
    if (!isOccupied) {
      return Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(0.1),
        ),
        child: Icon(
          Icons.person_outline,
          color: Colors.white.withOpacity(0.3),
          size: 16,
        ),
      );
    }

    if (seat!.studentAvatar != null && seat!.studentAvatar!.isNotEmpty) {
      return Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: isTop3 ? Colors.amber : Colors.white.withOpacity(0.8),
            width: 1.5,
          ),
          image: DecorationImage(
            image: MemoryImage(
              Uri.parse('data:image/png;base64,${seat!.studentAvatar}')
                  .data!
                  .contentAsBytes(),
            ),
            fit: BoxFit.cover,
          ),
        ),
      );
    }

    // 默认头像
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [AppColors.info, AppColors.primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: isTop3 ? Colors.amber : Colors.white.withOpacity(0.8),
          width: 2,
        ),
      ),
      child: Center(
        child: Text(
          seat!.studentName.isNotEmpty ? seat!.studentName[0] : '?',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
