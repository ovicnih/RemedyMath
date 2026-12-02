import 'dart:async';

import 'package:flutter/material.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../../core/app_colors.dart';
import '../../core/app_motion.dart';
import '../../core/app_sizes.dart';
import '../../core/app_text_styles.dart';
import 'common.dart';

/// Pemutar video pembelajaran per node + deteksi selesai.
///
/// Saat `PlayerState.ended` atau posisi mendekati akhir video, widget
/// memanggil [onCompleted]. Jika `videoId` kosong, placeholder jelas dan
/// aman ditampilkan sebagai fallback.
class VideoLessonPlayer extends StatefulWidget {
  const VideoLessonPlayer({
    super.key,
    required this.nodeId,
    required this.videoId,
    required this.lessonTitle,
    required this.summary,
    required this.completed,
    required this.onCompleted,
  });

  final String nodeId;
  final String? videoId;
  final String lessonTitle;
  final String summary;
  final bool completed;
  final VoidCallback onCompleted;

  @override
  State<VideoLessonPlayer> createState() => _VideoLessonPlayerState();
}

class _VideoLessonPlayerState extends State<VideoLessonPlayer> {
  YoutubePlayerController? _videoController;
  Timer? _stateCheckTimer;

  /// Menandai perhitungan selesai lebih dulu agar polling timer tidak memicu
  /// callback dua kali selama masa transisi.
  bool _completedNotified = false;

  static const Duration _endTolerance = Duration(seconds: 2);

  @override
  void initState() {
    super.initState();
    _initControllerIfNeeded();
  }

  void _initControllerIfNeeded() {
    final String? videoId = widget.videoId;
    if (videoId != null && videoId.isNotEmpty && !widget.completed) {
      // Sudah selesai sebelumnya: pemutar dibuat ulang melalui tombol
      // "Ulangi video" agar test widget tidak memerlukan webview.
      try {
        _videoController = YoutubePlayerController(
          params: const YoutubePlayerParams(
            showControls: true,
            showFullscreenButton: true,
          ),
        )..loadVideoById(videoId: videoId);
        _startStateChecking();
      } catch (_) {
        _videoController = null;
      }
    }
  }

