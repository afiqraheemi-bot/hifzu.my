import 'package:flutter/material.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';

/// Soft gradient background used across all auth screens.
class AuthBackground extends StatelessWidget {
  const AuthBackground({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF0ECFF), HifzuPalette.cream],
          stops: [0.0, 0.55],
        ),
      ),
      child: Stack(
        children: [
          const Positioned(top: -80, right: -70, child: _GlowOrb(size: 180)),
          const Positioned(bottom: 80, left: -90, child: _GlowOrb(size: 150)),
          const Positioned(top: 120, left: -40, child: _GlowOrb(size: 90, opacity: 0.06)),
          child,
        ],
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.size, this.opacity = 0.09});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: HifzuPalette.purple.withValues(alpha: opacity),
      ),
    );
  }
}

/// Premium frosted-glass card for auth forms.
class AuthCard extends StatelessWidget {
  const AuthCard({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(HifzuSpacing.xxl),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(HifzuRadii.xl),
        border: Border.all(color: HifzuPalette.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x116C4CF1),
            blurRadius: 40,
            offset: Offset(0, 16),
          ),
          BoxShadow(
            color: Color(0x08241F4B),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Pill-shaped trust signal used on the onboarding screen.
class TrustPill extends StatelessWidget {
  const TrustPill({required this.icon, required this.label, super.key});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(HifzuRadii.pill),
        border: Border.all(color: HifzuPalette.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: HifzuPalette.purple),
          const SizedBox(width: HifzuSpacing.sm),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: HifzuPalette.ink,
            ),
          ),
        ],
      ),
    );
  }
}

/// Inline error banner shown below form fields on auth failure.
class AuthErrorBanner extends StatelessWidget {
  const AuthErrorBanner({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: HifzuSpacing.lg,
        vertical: HifzuSpacing.md,
      ),
      decoration: BoxDecoration(
        color: HifzuPalette.dangerSoft,
        borderRadius: BorderRadius.circular(HifzuRadii.md),
        border: Border.all(color: HifzuPalette.danger.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: HifzuPalette.danger,
            size: 18,
          ),
          const SizedBox(width: HifzuSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Color(0xFFB91C1C),
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Hero illustration on the onboarding screen.
class AuthIllustration extends StatelessWidget {
  const AuthIllustration({this.height = 220, super.key});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/auth-family.png',
      height: height,
      fit: BoxFit.contain,
      semanticLabel: 'A parent supporting two children learning Quran together',
      errorBuilder: (_, _, _) => _FallbackIllustration(height: height),
    );
  }
}

/// Vector fallback if the asset image is unavailable.
class _FallbackIllustration extends StatelessWidget {
  const _FallbackIllustration({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background glow
          Container(
            width: height * 0.8,
            height: height * 0.8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: HifzuPalette.softPurple,
            ),
          ),
          // Quran icon
          Icon(
            Icons.menu_book_rounded,
            size: height * 0.36,
            color: HifzuPalette.purple,
          ),
          // Stars
          Positioned(
            top: height * 0.08,
            right: height * 0.14,
            child: const Icon(Icons.star_rounded, size: 14, color: HifzuPalette.teal),
          ),
          Positioned(
            bottom: height * 0.1,
            left: height * 0.1,
            child: const Icon(Icons.star_rounded, size: 10, color: HifzuPalette.purple),
          ),
          Positioned(
            top: height * 0.2,
            left: height * 0.06,
            child: Icon(
              Icons.star_rounded,
              size: 8,
              color: HifzuPalette.muted.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }
}
