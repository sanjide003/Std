import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/ttq_audio_service.dart';

class TtqAudioButton extends ConsumerWidget {
  final String audioKey;
  final String? label;
  final Color accent;
  final VoidCallback onPressed;

  const TtqAudioButton({
    super.key,
    required this.audioKey,
    this.label,
    required this.accent,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audioState = ref.watch(ttqAudioProvider);
    final cs = Theme.of(context).colorScheme;
    final isThis = audioState.activeKey == audioKey;
    final isBusy = isThis && audioState.isLoading;

    return Semantics(
      button: true,
      label: label ?? 'Listen',
      child: Material(
        color: isThis ? accent : cs.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onPressed,
          child: Container(
            constraints: const BoxConstraints(minHeight: 40, minWidth: 40),
            padding: EdgeInsets.symmetric(
              horizontal: label != null ? 10 : 8,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isThis ? accent : cs.outlineVariant.withValues(alpha: 0.7),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isBusy)
                  SizedBox(
                    width: 15,
                    height: 15,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: isThis ? Colors.white : accent,
                    ),
                  )
                else
                  Icon(
                    isThis ? Icons.stop_rounded : Icons.volume_up_rounded,
                    size: 17,
                    color: isThis ? Colors.white : accent,
                  ),
                if (label != null) ...[
                  const SizedBox(width: 5),
                  Text(
                    label!,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isThis ? Colors.white : accent,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
