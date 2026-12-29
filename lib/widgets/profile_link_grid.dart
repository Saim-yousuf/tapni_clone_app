import 'package:flutter/material.dart';
import 'package:tapni_app/widgets/link_platform_icon.dart';

/// Profile + scanned link tiles: 4 columns, equal square boxes + labels.
class ProfileLinkGrid {
  ProfileLinkGrid._();

  static const int columns = 4;
  static const double horizontalPad = 16;
  static const double spacing = 8;
  static const double runSpacing = 12;
  static const double labelGap = 6;

  static double cellWidth(double maxWidth) =>
      (maxWidth - spacing * (columns - 1)) / columns;

  static const TextStyle labelStyle = TextStyle(
    color: Colors.black,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    height: 1.2,
  );

  static Widget iconFrame({
    required double iconSize,
    required double radius,
    required Widget child,
  }) {
    return Container(
      width: iconSize,
      height: iconSize,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: const Color(0xFFE5E7EB),
          width: 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: SizedBox(
          width: iconSize,
          height: iconSize,
          child: child,
        ),
      ),
    );
  }

  static double cornerRadius(double iconSize) =>
      LinkPlatformIcon.cornerRadius(iconSize);
}