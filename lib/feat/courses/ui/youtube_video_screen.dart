import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import '../../../core/const/app_text_styles.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/utils/responsive_extension.dart';
import '../../../core/widgets/app_skeleton.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../data/course_continue.dart';
import '../data/models/course_lesson.dart';
import '../data/models/watch_coverage.dart';
import '../logic/courses_cubit.dart';
import 'course_navigation.dart';
import 'course_quiz_dialog.dart';
import 'course_strings.dart';
import 'widgets/course_motion.dart';
import 'widgets/coverage_bar.dart';
import 'widgets/watch_ring.dart';

const List<double> _playbackRates = [1, 1.25, 1.5, 2];

String _formatTime(int seconds) {
  final duration = Duration(seconds: seconds < 0 ? 0 : seconds);
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60);
  final rest = duration.inSeconds.remainder(60);
  final mm = minutes.toString().padLeft(2, '0');
  final ss = rest.toString().padLeft(2, '0');
  return hours > 0 ? '${hours.toString().padLeft(2, '0')}:$mm:$ss' : '$mm:$ss';
}

class YoutubeVideoScreen extends StatefulWidget {
  const YoutubeVideoScreen({
    super.key,
    required this.courseId,
    required this.levelId,
    required this.lesson,
  });

  final String courseId;
  final String levelId;
  final CourseLesson lesson;

  @override
  State<YoutubeVideoScreen> createState() => _YoutubeVideoScreenState();
}

