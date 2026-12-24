import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../models/recipe.dart';
import '../providers/app_state.dart';

/// Distraction-free, step-by-step cooking coach mode.
/// Keeps the phone screen awake automatically while cooking (just like Tasty).
class CookingModeScreen extends StatefulWidget {
  final Recipe recipe;

  const CookingModeScreen({super.key, required this.recipe});

  @override
  State<CookingModeScreen> createState() => _CookingModeScreenState();
}

class _CookingModeScreenState extends State<CookingModeScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  Timer? _countdown;
  int _remainingSeconds = 0;
  bool _timerRunning = false;

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
    _initTimerForStep(0);
  }

  @override
  void dispose() {
    _countdown?.cancel();
    _pageController.dispose();
    WakelockPlus.disable();
    super.dispose();
  }

  void _initTimerForStep(int index) {
    _countdown?.cancel();
    _timerRunning = false;
    final mins = widget.recipe.steps[index].timerMinutes;
    _remainingSeconds = (mins != null && mins > 0) ? mins * 60 : 0;
  }

  void _toggleTimer() {
    if (_remainingSeconds <= 0) return;
    if (_timerRunning) {
      _countdown?.cancel();
      setState(() => _timerRunning = false);
      return;
    }

    setState(() => _timerRunning = true);
    _countdown = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_remainingSeconds <= 1) {
        timer.cancel();
        setState(() {
          _remainingSeconds = 0;
          _timerRunning = false;
        });
        final s = AppStrings.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.accent,
            content: Text(s.t('timer_done')),
          ),
        );
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  String _formatDuration(int totalSeconds) {
    final m = totalSeconds ~/ 60;
    final sec = totalSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
  }

  void _goToStep(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final s = AppStrings.of(context);
    final steps = widget.recipe.steps;
    final total = steps.length;
    final progress = total > 0 ? (_currentIndex + 1) / total : 1.0;
    final currentStep = steps[_currentIndex];
    final hasTimer =
        currentStep.timerMinutes != null && currentStep.timerMinutes! > 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${s.t('step_of')} ${_currentIndex + 1} / $total',
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Tooltip(
              message: s.t('screen_awake'),
              child: Chip(
                visualDensity: VisualDensity.compact,
                avatar: const Icon(
                  Icons.wb_sunny_outlined,
                  size: 15,
                  color: AppTheme.accent,
                ),
                label: Text(
                  s.t('screen_awake'),
                  style: const TextStyle(fontSize: 11),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            LinearProgressIndicator(
              value: progress,
              minHeight: 5,
              color: AppTheme.primary,
              backgroundColor: AppTheme.primary.withValues(alpha: 0.14),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: total,
                onPageChanged: (index) {
                  setState(() {
                    _currentIndex = index;
                    _initTimerForStep(index);
                  });
                },
                itemBuilder: (context, index) {
                  final step = steps[index];
                  return Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: const BoxDecoration(
                                color: AppTheme.primary,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '${index + 1}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              step.instruction.forLocale(state.localeCode),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 22,
                                height: 1.48,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (hasTimer && index == _currentIndex) ...[
                              const SizedBox(height: 32),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 18,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      AppTheme.accent.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      _formatDuration(_remainingSeconds),
                                      style: const TextStyle(
                                        fontSize: 40,
                                        fontWeight: FontWeight.w900,
                                        color: AppTheme.accent,
                                        fontFeatures: [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        ElevatedButton.icon(
                                          onPressed: _remainingSeconds > 0
                                              ? _toggleTimer
                                              : null,
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppTheme.accent,
                                          ),
                                          icon: Icon(
                                            _timerRunning
                                                ? Icons.pause_rounded
                                                : Icons.play_arrow_rounded,
                                          ),
                                          label: Text(
                                            _timerRunning
                                                ? s.t('pause_timer')
                                                : s.t('start_timer'),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        TextButton(
                                          onPressed: () {
                                            setState(() {
                                              _initTimerForStep(_currentIndex);
                                            });
                                          },
                                          child: Text(s.t('reset_timer')),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _currentIndex > 0
                          ? () => _goToStep(_currentIndex - 1)
                          : null,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(s.t('previous')),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: () {
                        if (_currentIndex < total - 1) {
                          _goToStep(_currentIndex + 1);
                        } else {
                          Navigator.of(context).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: AppTheme.accent,
                              content: Text(s.t('enjoy_meal')),
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(0, 52),
                      ),
                      child: Text(
                        _currentIndex < total - 1
                            ? s.t('next')
                            : s.t('done'),
                      ),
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
