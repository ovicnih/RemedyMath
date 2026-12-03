part of 'onboarding_page.dart';

class _ClassPillSelector extends StatelessWidget {
  const _ClassPillSelector({
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  static const List<({String label, String value})> _options =
      <({String label, String value})>[
    (label: 'Kelas 10', value: 'SMA Kelas 10'),
    (label: 'Kelas 11', value: 'SMA Kelas 11'),
    (label: 'Kelas 12', value: 'SMA Kelas 12'),
  ];

  final String value;
  final bool enabled;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final bool largeScale =
        MediaQuery.textScalerOf(context).scale(1.0) >= 1.3;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            const Expanded(
              child: Row(
                children: <Widget>[
                  ExcludeSemantics(
                    child: Icon(
                      Icons.class_outlined,
                      size: 18,
                      color: AppColors.ink,
                    ),
                  ),
                  SizedBox(width: AppSizes.spaceXs),
                  Flexible(
                    child: Text(
                      'Pilih Kelas SMA',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.labelStrong,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSizes.spaceSm),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.inkMuted,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.spaceSm),
        if (largeScale)
          Wrap(
            spacing: AppSizes.spaceSm,
            runSpacing: AppSizes.spaceSm,
            children: <Widget>[
              for (final ({String label, String value}) option in _options)
                _TactileClassPill(
                  label: option.label,
                  selected: value == option.value,
                  enabled: enabled,
                  onTap: () => onChanged(option.value),
                ),
            ],
          )
        else
          Row(
            children: <Widget>[
              for (int i = 0; i < _options.length; i++) ...<Widget>[
                Expanded(
                  child: _TactileClassPill(
                    label: _options[i].label,
                    selected: value == _options[i].value,
                    enabled: enabled,
                    onTap: () => onChanged(_options[i].value),
                  ),
                ),
                if (i < _options.length - 1)
                  const SizedBox(width: AppSizes.spaceSm),
              ],
            ],
          ),
      ],
    );
  }
}

class _TactileClassPill extends StatefulWidget {
  const _TactileClassPill({
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  State<_TactileClassPill> createState() => _TactileClassPillState();
}

class _TactileClassPillState extends State<_TactileClassPill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pressCtrl;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _pressCtrl = AnimationController(
      vsync: this,
      value: 0.0,
      lowerBound: -0.2,
      upperBound: 1.2,
    )..addStatusListener(_onPressStatus);
  }

  void _onPressStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed &&
        !_pressed &&
        _pressCtrl.value != 0.0) {
      _pressCtrl.value = 0.0;
    }
  }

  @override
  void didUpdateWidget(covariant _TactileClassPill oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled && (_pressed || _pressCtrl.value != 0.0)) {
      _pressed = false;
      _pressCtrl.value = 0.0;
    }
  }

  @override
  void dispose() {
    _pressCtrl
      ..removeStatusListener(_onPressStatus)
      ..dispose();
    super.dispose();
  }

  void _setPressed(bool value) {
    if (!widget.enabled || _pressed == value) return;
    _pressed = value;
    if (AppMotion.isReduced(context)) {
      _pressCtrl.value = value ? 1.0 : 0.0;
      return;
    }
    if (value) {
      _pressCtrl.animateTo(
        1.0,
        duration: AppMotion.pressDown,
        curve: AppMotion.easeOut,
      );
    } else {
      _pressCtrl.animateWith(
        SpringSimulation(
          AppMotion.spatialTactile,
          _pressCtrl.value,
          0.0,
          _pressCtrl.velocity,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = AppSizes.radius(AppSizes.radiusChip);
    final Duration colorDuration =
        AppMotion.of(context, AppMotion.optionSelect);
    const Offset restOffset = AppSizes.shadowSmallOffset;

    final Widget pillContent = Material(
      type: MaterialType.transparency,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: radius,
        onHighlightChanged: widget.enabled ? _setPressed : null,
        onTap: widget.enabled
            ? () {
                HapticFeedback.selectionClick();
                widget.onTap();
              }
            : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.spaceSm,
              vertical: AppSizes.spaceSm,
            ),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  widget.label,
                  maxLines: 1,
                  style: AppTextStyles.labelMd.copyWith(
                    color: AppColors.ink,
                    fontWeight:
                        widget.selected ? FontWeight.w900 : FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    return Semantics(
      button: true,
      selected: widget.selected,
      enabled: widget.enabled,
      excludeSemantics: true,
      label: widget.label,
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _pressCtrl,
          child: pillContent,
          builder: (_, Widget? child) {
            final double t =
                widget.enabled ? _pressCtrl.value.clamp(-0.14, 1.0) : 0.0;
            final double shadowFactor = (1.0 - t).clamp(0.0, 1.14);
            final List<BoxShadow>? boxShadow =
                (!widget.selected || t >= 0.95)
                    ? null
                    : AppSizes.shadow(
                        offset: Offset(
                          restOffset.dx * shadowFactor,
                          restOffset.dy * shadowFactor,
                        ),
                      );
            final double tx =
                (widget.selected ? restOffset.dx : restOffset.dx * 0.5) * t;
            final double ty =
                (widget.selected ? restOffset.dy : restOffset.dy * 0.5) * t;

            return Transform.translate(
              offset: Offset(tx, ty),
              child: AnimatedContainer(
                duration: colorDuration,
                curve: AppMotion.easeOut,
                decoration: BoxDecoration(
                  color: widget.selected
                      ? AppColors.accentYellow
                      : AppColors.surfaceWarm,
                  borderRadius: radius,
                  border: Border.all(
                    color: AppColors.ink,
                    width: AppSizes.borderThick,
                  ),
                  boxShadow: boxShadow,
                ),
                child: child,
              ),
            );
          },
        ),
      ),
    );
  }
}
