import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:print_money/core/l10n/app_localizations.dart';
import 'package:print_money/features/profile/controllers/profile_controller.dart';
import 'package:print_money/features/tutorial/controllers/tutorial_controller.dart';
import 'package:print_money/shared/themes/app_theme.dart';

/// Full-screen interactive first-launch tutorial overlay rendered as a soft
/// cloud speech bubble pointing to highlighted sections of the app.
class TutorialCloudOverlay extends StatefulWidget {
  const TutorialCloudOverlay({
    super.key,
    required this.tutorialController,
    required this.profileController,
    required this.targetKeys,
    required this.onEnsureTab,
  });

  final TutorialController tutorialController;
  final ProfileController profileController;
  final Map<TutorialTargetId, GlobalKey> targetKeys;
  final ValueChanged<int> onEnsureTab;

  @override
  State<TutorialCloudOverlay> createState() => _TutorialCloudOverlayState();
}

class _TutorialCloudOverlayState extends State<TutorialCloudOverlay> {
  final GlobalKey _overlayKey = GlobalKey();
  Rect? _targetRect;
  Timer? _remeasureTimer;
  int? _lastSyncedStepIndex;
  bool _wasVisible = false;

  @override
  void initState() {
    super.initState();
    widget.tutorialController.addListener(_handleTutorialChanged);
    _handleTutorialChanged(deferTabSwitch: true);
  }