class _YoutubeVideoScreenState extends State<YoutubeVideoScreen>
    with WidgetsBindingObserver {
  late final YoutubePlayerController _controller;
  late final CoursesCubit _cubit;
  late final WatchCoverage _coverage;
  late final Widget _player;
  final GlobalKey _surfaceKey = GlobalKey();
  final Stopwatch _clock = Stopwatch()..start();
  final ValueNotifier<int> _watched = ValueNotifier<int>(0);
  final ValueNotifier<double> _pos = ValueNotifier<double>(0);
  final ValueNotifier<int> _playUi = ValueNotifier<int>(0);
  Future<void> _saveChain = Future<void>.value();
  Timer? _hideTimer;
  Timer? _flashTimer;
  bool _controlsVisible = true;
  bool _ready = false;
  bool _fullscreen = false;
  bool _completed = false;
  bool _quizShowing = false;
  bool _quizPrompted = false;
  bool _dragging = false;
  bool _coverGone = false;
  double? _seekTarget;
  int _seekDeadlineMs = 0;
  int _lastTapMs = 0;
  Offset _lastTapAt = Offset.zero;
  bool _wasPlaying = false;
  int _lastPosMs = 0;
  int _lastClockMs = 0;
  int _lastSaveMs = 0;
  int _duration = 0;
  int _flashSide = 0;
  int _flashTick = 0;
  double _rate = 1;
  double _studySeconds = 0;

  CourseLesson get _lesson =>
      _cubit.lessonById(
        courseId: widget.courseId,
        levelId: widget.levelId,
        lessonId: widget.lesson.id,
      ) ??
      widget.lesson;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _cubit = context.read<CoursesCubit>();
    final lesson = _lesson;
    _coverage = lesson.coverage;
    _duration = lesson.durationSeconds;
    _watched.value = _coverage.seconds;
    final resume = lesson.resumeSeconds;
    final startAt = resume > 3 && (_duration == 0 || resume < _duration - 8)
        ? resume
        : 0;
    _lastPosMs = startAt * 1000;
    _pos.value = startAt.toDouble();
    _controller = YoutubePlayerController(
      initialVideoId: widget.lesson.videoId,
      flags: YoutubePlayerFlags(
        autoPlay: true,
        hideControls: true,
        disableDragSeek: true,
        controlsVisibleAtStart: false,
        enableCaption: true,
        startAt: startAt,
      ),
    )..addListener(_onPlayer);
    _player = YoutubePlayer(
      controller: _controller,
      aspectRatio: 16 / 9,
      showVideoProgressIndicator: false,
      onReady: _handleReady,
      onEnded: (_) => _handleEnded(),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _hideTimer?.cancel();
    _flashTimer?.cancel();
    if (_fullscreen) {
      SystemChrome.setPreferredOrientations(const []);
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
    _flushStudy();
    if (!_cubit.isClosed) unawaited(_save().then((_) => _cubit.flush()));
    _controller
      ..removeListener(_onPlayer)
      ..dispose();
    _watched.dispose();
    _pos.dispose();
    _playUi.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      unawaited(_save().then((_) => _cubit.flush()));
    }
  }

  void _handleReady() {
    if (!mounted) return;
    setState(() => _ready = true);
    _scheduleHide();
    Future<void>.delayed(const Duration(milliseconds: 520), () {
      if (mounted) setState(() => _coverGone = true);
    });
  }

  void _handleEnded() {
    final duration = _duration;
    if (duration > 0 && duration * 1000 - _lastPosMs < 5000) {
      if (_coverage.mark(_lastPosMs ~/ 1000, duration)) {
        _watched.value = _coverage.seconds;
      }
    }
    unawaited(_save());
    _maybePromptQuiz();
    if (mounted) setState(() => _controlsVisible = true);
  }

  void _onPlayer() {
    final value = _controller.value;
    final metaDuration = _controller.metadata.duration.inSeconds;
    if (metaDuration > 0) _duration = metaDuration;
    final posMs = value.position.inMilliseconds;
    final playing = value.playerState == PlayerState.playing;
    final nowMs = _clock.elapsedMilliseconds;

    if (playing && _wasPlaying) {
      final wallMs = nowMs - _lastClockMs;
      final deltaMs = posMs - _lastPosMs;
      if (deltaMs > 0 && deltaMs <= wallMs * _rate + 1500) {
        _advance(_lastPosMs, posMs, deltaMs / 1000 / _rate);
      }
    }
    if (_wasPlaying && !playing) {
      unawaited(_save());
      if (mounted && !_controlsVisible) {
        setState(() => _controlsVisible = true);
      }
    }
    _wasPlaying = playing;
    _lastPosMs = posMs;
    _lastClockMs = nowMs;

    final shownState = playing
        ? 1
        : value.playerState == PlayerState.buffering
        ? 2
        : 0;
    if (_playUi.value != shownState) _playUi.value = shownState;

    final posSec = posMs / 1000;
    final target = _seekTarget;
    if (target != null) {
      if ((posSec - target).abs() < 1.5 || nowMs > _seekDeadlineMs) {
        _seekTarget = null;
      }
    }
    if (_seekTarget == null && (posSec - _pos.value).abs() >= .2) {
      _pos.value = posSec;
    }

    if (playing &&
        !_dragging &&
        _controlsVisible &&
        (_hideTimer == null || !_hideTimer!.isActive)) {
      _scheduleHide();
    }
  }

  void _advance(int fromMs, int toMs, double realSeconds) {
    _studySeconds += realSeconds;
    if (_studySeconds >= 60) {
      final minutes = _studySeconds ~/ 60;
      _studySeconds -= minutes * 60;
      unawaited(_cubit.addStudyMinutes(minutes));
    }
    if (_coverage.mark(fromMs ~/ 1000, toMs ~/ 1000)) {
      _watched.value = _coverage.seconds;
      if (_clock.elapsedMilliseconds - _lastSaveMs >= 15000) {
        unawaited(_save());
      }
      _maybePromptQuiz();
    }
  }

  void _flushStudy() {
    final minutes = (_studySeconds / 60).round();
    _studySeconds = 0;
    if (minutes > 0 && !_cubit.isClosed) {
      unawaited(_cubit.addStudyMinutes(minutes));
    }
  }

  Future<void> _save() {
    _lastSaveMs = _clock.elapsedMilliseconds;
    final job = _saveChain.then((_) => _write());
    _saveChain = job.catchError((Object _) {});
    return job;
  }

  Future<void> _write() async {
    if (_cubit.isClosed) return;
    final duration = _duration > 0 ? _duration : widget.lesson.durationSeconds;
    var resume = _lastPosMs ~/ 1000;
    if (duration > 0 && resume >= duration - 5) resume = 0;
    try {
      await _cubit.recordPlayback(
        courseId: widget.courseId,
        levelId: widget.levelId,
        lessonId: widget.lesson.id,
        segments: _coverage.encode(),
        watchedSeconds: _coverage.seconds,
        resumeSeconds: resume,
        durationSeconds: duration,
      );
    } catch (error) {
      debugPrint('Could not save playback: $error');
    }
  }

  bool get _watchedEnough =>
      _duration > 0 && _coverage.seconds >= (_duration * .9).ceil();

  void _maybePromptQuiz() {
    if (_completed ||
        _quizShowing ||
        _quizPrompted ||
        _lesson.isCompleted ||
        !_watchedEnough) {
      return;
    }
    _quizShowing = true;
    _quizPrompted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _quizShowing = false;
        unawaited(_openQuizAfterSaving());
      }
    });
  }

  Future<void> _openQuizAfterSaving() async {
    if (_quizShowing || _completed) return;
    _quizShowing = true;
    _controller.pause();
    await _save();
    await _cubit.flush();
    if (!mounted) {
      _quizShowing = false;
      return;
    }
    try {
      final passed = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (context) => CourseQuizDialog(
          levelId: widget.levelId,
          lesson: _lesson,
          onSubmit: (score) => _cubit.submitLessonQuiz(
            courseId: widget.courseId,
            levelId: widget.levelId,
            lessonId: widget.lesson.id,
            scorePercent: score,
          ),
        ),
      );
      if (passed == true && mounted) {
        HapticFeedback.mediumImpact();
        setState(() => _completed = true);
      }
    } catch (error) {
      if (mounted) {
        AppSnackBar.show(context, '${CourseStrings.of(context).error} $error');
      }
    } finally {
      _quizShowing = false;
    }
  }

  void _scheduleHide() {
    _hideTimer?.cancel();
    if (_dragging) return;
    _hideTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted || !_controller.value.isPlaying) return;
      setState(() => _controlsVisible = false);
    });
  }

  void _showControls() {
    if (!_controlsVisible) setState(() => _controlsVisible = true);
    if (_controller.value.isPlaying) _scheduleHide();
  }

  void _toggleControls() {
    if (_controlsVisible) {
      _hideTimer?.cancel();
      setState(() => _controlsVisible = false);
    } else {
      _showControls();
    }
  }

  void _togglePlayback() {
    if (_controller.value.playerState == PlayerState.playing) {
      _controller.pause();
      _hideTimer?.cancel();
      setState(() => _controlsVisible = true);
    } else {
      _controller.play();
      _showControls();
    }
  }

  void _seekToSeconds(int seconds) {
    final max = _duration > 0 ? _duration : seconds;
    final target = seconds.clamp(0, max).toInt();
    _controller.seekTo(Duration(seconds: target));
    _lastPosMs = target * 1000;
    _lastClockMs = _clock.elapsedMilliseconds;
    // Show the new position immediately instead of waiting for the player.
    _seekTarget = target.toDouble();
    _seekDeadlineMs = _clock.elapsedMilliseconds + 1800;
    _pos.value = target.toDouble();
    _showControls();
  }

  void _seekBy(int delta) {
    _seekToSeconds(_pos.value.round() + delta);
  }

  void _dragStarted() {
    _dragging = true;
    _hideTimer?.cancel();
  }

  void _dragEnded() {
    _dragging = false;
    if (_controller.value.isPlaying) _scheduleHide();
  }

  /// Single taps react instantly (no double-tap wait); two quick taps seek.
  void _handleTap(Offset at, double width) {
    final now = _clock.elapsedMilliseconds;
    final isDouble = now - _lastTapMs < 280 && (at - _lastTapAt).distance < 90;
    _lastTapMs = isDouble ? 0 : now;
    _lastTapAt = at;
    if (isDouble) {
      _doubleTap(at.dx > width / 2);
    } else {
      _toggleControls();
    }
  }

  void _doubleTap(bool forward) {
    _seekBy(forward ? 10 : -10);
    HapticFeedback.selectionClick();
    _flashTimer?.cancel();
    setState(() {
      _flashSide = forward ? 1 : -1;
      _flashTick++;
    });
    _flashTimer = Timer(const Duration(milliseconds: 650), () {
      if (mounted) setState(() => _flashSide = 0);
    });
  }

  Future<void> _toggleFullscreen() async {
    if (_fullscreen) {
      await SystemChrome.setPreferredOrientations(const []);
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      if (mounted) setState(() => _fullscreen = false);
      return;
    }
    setState(() => _fullscreen = true);
    await SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  Widget _surface(bool fullscreen) {
    final palette = context.colors;
    final radius = fullscreen ? BorderRadius.zero : BorderRadius.circular(24.r);

    return Container(
      key: _surfaceKey,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: radius,
        boxShadow: fullscreen
            ? null
            : [
                BoxShadow(
                  color: palette.accent.withValues(alpha: .28),
                  blurRadius: 30.r,
                  offset: Offset(0, 14.h),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        clipBehavior: Clip.hardEdge,
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: LayoutBuilder(
            builder: (context, box) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  RepaintBoundary(child: AbsorbPointer(child: _player)),
                  if (!_coverGone)
                    IgnorePointer(
                    child: AnimatedOpacity(
                      opacity: _ready ? 0 : 1,
                      duration: const Duration(milliseconds: 450),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          const ColoredBox(color: Colors.black),
                          Image.network(
                            'https://img.youtube.com/vi/${widget.lesson.videoId}/hqdefault.jpg',
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const SizedBox.shrink(),
                          ),
                          Center(
                            child: AppSkeleton(
                              color: Colors.white24,
                              child: Container(
                                width: 64.r,
                                height: 64.r,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white24,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (d) => _handleTap(d.localPosition, box.maxWidth),
                    child: const SizedBox.expand(),
                  ),
                  _SeekFlash(side: _flashSide, tick: _flashTick),
                  Positioned.fill(
                    child: IgnorePointer(
                      ignoring: !_controlsVisible,
                      child: AnimatedOpacity(
                        opacity: _controlsVisible ? 1 : 0,
                        duration: const Duration(milliseconds: 220),
                        child: _buildControls(fullscreen),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildControls(bool fullscreen) {
    final strings = CourseStrings.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withValues(alpha: .7),
            Colors.transparent,
            Colors.transparent,
            Colors.black.withValues(alpha: .8),
          ],
          stops: const [0, .32, .6, 1],
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(14.w, 6.h, 6.w, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.lesson.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.fieldLabel(
                      context,
                    ).copyWith(color: Colors.white, fontSize: 12.sp),
                  ),
                ),
                IconButton(
                  onPressed: () => unawaited(_toggleFullscreen()),
                  tooltip: fullscreen
                      ? strings.exitFullScreen
                      : strings.fullScreen,
                  color: Colors.white,
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    fullscreen
                        ? SolarIconsOutline.minimize
                        : SolarIconsOutline.maximize,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          RepaintBoundary(
            child: ValueListenableBuilder<int>(
              valueListenable: _playUi,
              builder: (context, state, _) => _CenterControls(
                playing: state == 1,
                buffering: state == 2,
                onPlayPause: _togglePlayback,
                onBack: () => _seekBy(-10),
                onForward: () => _seekBy(10),
              ),
            ),
          ),
          const Spacer(),
          Padding(
            padding: EdgeInsets.fromLTRB(14.w, 0, 14.w, 8.h),
            child: _SeekBar(
              position: _pos,
              coverage: _coverage,
              revision: _watched,
              duration: () => _duration,
              onSeek: _seekToSeconds,
              onDragStart: _dragStarted,
              onDragEnd: _dragEnded,
              trailing: _SpeedMenu(
                value: _rate,
                onSelected: (rate) {
                  setState(() => _rate = rate);
                  _controller.setPlaybackRate(rate);
                  _showControls();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _panel() {
    final strings = CourseStrings.of(context);
    final palette = context.colors;
    final course = _cubit.courseById(widget.courseId);
    final level = course?.levels
        .where((item) => item.id == widget.levelId)
        .firstOrNull;

    return ValueListenableBuilder<int>(
      valueListenable: _watched,
      builder: (context, watched, _) {
        final lesson = _lesson;
        final duration = _duration > 0 ? _duration : lesson.durationSeconds;
        final fraction = duration > 0
            ? (watched / duration).clamp(0.0, 1.0).toDouble()
            : 0.0;
        final done = _completed || lesson.isCompleted;
        final ready = !done && duration > 0 && watched >= (duration * .9).ceil();
        final next = done && course != null
            ? nextLessonAfter(course, widget.levelId, widget.lesson.id)
            : null;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Reveal(
              index: 1,
              child: Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: [
                  _InfoPill(
                    icon: SolarIconsOutline.bookBookmark,
                    label: course?.title ?? strings.title,
                  ),
                  if (level != null)
                    _InfoPill(
                      icon: SolarIconsOutline.layers,
                      label: level.title,
                    ),
                ],
              ),
            ),
            SizedBox(height: 14.h),
            Reveal(
              index: 2,
              child: Text(
                widget.lesson.title,
                style: AppTextStyles.onboardingTitle(
                  context,
                ).copyWith(fontSize: 20.sp, height: 1.4),
              ),
            ),
            SizedBox(height: 16.h),
            Reveal(
              index: 3,
              child: Container(
                padding: EdgeInsets.all(16.r),
                decoration: BoxDecoration(
                  color: palette.card,
                  borderRadius: BorderRadius.circular(24.r),
                  border: Border.all(color: palette.border),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        WatchRing(
                          value: fraction,
                          size: 84,
                          stroke: 9,
                          child: Text(
                            '${(fraction * 100).round()}%',
                            style: AppTextStyles.fieldLabel(context).copyWith(
                              color: palette.accent,
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                done
                                    ? strings.completed
                                    : ready
                                    ? strings.quizReady
                                    : strings.lessonPlayerSubtitle,
                                style: AppTextStyles.fieldLabel(context)
                                    .copyWith(
                                      color: done || ready
                                          ? palette.accent
                                          : palette.text,
                                      fontSize: 15.sp,
                                    ),
                              ),
                              SizedBox(height: 6.h),
                              Text(
                                strings.watchedOf(
                                  watched ~/ 60,
                                  (duration / 60).ceil(),
                                ),
                                style: AppTextStyles.caption(
                                  context,
                                ).copyWith(fontSize: 12.sp),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    CoverageBar(
                      coverage: _coverage,
                      duration: duration,
                      revision: watched,
                      height: 10,
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      strings.coverageHint,
                      style: AppTextStyles.caption(
                        context,
                      ).copyWith(fontSize: 11.sp),
                    ),
                  ],
                ),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 320),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: ready
                  ? Padding(
                      padding: EdgeInsets.only(top: 14.h),
                      child: _ActionButton(
                        icon: SolarIconsBold.questionCircle,
                        label: strings.takeQuiz,
                        onTap: _openQuizAfterSaving,
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
            if (done)
              Padding(
                padding: EdgeInsets.only(top: 14.h),
                child: _Celebration(
                  title: strings.lessonDone,
                  caption:
                      '${strings.quizScore}: ${lesson.bestQuizPercent > 0 ? lesson.bestQuizPercent : 100}%',
                ),
              ),
            if (next != null)
              Padding(
                padding: EdgeInsets.only(top: 12.h),
                child: _ActionButton(
                  icon: SolarIconsBold.play,
                  label: '${strings.nextLesson} · ${next.lesson.title}',
                  onTap: () => openLesson(
                    context,
                    courseId: widget.courseId,
                    levelId: next.level.id,
                    lesson: next.lesson,
                    replace: true,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = CourseStrings.of(context);

    return PopScope(
      canPop: !_fullscreen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _fullscreen) unawaited(_toggleFullscreen());
      },
      child: Scaffold(
        backgroundColor: _fullscreen ? Colors.black : palette.background,
        appBar: _fullscreen
            ? null
            : AppBar(
                backgroundColor: palette.background,
                surfaceTintColor: Colors.transparent,
                elevation: 0,
                foregroundColor: palette.text,
                title: Text(
                  strings.lessonPlayer,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.fieldLabel(
                    context,
                  ).copyWith(fontSize: 15.sp),
                ),
              ),
        body: _fullscreen
            ? Center(child: _surface(true))
            : SafeArea(
                top: false,
                child: AdaptiveContentWrapper(
                  maxWidth: 860,
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 30.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Reveal(dy: 10, child: _surface(false)),
                        SizedBox(height: 18.h),
                        _panel(),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _SeekBar extends StatefulWidget {
  const _SeekBar({
    required this.position,
    required this.coverage,
    required this.revision,
    required this.duration,
    required this.onSeek,
    required this.onDragStart,
    required this.onDragEnd,
    required this.trailing,
  });

  final ValueListenable<double> position;
  final WatchCoverage coverage;
  final ValueListenable<int> revision;
  final int Function() duration;
  final ValueChanged<int> onSeek;
  final VoidCallback onDragStart;
  final VoidCallback onDragEnd;
  final Widget trailing;

  @override
  State<_SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends State<_SeekBar> {
  double? _drag;

  double _fraction(double dx, double width) =>
      width <= 0 ? 0 : (dx / width).clamp(0.0, 1.0).toDouble();

  TextStyle _timeStyle() => AppTextStyles.caption(
    context,
  ).copyWith(color: Colors.white, fontSize: 11.sp);

  void _startDrag(double dx, double width) {
    HapticFeedback.selectionClick();
    widget.onDragStart();
    setState(() => _drag = _fraction(dx, width));
  }

  void _updateDrag(double dx, double width) {
    final next = _fraction(dx, width);
    if (_drag != null && (next - _drag!).abs() < .0005) return;
    setState(() => _drag = next);
  }

  void _endDrag(int duration) {
    final f = _drag;
    setState(() => _drag = null);
    widget.onDragEnd();
    if (f != null && duration > 0) widget.onSeek((f * duration).round());
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.colors.accent;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: LayoutBuilder(
        builder: (context, box) {
          final width = box.maxWidth;
          return ValueListenableBuilder<double>(
            valueListenable: widget.position,
            builder: (context, position, _) {
              return ValueListenableBuilder<int>(
                valueListenable: widget.revision,
                builder: (context, revision, _) {
                  final duration = widget.duration();
                  final shown = _drag != null ? _drag! * duration : position;
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onHorizontalDragStart: (d) =>
                            _startDrag(d.localPosition.dx, width),
                        onHorizontalDragUpdate: (d) =>
                            _updateDrag(d.localPosition.dx, width),
                        onHorizontalDragEnd: (_) => _endDrag(duration),
                        onHorizontalDragCancel: () {
                          if (_drag != null) _endDrag(duration);
                        },
                        onTapUp: (d) {
                          if (duration > 0) {
                            HapticFeedback.selectionClick();
                            widget.onSeek(
                              (_fraction(d.localPosition.dx, width) * duration)
                                  .round(),
                            );
                          }
                        },
                        child: SizedBox(
                          height: 38.h,
                          width: double.infinity,
                          child: Center(
                            child: RepaintBoundary(
                              child: SizedBox(
                                height: 5.h,
                                width: double.infinity,
                                child: CustomPaint(
                                  painter: CoveragePainter(
                                    coverage: widget.coverage,
                                    duration: duration,
                                    revision: revision,
                                    color: accent,
                                    track: Colors.white.withValues(alpha: .28),
                                    position: shown,
                                    thumbScale: _drag != null ? 1.5 : 1,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          Text(_formatTime(shown.round()), style: _timeStyle()),
                          const Spacer(),
                          widget.trailing,
                          SizedBox(width: 8.w),
                          Text(_formatTime(duration), style: _timeStyle()),
                        ],
                      ),
                    ],
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _SeekFlash extends StatelessWidget {
  const _SeekFlash({required this.side, required this.tick});

  final int side;
  final int tick;

  @override
  Widget build(BuildContext context) {
    if (side == 0) return const SizedBox.shrink();
    return IgnorePointer(
      child: Align(
        alignment: Alignment(side < 0 ? -.6 : .6, 0),
        child: TweenAnimationBuilder<double>(
          key: ValueKey(tick),
          tween: Tween<double>(begin: 0, end: 1),
          duration: const Duration(milliseconds: 600),
          builder: (context, t, _) {
            final opacity = math.sin(math.pi * t).clamp(0.0, 1.0).toDouble();
            return Opacity(
              opacity: opacity,
              child: Transform.scale(
                scale: .8 + .4 * t,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 12.h,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: .5),
                    borderRadius: BorderRadius.circular(40.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        side < 0
                            ? SolarIconsBold.rewind10SecondsBack
                            : SolarIconsBold.rewind10SecondsForward,
                        color: Colors.white,
                        size: 22.r,
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        '10',
                        style: AppTextStyles.fieldLabel(
                          context,
                        ).copyWith(color: Colors.white, fontSize: 14.sp),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CenterControls extends StatelessWidget {
  const _CenterControls({
    required this.playing,
    required this.buffering,
    required this.onPlayPause,
    required this.onBack,
    required this.onForward,
  });

  final bool playing;
  final bool buffering;
  final VoidCallback onPlayPause;
  final VoidCallback onBack;
  final VoidCallback onForward;

  @override
  Widget build(BuildContext context) {
    final accent = context.colors.accent;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _SeekButton(icon: SolarIconsBold.rewind10SecondsBack, onTap: onBack),
        SizedBox(width: 24.w),
        Pressable(
          onTap: onPlayPause,
          child: Container(
            width: 62.r,
            height: 62.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accent,
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: .5),
                  blurRadius: 22.r,
                ),
              ],
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              transitionBuilder: (child, a) =>
                  ScaleTransition(scale: a, child: child),
              child: buffering
                  ? Padding(
                      key: const ValueKey('buffer'),
                      padding: EdgeInsets.all(14.r),
                      child: const SkeletonPill(
                        width: 28,
                        height: 16,
                        color: Colors.white38,
                      ),
                    )
                  : Icon(
                      playing ? SolarIconsBold.pause : SolarIconsBold.play,
                      key: ValueKey(playing),
                      color: Colors.white,
                      size: 30.r,
                    ),
            ),
          ),
        ),
        SizedBox(width: 24.w),
        _SeekButton(
          icon: SolarIconsBold.rewind10SecondsForward,
          onTap: onForward,
        ),
      ],
    );
  }
}

class _SeekButton extends StatelessWidget {
  const _SeekButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(11.r),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.black.withValues(alpha: .42),
        ),
        child: Icon(icon, color: Colors.white, size: 23.r),
      ),
    );
  }
}

class _SpeedMenu extends StatelessWidget {
  const _SpeedMenu({required this.value, required this.onSelected});

  final double value;
  final ValueChanged<double> onSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<double>(
      initialValue: value,
      onSelected: onSelected,
      color: context.colors.card,
      itemBuilder: (_) => [
        for (final rate in _playbackRates)
          PopupMenuItem<double>(value: rate, child: Text('${rate}x')),
      ],
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: .42),
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Text(
          '${value}x',
          style: AppTextStyles.fieldLabel(
            context,
          ).copyWith(color: Colors.white, fontSize: 11.sp),
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 7.h),
      decoration: BoxDecoration(
        color: palette.accent.withValues(alpha: .09),
        borderRadius: BorderRadius.circular(30.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15.r, color: palette.accent),
          SizedBox(width: 6.w),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption(
                context,
              ).copyWith(color: palette.accent, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final deep = Color.lerp(palette.accent, Colors.black, .3) ?? palette.accent;
    return Pressable(
      onTap: onTap,
      child: Container(
        height: 56.h,
        padding: EdgeInsets.symmetric(horizontal: 18.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(100.r),
          gradient: LinearGradient(colors: [palette.accent, deep]),
          boxShadow: [
            BoxShadow(
              color: palette.accent.withValues(alpha: .34),
              blurRadius: 20.r,
              offset: Offset(0, 8.h),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 20.r),
            SizedBox(width: 10.w),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.fieldLabel(
                  context,
                ).copyWith(color: Colors.white, fontSize: 14.sp),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Celebration extends StatelessWidget {
  const _Celebration({required this.title, required this.caption});

  final String title;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: .85, end: 1),
      duration: const Duration(milliseconds: 700),
      curve: Curves.elasticOut,
      builder: (context, scale, child) => Opacity(
        opacity: ((scale - .85) / .15).clamp(0.0, 1.0).toDouble(),
        child: Transform.scale(scale: scale, child: child),
      ),
      child: Container(
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: palette.accent.withValues(alpha: .09),
          borderRadius: BorderRadius.circular(22.r),
          border: Border.all(color: palette.accent.withValues(alpha: .3)),
        ),
        child: Row(
          children: [
            Container(
              width: 46.r,
              height: 46.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: palette.accent,
              ),
              child: Icon(
                SolarIconsBold.verifiedCheck,
                color: Colors.white,
                size: 26.r,
              ),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.fieldLabel(
                      context,
                    ).copyWith(fontSize: 15.sp, color: palette.text),
                  ),
                  SizedBox(height: 2.h),
                  Text(caption, style: AppTextStyles.caption(context)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
