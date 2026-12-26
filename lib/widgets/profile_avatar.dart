import 'package:flutter/material.dart';
import 'package:netflix_app/model/account.dart';

/// Coloured tile with the profile's first letter.
class ProfileAvatar extends StatelessWidget {
  static const colors = [
    Color(0xFFFFB84D),
    Color(0xFF7FC8F8),
    Color(0xFFF58FA8),
    Color(0xFF9ED8A0),
    Color(0xFFC3A6F5),
  ];

  final Profile profile;
  final double size;

  const ProfileAvatar({super.key, required this.profile, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors[profile.colorIndex % colors.length],
        borderRadius: BorderRadius.circular(size * 0.16),
      ),
      child: Text(
        profile.name.characters.first.toUpperCase(),
        textScaler: TextScaler.noScaling,
        style: TextStyle(
          color: const Color(0xFF14182B),
          fontSize: size * 0.46,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
