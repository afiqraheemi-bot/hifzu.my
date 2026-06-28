import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';

class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({
    required this.value,
    required this.data,
    this.onRetry,
    super.key,
  });

  final AsyncValue<T> value;
  final Widget Function(T value) data;
  final VoidCallback? onRetry;

  static String _friendlyError(Object error) {
    final raw = error.toString();
    if (raw.contains('DioException') ||
        raw.contains('SocketException') ||
        raw.startsWith('Exception:')) {
      return 'Ralat berlaku. Sila cuba semula.';
    }
    return raw;
  }

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: data,
      loading: () => const Center(
        child: CircularProgressIndicator(color: HifzuPalette.purple),
      ),
      error: (error, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(HifzuSpacing.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: HifzuPalette.dangerSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.error_outline_rounded,
                  color: HifzuPalette.danger,
                  size: 30,
                ),
              ),
              const SizedBox(height: HifzuSpacing.lg),
              Text(
                _friendlyError(error),
                textAlign: TextAlign.center,
                style: const TextStyle(color: HifzuPalette.muted),
              ),
              if (onRetry != null) ...[
                const SizedBox(height: HifzuSpacing.lg),
                OutlinedButton(
                  onPressed: onRetry,
                  child: const Text('Cuba semula'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