  @override
  void didUpdateWidget(covariant VideoLessonPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoId != widget.videoId ||
        oldWidget.nodeId != widget.nodeId) {
      _stateCheckTimer?.cancel();
      _stateCheckTimer = null;
      final YoutubePlayerController? previous = _videoController;
      _videoController = null;
      previous?.close();
      _completedNotified = false;
      _initControllerIfNeeded();
    }
  }

  void _startStateChecking() {
    _stateCheckTimer?.cancel();
    _stateCheckTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _evaluateCompletion();
    });
  }

  /// Putar ulang video setelah selesai (8R.4): hentikan timer dan tutup
  /// controller lama sebelum membuat pemutar baru agar bebas kebocoran.
  void _ulangiVideo() {
    final String? videoId = widget.videoId;
    if (videoId == null || videoId.isEmpty) return;

    _stateCheckTimer?.cancel();
    _stateCheckTimer = null;
    final YoutubePlayerController? previous = _videoController;
    _videoController = null;
    previous?.close();

    setState(() {
      _completedNotified = false;
      try {
        _videoController = YoutubePlayerController(
          params: const YoutubePlayerParams(
            showControls: true,
            showFullscreenButton: true,
          ),
        )..loadVideoById(videoId: videoId);
        _startStateChecking();
      } catch (_) {
        _videoController = null;
      }
    });
  }

  Future<void> _evaluateCompletion() async {
    if (_completedNotified) return;
    final YoutubePlayerController? ctrl = _videoController;
    if (ctrl == null) return;

    final bool ended = ctrl.value.playerState == PlayerState.ended;
    if (!ended && !(await _nearEnd(ctrl))) return;

    _completedNotified = true;
    _stateCheckTimer?.cancel();
    if (mounted) {
      setState(() {});
      if (!widget.completed) {
        widget.onCompleted();
      }
    }
  }

  Future<bool> _nearEnd(YoutubePlayerController ctrl) async {
    Duration duration = ctrl.value.metaData.duration;
    if (duration <= Duration.zero) {
      final double? d = await _safeDurationSeconds(ctrl);
      if (d == null || d <= 0) return false;
      duration = Duration(milliseconds: (d * 1000).truncate());
    }
    final double? position = await _safePositionSeconds(ctrl);
    if (position == null) return false;
    return Duration(milliseconds: (position * 1000).truncate()) >=
        duration - _endTolerance;
  }

  Future<double?> _safeDurationSeconds(YoutubePlayerController ctrl) async {
    try {
      return await ctrl.duration;
    } catch (_) {
      return null;
    }
  }

  Future<double?> _safePositionSeconds(YoutubePlayerController ctrl) async {
    try {
      return await ctrl.currentTime;
    } catch (_) {
      return null;
    }
  }

  @override
  void dispose() {
    _stateCheckTimer?.cancel();
    _videoController?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String? videoId = widget.videoId;
    final Duration unlockDuration =
        AppMotion.of(context, AppMotion.unlockReveal);
    final bool reduced = AppMotion.isReduced(context);

    final Widget? statusBanner;
    if (widget.completed) {
      statusBanner = Container(
        key: const ValueKey<String>('video_status_done'),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.spaceMd,
          vertical: AppSizes.spaceSm,
        ),
        decoration: BoxDecoration(
          color: AppColors.surfaceWarm,
          borderRadius: AppSizes.radius(AppSizes.radiusChip),
          border: Border.all(color: AppColors.ink, width: AppSizes.borderThin),
        ),
        child: const Text(
          '✓ Video selesai ditonton. Post-test sudah bisa dibuka.',
          style: AppTextStyles.labelMd,
        ),
      );
    } else if (_videoController != null) {
      statusBanner = Container(
        key: const ValueKey<String>('video_status_gate'),
        padding: const EdgeInsets.all(AppSizes.spaceSm),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppSizes.radius(AppSizes.radiusChip),
          border: Border.all(color: AppColors.ink, width: AppSizes.borderThin),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.accentYellow,
                borderRadius: AppSizes.radius(6),
                border: Border.all(
                  color: AppColors.ink,
                  width: AppSizes.borderHairline,
                ),
              ),
              child: const Icon(
                Icons.lock_clock_outlined,
                size: 16,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(width: AppSizes.spaceSm),
            Expanded(
              child: Text.rich(
                TextSpan(
                  text: 'Tonton video sampai selesai untuk membuka tombol ',
                  children: <InlineSpan>[
                    TextSpan(
                      text: '"Mulai post-test"',
                      style: AppTextStyles.labelSm.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const TextSpan(text: '.'),
                  ],
                ),
                style: AppTextStyles.labelSm,
              ),
            ),
          ],
        ),
      );
    } else {
      statusBanner = null;
    }

    return NeoLessonShell(
      eyebrow: 'Video pembelajaran',
      completedBadge: AnimatedSwitcher(
        duration: unlockDuration,
        switchInCurve: AppMotion.springSnap,
        switchOutCurve: AppMotion.easeOut,
        transitionBuilder: (Widget child, Animation<double> anim) {
          if (reduced) return child;
          return FadeTransition(
            opacity: anim,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.85, end: 1.0).animate(anim),
              child: child,
            ),
          );
        },
        child: widget.completed
            ? const Padding(
                key: ValueKey<bool>(true),
                padding: EdgeInsets.only(left: AppSizes.spaceSm),
                child: Pill(
                  label: 'Selesai',
                  icon: Icons.check_circle_outline,
                  background: AppColors.accentGreen,
                  bordered: true,
                ),
              )
            : const SizedBox.shrink(key: ValueKey<bool>(false)),
      ),
      child: videoId == null || videoId.isEmpty
          ? const _NoVideoPlaceholder()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (_videoController != null) ...<Widget>[
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWarm,
                      borderRadius: AppSizes.radius(AppSizes.radiusChip),
                      border: Border.all(
                        color: AppColors.ink,
                        width: AppSizes.borderThick,
                      ),
                      boxShadow: AppSizes.shadowSmall,
                    ),
                    child: ClipRRect(
                      borderRadius: AppSizes.radius(
                        AppSizes.radiusChip - AppSizes.borderThick,
                      ),
                      child: AspectRatio(
                        aspectRatio: 16 / 9,
                        child: Stack(
                          fit: StackFit.expand,
                          children: <Widget>[
                            const _PlayerLoadingBackdrop(),
                            YoutubePlayer(controller: _videoController!),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceMd),
                ],
                Text(widget.lessonTitle, style: AppTextStyles.titleMd),
                const SizedBox(height: AppSizes.spaceXs),
                Text(
                  widget.summary,
                  style: AppTextStyles.bodyMd.copyWith(
                    color: AppColors.inkMuted,
                  ),
                ),
                if (widget.completed && _videoController == null) ...<Widget>[
                  const SizedBox(height: AppSizes.spaceMd),
                  NeoButton(
                    expand: true,
                    compact: true,
                    color: AppColors.surfaceWarm,
                    shadowOffset: AppSizes.shadowSmallOffset,
                    icon: Icons.replay_rounded,
                    label: 'Ulangi video',
                    onPressed: _ulangiVideo,
                  ),
                ],
                if (statusBanner != null) ...<Widget>[
                  const SizedBox(height: AppSizes.spaceMd),
                  AnimatedSwitcher(
                    duration: unlockDuration,
                    switchInCurve: AppMotion.easeOut,
                    switchOutCurve: AppMotion.easeOut,
                    child: statusBanner,
                  ),
                ],
              ],
            ),
    );
  }
}

