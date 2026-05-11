import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'session/session_recorder.dart';

/// Single-screen, Clock-inspired session UI: elapsed time + local live metrics.
class MinimalSessionScreen extends StatelessWidget {
  const MinimalSessionScreen({super.key});

  static String formatElapsed(Duration d) {
    final m = d.inMinutes;
    final s = d.inSeconds % 60;
    final ms = d.inMilliseconds % 1000;
    return '$m:${s.toString().padLeft(2, '0')}.${ms.toString().padLeft(3, '0')}';
  }

  static String fmt1(double? v) => v == null ? '-' : v.toStringAsFixed(1);
  static String fmt2(double? v) => v == null ? '-' : v.toStringAsFixed(2);
  static String fmtDist(double m) => (m / 1000).toStringAsFixed(2);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Consumer<SessionRecorder>(
          builder: (context, rec, _) {
            return LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _StatusHeader(isRecording: rec.isRecording),
                          const SizedBox(height: 34),
                          _ElapsedTime(elapsed: rec.elapsed),
                          const SizedBox(height: 34),
                          _MetricsGrid(
                            speedMps: rec.speedMps,
                            spm: rec.spm,
                            dpsM: rec.dpsM,
                            distanceM: rec.distanceM,
                          ),
                          if (rec.lastError != null) ...[
                            const SizedBox(height: 16),
                            _ErrorBanner(message: rec.lastError!),
                          ],
                          SizedBox(height: constraints.maxHeight < 620 ? 28 : 54),
                          Center(
                            child: _SessionActionButton(
                              isRecording: rec.isRecording,
                              onPressed: () async {
                                await HapticFeedback.lightImpact();
                                if (rec.isRecording) {
                                  await rec.stop();
                                } else {
                                  await rec.start();
                                }
                              },
                            ),
                          ),
                          const SizedBox(height: 18),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _StatusHeader extends StatelessWidget {
  const _StatusHeader({required this.isRecording});

  final bool isRecording;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = isRecording ? 'Recording' : 'Ready';
    return Semantics(
      label: 'ePaddle session status, $status',
      child: ExcludeSemantics(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'ePaddle',
              style: theme.textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.2,
              ),
            ),
            Container(
              constraints: const BoxConstraints(minHeight: 32),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF1C1C1E),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: const Color(0xFF2C2C2E)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: isRecording
                          ? const Color(0xFFFF453A)
                          : const Color(0xFF8E8E93),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 7),
                  Text(
                    status,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: const Color(0xFFE5E5EA),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ElapsedTime extends StatelessWidget {
  const _ElapsedTime({required this.elapsed});

  final Duration elapsed;

  @override
  Widget build(BuildContext context) {
    final timeText = MinimalSessionScreen.formatElapsed(elapsed);
    return Semantics(
      label: 'Elapsed time $timeText',
      child: ExcludeSemantics(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            timeText,
            maxLines: 1,
            style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  color: Colors.white,
                  fontSize: 76,
                  fontWeight: FontWeight.w200,
                  height: 0.95,
                  letterSpacing: -2.5,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
          ),
        ),
      ),
    );
  }
}

class _MetricsGrid extends StatelessWidget {
  const _MetricsGrid({
    required this.speedMps,
    required this.spm,
    required this.dpsM,
    required this.distanceM,
  });

  final double? speedMps;
  final double? spm;
  final double? dpsM;
  final double distanceM;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = constraints.maxWidth < 320
            ? constraints.maxWidth
            : (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _MetricCard(
              width: cardWidth,
              label: 'Speed',
              value: MinimalSessionScreen.fmt2(speedMps),
              unit: 'm/s',
              semanticValue:
                  '${MinimalSessionScreen.fmt2(speedMps)} meters per second',
            ),
            _MetricCard(
              width: cardWidth,
              label: 'SPM',
              value: MinimalSessionScreen.fmt1(spm),
              unit: 'strokes/min',
              semanticValue:
                  '${MinimalSessionScreen.fmt1(spm)} strokes per minute',
            ),
            _MetricCard(
              width: cardWidth,
              label: 'DPS',
              value: MinimalSessionScreen.fmt2(dpsM),
              unit: 'm',
              semanticValue:
                  '${MinimalSessionScreen.fmt2(dpsM)} meters per stroke',
            ),
            _MetricCard(
              width: cardWidth,
              label: 'Distance',
              value: MinimalSessionScreen.fmtDist(distanceM),
              unit: 'km',
              semanticValue:
                  '${MinimalSessionScreen.fmtDist(distanceM)} kilometers',
            ),
          ],
        );
      },
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.width,
    required this.label,
    required this.value,
    required this.unit,
    required this.semanticValue,
  });

  final double width;
  final String label;
  final String value;
  final String unit;
  final String semanticValue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: '$label, $semanticValue',
      child: ExcludeSemantics(
        child: Container(
          width: width,
          constraints: const BoxConstraints(minHeight: 104),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF111113),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFF2C2C2E)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: const Color(0xFF8E8E93),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: FittedBox(
                      alignment: Alignment.bottomLeft,
                      fit: BoxFit.scaleDown,
                      child: Text(
                        value,
                        maxLines: 1,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w300,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      unit,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: const Color(0xFF8E8E93),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      label: 'Session error, $message',
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF2C1214),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0x73FF453A)),
        ),
        child: Text(
          message,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: const Color(0xFFFFD1D1),
              ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class _SessionActionButton extends StatelessWidget {
  const _SessionActionButton({
    required this.isRecording,
    required this.onPressed,
  });

  final bool isRecording;
  final Future<void> Function() onPressed;

  @override
  Widget build(BuildContext context) {
    final label = isRecording ? 'Stop' : 'Start';
    final semanticLabel =
        isRecording ? 'Stop paddling session' : 'Start paddling session';
    final color = isRecording ? const Color(0xFFFF453A) : const Color(0xFFF97316);

    return Semantics(
      button: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Material(
          color: color.withValues(alpha: 0.16),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPressed,
            child: Container(
              width: 92,
              height: 92,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: color, width: 2),
              ),
              child: Text(
                label,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
