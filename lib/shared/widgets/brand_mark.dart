import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.compact = false});
  final bool compact;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        width: compact ? 42 : 52,
        height: compact ? 42 : 52,
        decoration: BoxDecoration(
          color: AppColors.teal,
          borderRadius: BorderRadius.circular(13),
          boxShadow: const [
            BoxShadow(
              color: Color(0x28126168),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Icon(
          Icons.favorite_rounded,
          color: Colors.white,
          size: compact ? 22 : 26,
        ),
      ),
      const SizedBox(height: 8),
      Text(
        'Carely',
        style: TextStyle(
          color: AppColors.tealDark,
          fontSize: compact ? 17 : 22,
          fontWeight: FontWeight.w800,
          letterSpacing: -.4,
        ),
      ),
      if (!compact)
        const Text(
          'CUIDADO INTELIGENTE, SEMPRE POR PERTO.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.muted,
            fontSize: 8,
            letterSpacing: .45,
          ),
        ),
    ],
  );
}
