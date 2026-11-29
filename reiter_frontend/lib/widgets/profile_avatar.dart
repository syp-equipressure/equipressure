import 'package:flutter/material.dart';
import 'package:reiterappfrontend/theme/app_colors.dart';

/// Rundes Profilbild aus einer Bild-Adresse, ohne Bild die Initialen in den Farben aller Profilbilder der App
class ProfileAvatar extends StatelessWidget {
  final String name;
  final String imageUrl;
  final double size;

  const ProfileAvatar({super.key, required this.name, required this.imageUrl, this.size = 96});

  String get _initials {
    final parts = name.split(' ').where((part) => part.isNotEmpty).toList();
    if (parts.length >= 2) return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    return parts.isNotEmpty ? parts.first[0].toUpperCase() : '';
  }

  @override
  Widget build(BuildContext context) {
    final initials = Container(
      color: AppColors.avatarBackground,
      alignment: Alignment.center,
      child: _initials.isEmpty
          ? Icon(Icons.person_outline, size: size * 0.5, color: AppColors.avatarText)
          : Text(
              _initials,
              style: TextStyle(fontSize: size * 0.36, fontWeight: FontWeight.w600, color: AppColors.avatarText),
            ),
    );
    return SizedBox(
      width: size,
      height: size,
      child: ClipOval(
        child: imageUrl.isEmpty
            ? initials
            : Image.network(imageUrl, fit: BoxFit.cover, errorBuilder: (_, _, _) => initials),
      ),
    );
  }
}
