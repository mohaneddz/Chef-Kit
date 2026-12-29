import 'dart:async';

import 'package:chefkit/common/constants.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A countdown for one step. It keeps running while the cook reads other steps,
/// and ends with vibration, a spoken alert and, if chosen, a slow flash.
class StepTimerBar extends StatefulWidget {
  /// The time the step on screen asks for, if any.
  final Duration? suggested;

  /// Says the alert aloud.
  final VoidCallback onDone;

  final bool flashes;

  const StepTimerBar({
    super.key,
    required this.suggested,
    required this.onDone,
    required this.flashes,
  });

  @override
  State<StepTimerBar> createState() => _StepTimerBarState();
}

class _StepTimerBarState extends State<StepTimerBar> {
  /// Null while no timer is set, zero once it has finished.
  Duration? _left;
  Timer? _ticker;
  bool _isLit = false;

  static const _second = Duration(seconds: 1);

  void _start(Duration time) {
    _ticker?.cancel();
    var ticks = 0;
    setState(() => _left = time);
    _ticker = Timer.periodic(_second, (_) {
      if (_left! > Duration.zero) {
        setState(() => _left = _left! - _second);
        if (_left! > Duration.zero) return;
      }
      // Once a second: well under the three flashes that can cause seizures.
      setState(() => _isLit = !_isLit);
      unawaited(HapticFeedback.vibrate());
      if (ticks++ % 5 == 0) widget.onDone();
    });
  }

  void _stop() {
    _ticker?.cancel();
    setState(() {
      _left = null;
      _isLit = false;
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  String _clock(Duration time) {
    final seconds = (time.inSeconds % 60).toString().padLeft(2, '0');
    return '${time.inMinutes}:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final left = _left;
    if (left == null) {
      final suggested = widget.suggested;
      if (suggested == null) return const SizedBox.shrink();
      return OutlinedButton.icon(
        onPressed: () => _start(suggested),
        icon: const Icon(Icons.timer_outlined),
        label: Text(l10n.startTimer(suggested.inMinutes)),
      );
    }
    final isDone = left == Duration.zero;
    return Semantics(
      liveRegion: isDone,
      child: ElevatedButton.icon(
        onPressed: _stop,
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          backgroundColor: widget.flashes && _isLit
              ? AppColors.orange
              : context.brandTint,
          foregroundColor: widget.flashes && _isLit
              ? Colors.black
              : context.brandText,
        ),
        icon: Icon(isDone ? Icons.notifications_active : Icons.timer),
        label: Text(
          isDone ? l10n.timerDone : l10n.timerRunning(_clock(left)),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
