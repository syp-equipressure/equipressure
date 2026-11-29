import 'package:flutter/cupertino.dart';
import 'package:reiterappfrontend/theme/app_colors.dart';

/// Rundes Profilbild der angemeldeten Person, ohne Bild die Initialen auf Violett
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
      color: AppColors.purple400,
      alignment: Alignment.center,
      child: _initials.isEmpty
          ? Icon(CupertinoIcons.person_fill, size: size * 0.46, color: AppColors.onPrimary)
          : Text(
              _initials,
              style: TextStyle(
                fontSize: size * 0.36,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
                color: AppColors.onPrimary,
              ),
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
