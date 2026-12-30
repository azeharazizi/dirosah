import 'package:flutter/material.dart';
import '../constants/dirosah_colors.dart';

class GoldBadge extends StatelessWidget {
  final String text;
  final IconData? icon;
  final bool isDark;

  const GoldBadge({
    super.key,
    required this.text,
    this.icon,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.09)
            : DirosahColors.goldLight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? DirosahColors.goldAccent.withValues(alpha: 0.35)
              : DirosahColors.goldAccent.withValues(alpha: 0.45),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: 12.5,
              color: isDark ? DirosahColors.goldAccent : DirosahColors.goldDark,
            ),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              text.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: DirosahColors.fontSans,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.9,
                color:
                    isDark ? DirosahColors.goldAccent : DirosahColors.goldDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
