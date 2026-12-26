import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../domain/entities/rest_time.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../utils/date_formats.dart';

/// Temporizador de descanso entre series. Se cierra solo al llegar a 0.
///
/// Usa la hora de fin (no un contador) para no desfasarse si la pantalla se
/// bloquea o la app pasa a segundo plano. Siempre usa la paleta oscura para
/// que sea una pantalla de enfoque, tanto en tema claro como oscuro.
class RestTimerScreen extends StatefulWidget {
  final RestTime restTime;

  const RestTimerScreen({super.key, required this.restTime});

  @override
  State<RestTimerScreen> createState() => _RestTimerScreenState();
}

class _RestTimerScreenState extends State<RestTimerScreen> {
  static const AppColorTokens _c = AppColors.dark;

  late DateTime _endsAt;
  Timer? _ticker;
  late int _remainingSeconds;
  bool _isPaused = false;
  bool _finished = false;

  int get _totalSeconds => widget.restTime.totalSeconds;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = _totalSeconds;
    _endsAt = DateTime.now().add(Duration(seconds: _totalSeconds));
    _startTicker();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) => _tick());
  }

  void _tick() {
    if (!mounted || _isPaused) return;
    final remainingMs = _endsAt.difference(DateTime.now()).inMilliseconds;
    final remaining = (remainingMs / 1000).ceil().clamp(0, _totalSeconds);
    if (remaining != _remainingSeconds) setState(() => _remainingSeconds = remaining);
    if (remainingMs <= 0) _finish();
  }

  void _pause() {
    setState(() => _isPaused = true);
    _ticker?.cancel();
  }

  void _resume() {
    _endsAt = DateTime.now().add(Duration(seconds: _remainingSeconds));
    setState(() => _isPaused = false);
    _startTicker();
  }

  void _finish() {
    if (_finished) return;
    _finished = true;
    _ticker?.cancel();
    HapticFeedback.heavyImpact();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final progress = _totalSeconds > 0 ? 1.0 - (_remainingSeconds / _totalSeconds) : 1.0;

    return PopScope(
      canPop: false, // se sale con los botones
      child: Scaffold(
        backgroundColor: _c.background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'DESCANSO',
                  style: TextStyle(
                    color: _c.textSecondary,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 4,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl * 1.5),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 240,
                      height: 240,
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 10,
                        strokeCap: StrokeCap.round,
                        backgroundColor: _c.surfaceAlt,
                        valueColor: AlwaysStoppedAnimation<Color>(_c.accent),
                      ),
                    ),
                    Text(
                      DateFormats.countdown(_remainingSeconds),
                      style: TextStyle(
                        color: _c.textPrimary,
                        fontSize: 56,
                        fontWeight: FontWeight.bold,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxl * 1.5),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _isPaused ? _resume : _pause,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _c.textPrimary,
                          side: BorderSide(color: _c.border),
                        ),
                        icon: Icon(_isPaused ? Icons.play_arrow : Icons.pause),
                        label: Text(_isPaused ? 'Reanudar' : 'Pausar'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.l),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _finish,
                        style: FilledButton.styleFrom(
                          backgroundColor: _c.accent,
                          foregroundColor: _c.onAccent,
                        ),
                        icon: const Icon(Icons.skip_next),
                        label: const Text('Saltar'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