  @override
  void didUpdateWidget(covariant TutorialCloudOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tutorialController != widget.tutorialController) {
      oldWidget.tutorialController.removeListener(_handleTutorialChanged);
      widget.tutorialController.addListener(_handleTutorialChanged);
      _handleTutorialChanged(deferTabSwitch: true);
    }
  }

  @override
  void dispose() {
    _remeasureTimer?.cancel();
    widget.tutorialController.removeListener(_handleTutorialChanged);
    super.dispose();
  }

  void _handleTutorialChanged({bool deferTabSwitch = false}) {
    final controller = widget.tutorialController;
    if (!controller.isVisible) {
      _remeasureTimer?.cancel();
      _wasVisible = false;
      _lastSyncedStepIndex = null;
      if (_targetRect != null && mounted) {
        setState(() => _targetRect = null);
      }
      return;
    }

    final stepIndex = controller.currentStepIndex;
    final stepChanged = !_wasVisible || _lastSyncedStepIndex != stepIndex;
    _wasVisible = true;
    _lastSyncedStepIndex = stepIndex;

    if (stepChanged) {
      final step = controller.currentStep;
      if (deferTabSwitch) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && widget.tutorialController.isVisible) {
            widget.onEnsureTab(step.tabIndex);
          }
        });
      } else {
        widget.onEnsureTab(step.tabIndex);
      }
      _scheduleTargetMeasurement(scrollIntoView: true);
    }
  }

  void _scheduleTargetMeasurement({required bool scrollIntoView}) {
    _remeasureTimer?.cancel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !widget.tutorialController.isVisible) {
        return;
      }
      if (scrollIntoView) {
        _scrollTargetIntoView();
      }
      _measureTarget();

      // Re-measure once tab switcher and ensureVisible animations finish.
      _remeasureTimer = Timer(const Duration(milliseconds: 260), () {
        if (mounted && widget.tutorialController.isVisible) {
          _measureTarget();
        }
      });
    });
  }

  void _scrollTargetIntoView() {
    final step = widget.tutorialController.currentStep;
    if (!step.highlightTarget) {
      return;
    }
    final targetContext = widget.targetKeys[step.targetId]?.currentContext;
    if (targetContext == null) {
      return;
    }
    final scrollable = Scrollable.maybeOf(targetContext);
    if (scrollable != null) {
      Scrollable.ensureVisible(
        targetContext,
        duration: const Duration(milliseconds: 180),
        alignment: 0.22,
        curve: Curves.easeOut,
      );
    }
  }

  void _measureTarget() {
    final step = widget.tutorialController.currentStep;
    if (!step.highlightTarget) {
      if (_targetRect != null) {
        setState(() => _targetRect = null);
      }
      return;
    }

    final overlayRenderObject = _overlayKey.currentContext?.findRenderObject();
    final targetRenderObject =
        widget.targetKeys[step.targetId]?.currentContext?.findRenderObject();

    if (overlayRenderObject is! RenderBox ||
        targetRenderObject is! RenderBox ||
        !overlayRenderObject.hasSize ||
        !targetRenderObject.hasSize) {
      if (_targetRect != null) {
        setState(() => _targetRect = null);
      }
      return;
    }

    final globalTopLeft = targetRenderObject.localToGlobal(Offset.zero);
    final localTopLeft = overlayRenderObject.globalToLocal(globalTopLeft);
    final rawRect = localTopLeft & targetRenderObject.size;
    final overlayBounds = Offset.zero & overlayRenderObject.size;

    final clampedRect = Rect.fromLTRB(
      math.max(4.0, rawRect.left - 6.0),
      math.max(4.0, rawRect.top - 6.0),
      math.min(overlayBounds.width - 4.0, rawRect.right + 6.0),
      math.min(overlayBounds.height - 4.0, rawRect.bottom + 6.0),
    );

    if (clampedRect.width <= 0 || clampedRect.height <= 0) {
      if (_targetRect != null) {
        setState(() => _targetRect = null);
      }
      return;
    }

    if (_targetRect != clampedRect) {
      setState(() => _targetRect = clampedRect);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.tutorialController,
        widget.profileController,
      ]),
      builder: (context, _) {
        if (!widget.tutorialController.isVisible) {
          return const SizedBox.shrink();
        }

        final tokens = AppThemeTokens.of(context);
        final l10n = AppLocalizations.of(context);
        final step = widget.tutorialController.currentStep;
        final currentLang = widget.profileController.preferences.languageCode;

        return SizedBox.expand(
          key: const ValueKey<String>('tutorial_cloud_overlay'),
          child: Semantics(
            scopesRoute: true,
            explicitChildNodes: true,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final screenWidth = constraints.maxWidth;
                final screenHeight = constraints.maxHeight;
                final mediaPadding = MediaQuery.paddingOf(context);
                final safeTop = mediaPadding.top + 12.0;
                final safeBottom = mediaPadding.bottom + 12.0;

                final targetRect = step.highlightTarget ? _targetRect : null;
                final bubbleWidth = math.min(screenWidth - 28.0, 410.0);

                final bool showBelow;
                final double bubbleLeft;
                final double? bubbleTop;
                final double? bubbleBottom;
                final double maxBubbleHeight;
                final double anchorX;

                if (targetRect == null) {
                  showBelow = true;
                  bubbleLeft = (screenWidth - bubbleWidth) / 2;
                  bubbleTop = null;
                  bubbleBottom = null;
                  maxBubbleHeight = math.max(
                    220.0,
                    screenHeight - safeTop - safeBottom - 32.0,
                  );
                  anchorX = screenWidth / 2;
                } else {
                  final spaceBelow =
                      screenHeight - targetRect.bottom - safeBottom;
                  final spaceAbove = targetRect.top - safeTop;
                  showBelow = spaceBelow >= 285.0 || spaceBelow >= spaceAbove;

                  anchorX = targetRect.center.dx.clamp(
                    28.0,
                    screenWidth - 28.0,
                  );
                  bubbleLeft = (anchorX - bubbleWidth / 2).clamp(
                    14.0,
                    math.max(14.0, screenWidth - bubbleWidth - 14.0),
                  );

                  if (showBelow) {
                    const trailGap = 28.0;
                    final desiredTop = targetRect.bottom + trailGap;
                    bubbleTop = desiredTop.clamp(
                      safeTop,
                      math.max(safeTop, screenHeight - safeBottom - 230.0),
                    );
                    bubbleBottom = null;
                    maxBubbleHeight = math.max(
                      200.0,
                      screenHeight - bubbleTop - safeBottom,
                    );
                  } else {
                    const trailGap = 28.0;
                    final desiredBottom =
                        (screenHeight - targetRect.top) + trailGap;
                    bubbleTop = null;
                    bubbleBottom = desiredBottom.clamp(
                      safeBottom,
                      math.max(safeBottom, screenHeight - safeTop - 230.0),
                    );
                    maxBubbleHeight = math.max(
                      200.0,
                      screenHeight - bubbleBottom - safeTop,
                    );
                  }
                }

                final bubbleCard = ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: bubbleWidth,
                    maxHeight: maxBubbleHeight,
                  ),
                  child: _CloudBubbleCard(
                    step: step,
                    stepIndex: widget.tutorialController.currentStepIndex,
                    totalSteps: widget.tutorialController.totalSteps,
                    isFirstStep: widget.tutorialController.isFirstStep,
                    isLastStep: widget.tutorialController.isLastStep,
                    languageCode: currentLang,
                    l10n: l10n,
                    tokens: tokens,
                    onSelectLanguage: widget.profileController.setLanguage,
                    onSkip: widget.tutorialController.skipTutorial,
                    onBack: widget.tutorialController.previousStep,
                    onNext: widget.tutorialController.nextStep,
                    onSelectStep: widget.tutorialController.goToStep,
                  ),
                );

                return Stack(
                  key: _overlayKey,
                  children: [
                    // Dimmed spotlight veil blocking accidental taps behind overlay
                    Positioned.fill(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {},
                        child: CustomPaint(
                          painter: _SpotlightBackdropPainter(
                            targetRect: targetRect,
                            scrimColor: Colors.black.withValues(
                              alpha: tokens.isDark ? 0.72 : 0.62,
                            ),
                            ringColor: tokens.isDark
                                ? AppColors.primaryDarkAccent
                                : Colors.white.withValues(alpha: 0.94),
                            glowColor: AppColors.positive.withValues(
                              alpha: 0.38,
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Soft thought-cloud trail dots pointing to the highlighted target
                    if (targetRect != null)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: CustomPaint(
                            painter: _ThoughtCloudTrailPainter(
                              anchorX: anchorX,
                              targetEdgeY: showBelow
                                  ? targetRect.bottom
                                  : targetRect.top,
                              bubbleEdgeY: showBelow
                                  ? (bubbleTop ?? targetRect.bottom + 28.0)
                                  : (screenHeight -
                                        (bubbleBottom ??
                                            (screenHeight - targetRect.top) +
                                                28.0)),
                              fillColor: tokens.isDark
                                  ? AppColors.darkSurface
                                  : Colors.white,
                              borderColor: tokens.isDark
                                  ? AppColors.primaryDarkAccent.withValues(
                                      alpha: 0.55,
                                    )
                                  : const Color(0xFFD6E4F5),
                            ),
                          ),
                        ),
                      ),

                    // Cloud bubble itself (centered for welcome, anchored for spotlight steps)
                    if (targetRect == null)
                      Positioned.fill(
                        child: SafeArea(
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 16,
                              ),
                              child: bubbleCard,
                            ),
                          ),
                        ),
                      )
                    else
                      Positioned(
                        left: bubbleLeft,
                        top: bubbleTop,
                        bottom: bubbleBottom,
                        width: bubbleWidth,
                        child: bubbleCard,
                      ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _SpotlightBackdropPainter extends CustomPainter {
  const _SpotlightBackdropPainter({
    required this.targetRect,
    required this.scrimColor,
    required this.ringColor,
    required this.glowColor,
  });

  final Rect? targetRect;
  final Color scrimColor;
  final Color ringColor;
  final Color glowColor;

  @override
  void paint(Canvas canvas, Size size) {
    final fullRect = Offset.zero & size;
    final scrimPaint = Paint()..color = scrimColor;

    if (targetRect == null) {
      canvas.drawRect(fullRect, scrimPaint);
      return;
    }

    final cutout = RRect.fromRectAndRadius(
      targetRect!,
      const Radius.circular(18),
    );
    final backgroundPath = Path()..addRect(fullRect);
    final holePath = Path()..addRRect(cutout);
    final combined = Path.combine(
      PathOperation.difference,
      backgroundPath,
      holePath,
    );

    canvas.drawPath(combined, scrimPaint);

    final glowPaint = Paint()
      ..color = glowColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6;
    canvas.drawRRect(cutout.inflate(2), glowPaint);

    final ringPaint = Paint()
      ..color = ringColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;
    canvas.drawRRect(cutout, ringPaint);
  }

  @override
  bool shouldRepaint(covariant _SpotlightBackdropPainter oldDelegate) {
    return oldDelegate.targetRect != targetRect ||
        oldDelegate.scrimColor != scrimColor ||
        oldDelegate.ringColor != ringColor ||
        oldDelegate.glowColor != glowColor;
  }
}

class _ThoughtCloudTrailPainter extends CustomPainter {
  const _ThoughtCloudTrailPainter({
    required this.anchorX,
    required this.targetEdgeY,
    required this.bubbleEdgeY,
    required this.fillColor,
    required this.borderColor,
  });

  final double anchorX;
  final double targetEdgeY;
  final double bubbleEdgeY;
  final Color fillColor;
  final Color borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    final distance = (bubbleEdgeY - targetEdgeY).abs();
    if (distance < 12) {
      return;
    }

    final direction = bubbleEdgeY > targetEdgeY ? 1.0 : -1.0;
    final fillPaint = Paint()..color = fillColor;
    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    final puffs = <({double fraction, double dx, double radius})>[
      (fraction: 0.22, dx: -5.0, radius: 4.5),
      (fraction: 0.54, dx: 4.0, radius: 6.5),
      (fraction: 0.86, dx: -2.0, radius: 9.0),
    ];

    for (final puff in puffs) {
      final center = Offset(
        (anchorX + puff.dx).clamp(16.0, size.width - 16.0),
        targetEdgeY + direction * (distance * puff.fraction),
      );
      canvas.drawCircle(center, puff.radius, fillPaint);
      canvas.drawCircle(center, puff.radius, borderPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ThoughtCloudTrailPainter oldDelegate) {
    return oldDelegate.anchorX != anchorX ||
        oldDelegate.targetEdgeY != targetEdgeY ||
        oldDelegate.bubbleEdgeY != bubbleEdgeY ||
        oldDelegate.fillColor != fillColor ||
        oldDelegate.borderColor != borderColor;
  }
}

class _CloudBubbleCard extends StatelessWidget {
  const _CloudBubbleCard({
    required this.step,
    required this.stepIndex,
    required this.totalSteps,
    required this.isFirstStep,
    required this.isLastStep,
    required this.languageCode,
    required this.l10n,
    required this.tokens,
    required this.onSelectLanguage,
    required this.onSkip,
    required this.onBack,
    required this.onNext,
    required this.onSelectStep,
  });

  final TutorialStepConfig step;
  final int stepIndex;
  final int totalSteps;
  final bool isFirstStep;
  final bool isLastStep;
  final String languageCode;
  final AppLocalizations l10n;
  final AppThemeTokens tokens;
  final Future<bool> Function(String languageCode) onSelectLanguage;
  final VoidCallback onSkip;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final ValueChanged<int> onSelectStep;

  @override
  Widget build(BuildContext context) {
    final bubbleFill = tokens.isDark ? AppColors.darkSurface : Colors.white;
    final bubbleBorder = tokens.isDark
        ? AppColors.primaryDarkAccent.withValues(alpha: 0.45)
        : const Color(0xFFD6E4F5);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Subtle fluffy cloud puffs rising softly from the top edge
        Positioned(
          top: -11,
          left: 28,
          child: _CloudPuff(
            diameter: 28,
            fillColor: bubbleFill,
            borderColor: bubbleBorder,
          ),
        ),
        Positioned(
          top: -17,
          left: 48,
          child: _CloudPuff(
            diameter: 38,
            fillColor: bubbleFill,
            borderColor: bubbleBorder,
          ),
        ),
        Positioned(
          top: -10,
          left: 80,
          child: _CloudPuff(
            diameter: 24,
            fillColor: bubbleFill,
            borderColor: bubbleBorder,
          ),
        ),

        // Main rounded cloud surface
        Material(
          color: Colors.transparent,
          child: Container(
            decoration: BoxDecoration(
              color: bubbleFill,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: bubbleBorder, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(
                    alpha: tokens.isDark ? 0.45 : 0.20,
                  ),
                  blurRadius: 28,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top bar: Icon + Step badge + Inline PT/EN switcher
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: tokens.accent.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(step.icon, size: 18, color: tokens.accent),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.tutorialStepBadge(stepIndex + 1, totalSteps),
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                color: tokens.accent,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                      _LanguagePillToggle(
                        selectedCode: languageCode,
                        tokens: tokens,
                        onSelect: onSelectLanguage,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Title & description animated cleanly between steps
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    child: Column(
                      key: ValueKey<String>(
                        '${step.targetId.name}_$languageCode',
                      ),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          step.titleBuilder(l10n),
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: tokens.textPrimary,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          step.bodyBuilder(l10n),
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: tokens.textSecondary,
                                height: 1.42,
                              ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Step indicator pills
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < totalSteps; i++)
                        GestureDetector(
                          onTap: () => onSelectStep(i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: i == stepIndex ? 22 : 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: i == stepIndex
                                  ? AppColors.positive
                                  : tokens.border,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Action buttons: Skip | Back | Next/Finish (overflow-safe)
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        TextButton(
                          key: const ValueKey<String>('tutorial_skip_button'),
                          onPressed: onSkip,
                          style: TextButton.styleFrom(
                            foregroundColor: tokens.textSecondary,
                            minimumSize: const Size(0, 40),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                          ),
                          child: Text(l10n.tutorialSkip),
                        ),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (!isFirstStep)
                              OutlinedButton(
                                key: const ValueKey<String>(
                                  'tutorial_back_button',
                                ),
                                onPressed: onBack,
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(0, 40),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                ),
                                child: Text(l10n.tutorialBack),
                              ),
                            FilledButton.icon(
                              key: const ValueKey<String>(
                                'tutorial_next_button',
                              ),
                              onPressed: onNext,
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(0, 40),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                              ),
                              icon: Icon(
                                isLastStep
                                    ? Icons.check_rounded
                                    : Icons.arrow_forward_rounded,
                                size: 16,
                              ),
                              label: Text(
                                isLastStep
                                    ? l10n.tutorialFinish
                                    : l10n.tutorialNext,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CloudPuff extends StatelessWidget {
  const _CloudPuff({
    required this.diameter,
    required this.fillColor,
    required this.borderColor,
  });

  final double diameter;
  final Color fillColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        color: fillColor,
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: 1.4),
      ),
    );
  }
}

class _LanguagePillToggle extends StatelessWidget {
  const _LanguagePillToggle({
    required this.selectedCode,
    required this.tokens,
    required this.onSelect,
  });

  final String selectedCode;
  final AppThemeTokens tokens;
  final Future<bool> Function(String languageCode) onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: tokens.surfaceAlt,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: tokens.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LangButton(
            key: const ValueKey<String>('tutorial_lang_pt'),
            label: 'PT',
            selected: selectedCode != 'en',
            tokens: tokens,
            onTap: () => onSelect('pt'),
          ),
          _LangButton(
            key: const ValueKey<String>('tutorial_lang_en'),
            label: 'EN',
            selected: selectedCode == 'en',
            tokens: tokens,
            onTap: () => onSelect('en'),
          ),
        ],
      ),
    );
  }
}

class _LangButton extends StatelessWidget {
  const _LangButton({
    super.key,
    required this.label,
    required this.selected,
    required this.tokens,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final AppThemeTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? tokens.accent : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: selected
                ? (tokens.isDark ? AppColors.darkBackground : Colors.white)
                : tokens.textSecondary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