/// Kartu materi Neo-Brutalism putih bersih dengan stempel ikon kuning pop-art.
class NeoLessonShell extends StatelessWidget {
  const NeoLessonShell({
    super.key,
    required this.eyebrow,
    required this.child,
    this.completedBadge,
  });

  final String eyebrow;
  final Widget child;
  final Widget? completedBadge;

  @override
  Widget build(BuildContext context) {
    return NeoCard(
      color: AppColors.surface,
      padding: const EdgeInsets.all(AppSizes.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              ExcludeSemantics(
                child: Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.accentYellow,
                    borderRadius: AppSizes.radius(AppSizes.radiusChip),
                    border: Border.all(
                      color: AppColors.ink,
                      width: AppSizes.borderThin,
                    ),
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    size: 18,
                    color: AppColors.ink,
                  ),
                ),
              ),
              const SizedBox(width: AppSizes.spaceSm),
              Expanded(child: Text(eyebrow, style: AppTextStyles.titleMd)),
              if (completedBadge != null) completedBadge!,
            ],
          ),
          const SizedBox(height: AppSizes.spaceMd),
          child,
        ],
      ),
    );
  }
}

class _PlayerLoadingBackdrop extends StatelessWidget {
  const _PlayerLoadingBackdrop();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surfaceWarm,
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(
            Icons.ondemand_video_rounded,
            size: 36,
            color: AppColors.inkMuted,
          ),
          const SizedBox(height: AppSizes.spaceXs),
          Text(
            'Memuat video...',
            style: AppTextStyles.labelSm.copyWith(color: AppColors.inkMuted),
          ),
        ],
      ),
    );
  }
}

class _NoVideoPlaceholder extends StatelessWidget {
  const _NoVideoPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 132),
      padding: const EdgeInsets.all(AppSizes.spaceLg),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: AppSizes.radius(AppSizes.radiusChip),
        border: Border.all(color: AppColors.ink, width: AppSizes.borderThin),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          const Icon(
            Icons.video_library_outlined,
            size: 36,
            color: AppColors.ink,
          ),
          const SizedBox(height: AppSizes.spaceSm),
          Text(
            'Video belum ditautkan untuk konsep ini. Gunakan tombol '
            '"Tandai sudah dipelajari" di bawah.',
            style: AppTextStyles.bodyMd.copyWith(color: AppColors.inkMuted),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
