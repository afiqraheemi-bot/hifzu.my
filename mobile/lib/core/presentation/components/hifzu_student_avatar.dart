import 'package:flutter/material.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/theme/hifzu_typography.dart';

/// Student avatar with initials fallback and selected ring.
class HifzuStudentAvatar extends StatelessWidget {
  const HifzuStudentAvatar({
    required this.name,
    this.imageUrl,
    this.selected = false,
    this.size = 48,
    super.key,
  });

  final String name;
  final String? imageUrl;
  final bool selected;
  final double size;

  @override
  Widget build(BuildContext context) {
    final initials = _initials(name);
    return Semantics(
      image: true,
      selected: selected,
      label: 'Profil pelajar $name',
      child: Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(selected ? HifzuSpacing.xs : 0),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: selected ? Border.all(color: HifzuPalette.purple, width: 2) : null,
        ),
        child: ClipOval(
          child: imageUrl == null || imageUrl!.trim().isEmpty
              ? DecoratedBox(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [HifzuPalette.purple, HifzuPalette.deepPurple],
                    ),
                  ),
                  child: Center(
                    child: Text(
                      initials,
                      style: HifzuTypography.titleSmall.copyWith(
                        color: HifzuPalette.surface,
                      ),
                    ),
                  ),
                )
              : Image.network(
                  imageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => DecoratedBox(
                    decoration: const BoxDecoration(color: HifzuPalette.softPurple),
                    child: Center(
                      child: Text(
                        initials,
                        style: HifzuTypography.titleSmall.copyWith(
                          color: HifzuPalette.deepPurple,
                        ),
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  String _initials(String value) {
    final parts = value.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.characters.first.toUpperCase();
    return '${parts.first.characters.first}${parts.last.characters.first}'.toUpperCase();
  }
}
