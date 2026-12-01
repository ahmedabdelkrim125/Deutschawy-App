import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import '../../../core/const/app_text_styles.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/utils/responsive_extension.dart';
import '../data/models/course_lesson.dart';
import '../logic/courses_cubit.dart';
import 'course_strings.dart';
import 'course_quiz_dialog.dart';

const List<double> _playbackRates = [1, 1.25, 1.5, 2];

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

class _YoutubeVideoScreenState extends State<YoutubeVideoScreen> {
  late final YoutubePlayerController _controller;
  Timer? _hideTimer;
  bool _controlsVisible = true;
  bool _completionSent = false;
  bool _quizPromptShowing = false;
  bool _autoQuizPrompted = false;
  bool _isFullscreen = false;
  int _maxWatchedSeconds = 0;
  int _lastPositionSeconds = 0;
  int _lastSavedSeconds = 0;
  int _lastSavedDurationSeconds = 0;
  Future<bool>? _pendingProgressWrite;
  DateTime _lastProgressAt = DateTime.now();
  int? _scrubPreview;
  int _lastDurationSeconds = 0;
  double _playbackRate = 1;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController(
      initialVideoId: widget.lesson.videoId,
      flags: const YoutubePlayerFlags(
        autoPlay: true,
        hideControls: true,
        disableDragSeek: true,
        controlsVisibleAtStart: false,
        enableCaption: true,
      ),
    )..addListener(_onPlayerChanged);
    _lastDurationSeconds = widget.lesson.durationSeconds;
    _maxWatchedSeconds = widget.lesson.watchedSeconds;
    _lastSavedSeconds = widget.lesson.watchedSeconds;
    _lastSavedDurationSeconds = widget.lesson.durationSeconds;
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    if (_isFullscreen) {
      SystemChrome.setPreferredOrientations(const []);
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
    _controller
      ..removeListener(_onPlayerChanged)
      ..dispose();
    super.dispose();
  }

  int get _durationSeconds {
    final metadataSeconds = _controller.metadata.duration.inSeconds;
    return _lastDurationSeconds > 0 ? _lastDurationSeconds : metadataSeconds;
  }

  int get _positionSeconds =>
      _scrubPreview ?? _controller.value.position.inSeconds;

  CourseLesson get _currentLesson =>
      context.read<CoursesCubit>().lessonById(
        courseId: widget.courseId,
        levelId: widget.levelId,
        lessonId: widget.lesson.id,
      ) ??
      widget.lesson;

  void _onPlayerChanged() {
    final now = DateTime.now();
    final duration = _controller.metadata.duration.inSeconds;
    if (duration > 0 && duration != _lastDurationSeconds) {
      _lastDurationSeconds = duration;
    }
    final position = _controller.value.position.inSeconds;
    var wasForwardSeek = false;
    if (_controller.value.playerState == PlayerState.playing) {
      final elapsed = now.difference(_lastProgressAt).inSeconds.clamp(1, 10);
      final allowedAdvance = elapsed + 2;
      final advance = position - _lastPositionSeconds;
      if (advance > allowedAdvance &&
          position > _maxWatchedSeconds + allowedAdvance) {
        _controller.seekTo(Duration(seconds: _maxWatchedSeconds));
        _lastPositionSeconds = _maxWatchedSeconds;
        wasForwardSeek = true;
      } else if (advance > 0 &&
          position <= _maxWatchedSeconds + allowedAdvance) {
        _maxWatchedSeconds = position > _maxWatchedSeconds
            ? position
            : _maxWatchedSeconds;
        unawaited(_persistWatchProgress());
      }
    }
    if (!wasForwardSeek) _lastPositionSeconds = position;
    _lastProgressAt = now;
    _maybePromptQuiz();
    if (_controller.value.playerState == PlayerState.playing &&
        _controlsVisible &&
        (_hideTimer == null || !_hideTimer!.isActive)) {
      _scheduleHide();
    }
    if (mounted) setState(() {});
  }

  void _scheduleHide() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted || !_controller.value.isPlaying) return;
      setState(() => _controlsVisible = false);
    });
  }

  void _showControls() {
    setState(() => _controlsVisible = true);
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

  void _seek(int offsetSeconds) {
    final max = _durationSeconds;
    final next = (_controller.value.position.inSeconds + offsetSeconds)
        .clamp(0, _maxWatchedSeconds.clamp(0, max > 0 ? max : 0))
        .toInt();
    _seekTo(Duration(seconds: next));
    _showControls();
  }

  void _seekTo(Duration position) {
    final allowedPosition = position.inSeconds
        .clamp(0, _maxWatchedSeconds)
        .toInt();
    final wasPlaying = _controller.value.playerState == PlayerState.playing;
    _controller.seekTo(Duration(seconds: allowedPosition));
    if (!wasPlaying) _controller.pause();
  }

  Future<bool> _persistWatchProgress({bool force = false}) async {
    final pending = _pendingProgressWrite;
    if (pending != null) {
      final saved = await pending;
      if (!saved) return false;
      if (_maxWatchedSeconds > _lastSavedSeconds ||
          _durationSeconds > _lastSavedDurationSeconds) {
        return _persistWatchProgress(force: true);
      }
      return true;
    }
    if (_maxWatchedSeconds <= _lastSavedSeconds &&
        _durationSeconds <= _lastSavedDurationSeconds) {
      return true;
    }
    if (!force &&
        _maxWatchedSeconds - _lastSavedSeconds < 5 &&
        _durationSeconds <= _lastSavedDurationSeconds) {
      return true;
    }

    final targetSeconds = _maxWatchedSeconds;
    final targetDuration = _durationSeconds;
    final write = _storeProgress(targetSeconds, targetDuration);
    _pendingProgressWrite = write;
    final saved = await write;
    _pendingProgressWrite = null;
    if (saved) {
      _lastSavedSeconds = targetSeconds;
      _lastSavedDurationSeconds = targetDuration;
      if (_maxWatchedSeconds > targetSeconds ||
          _durationSeconds > targetDuration) {
        return _persistWatchProgress(force: true);
      }
    }
    return saved;
  }

  Future<bool> _storeProgress(int watchedSeconds, int durationSeconds) async {
    try {
      await context.read<CoursesCubit>().recordWatchProgress(
        courseId: widget.courseId,
        levelId: widget.levelId,
        lessonId: widget.lesson.id,
        watchedSeconds: watchedSeconds,
        durationSeconds: durationSeconds,
      );
      return true;
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${CourseStrings.of(context).error} $error')),
        );
      }
      return false;
    }
  }

  void _maybePromptQuiz() {
    final currentLesson = _currentLesson;
    if (_completionSent ||
        _quizPromptShowing ||
        _autoQuizPrompted ||
        currentLesson.isCompleted ||
        _durationSeconds <= 0 ||
        _maxWatchedSeconds < (_durationSeconds * .9).ceil()) {
      return;
    }
    _quizPromptShowing = true;
    _autoQuizPrompted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _openQuizAfterSavingProgress();
    });
  }

  Future<void> _openQuizAfterSavingProgress() async {
    final saved = await _persistWatchProgress(force: true);
    if (!saved) _quizPromptShowing = false;
    if (mounted && saved) await _openQuiz();
  }

  Future<void> _openQuiz() async {
    if (!mounted || _completionSent) return;
    try {
      final passed = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (context) => CourseQuizDialog(
          levelId: widget.levelId,
          lesson: _currentLesson,
          onSubmit: (score) => context.read<CoursesCubit>().submitLessonQuiz(
            courseId: widget.courseId,
            levelId: widget.levelId,
            lessonId: widget.lesson.id,
            scorePercent: score,
          ),
        ),
      );
      if (passed == true && mounted) {
        _completionSent = true;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(CourseStrings.of(context).completed)),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${CourseStrings.of(context).error} $error')),
        );
      }
    } finally {
      _quizPromptShowing = false;
    }
  }

  String _formatTime(int seconds) {
    final duration = Duration(seconds: seconds);
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final remainderSeconds = duration.inSeconds.remainder(60);
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${remainderSeconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${remainderSeconds.toString().padLeft(2, '0')}';
  }

  Future<void> _toggleFullscreen() async {
    if (_isFullscreen) {
      await SystemChrome.setPreferredOrientations(const []);
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      if (mounted) setState(() => _isFullscreen = false);
      return;
    }

    setState(() => _isFullscreen = true);
    await SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  Widget _videoSurface(BuildContext context, {required bool fullscreen}) {
    final palette = context.colors;
    final duration = _durationSeconds;
    final max = duration > 0 ? duration : 1;
    final position = _positionSeconds
        .clamp(0, _maxWatchedSeconds.clamp(0, max))
        .toInt();
    final isPlaying = _controller.value.playerState == PlayerState.playing;

    return Container(
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: fullscreen
            ? BorderRadius.zero
            : BorderRadius.circular(22.r),
        boxShadow: fullscreen
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .13),
                  blurRadius: 24.r,
                  offset: Offset(0, 10.h),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: fullscreen
            ? BorderRadius.zero
            : BorderRadius.circular(22.r),
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: Stack(
            fit: StackFit.expand,
            children: [
              AbsorbPointer(
                absorbing: true,
                child: YoutubePlayer(
                  controller: _controller,
                  aspectRatio: 16 / 9,
                  controlsTimeOut: const Duration(seconds: 3),
                  showVideoProgressIndicator: false,
                  onReady: _scheduleHide,
                  onEnded: (_) {
                    if (_durationSeconds > 0 &&
                        _maxWatchedSeconds >= (_durationSeconds * .9).ceil()) {
                      unawaited(_persistWatchProgress(force: true));
                      _maybePromptQuiz();
                    }
                  },
                ),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _toggleControls,
                child: const SizedBox.expand(),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  ignoring: !_controlsVisible,
                  child: AnimatedOpacity(
                    opacity: _controlsVisible ? 1 : 0,
                    duration: const Duration(milliseconds: 220),
                    child: ColoredBox(
                      color: Colors.black.withValues(alpha: .48),
                      child: Column(
                        children: [
                          _VideoTopLine(
                            title: widget.lesson.title,
                            fullscreen: fullscreen,
                            onToggleFullscreen: () =>
                                unawaited(_toggleFullscreen()),
                          ),
                          const Spacer(),
                          _CenterControls(
                            isPlaying: isPlaying,
                            onPlayPause: _togglePlayback,
                            onBack: () => _seek(-10),
                            onForward: () => _seek(10),
                          ),
                          const Spacer(),
                          Padding(
                            padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 8.h),
                            child: Column(
                              children: [
                                SliderTheme(
                                  data: SliderTheme.of(context).copyWith(
                                    activeTrackColor: palette.accent,
                                    inactiveTrackColor: Colors.white.withValues(
                                      alpha: .34,
                                    ),
                                    thumbColor: palette.accent,
                                    overlayColor: palette.accent.withValues(
                                      alpha: .18,
                                    ),
                                    trackHeight: 3.h,
                                    thumbShape: RoundSliderThumbShape(
                                      enabledThumbRadius: 6.r,
                                    ),
                                  ),
                                  child: Slider(
                                    value: position.toDouble(),
                                    min: 0,
                                    max: max.toDouble(),
                                    onChangeStart: (_) => _hideTimer?.cancel(),
                                    onChanged: (value) => setState(
                                      () => _scrubPreview = value.round(),
                                    ),
                                    onChangeEnd: (value) {
                                      _seekTo(Duration(seconds: value.round()));
                                      setState(() => _scrubPreview = null);
                                      _showControls();
                                    },
                                  ),
                                ),
                                Row(
                                  children: [
                                    Text(
                                      _formatTime(position),
                                      style: _timeStyle(),
                                    ),
                                    const Spacer(),
                                    _SpeedMenu(
                                      value: _playbackRate,
                                      onSelected: (rate) {
                                        setState(() => _playbackRate = rate);
                                        _controller.setPlaybackRate(rate);
                                        _showControls();
                                      },
                                    ),
                                    SizedBox(width: 8.w),
                                    Text(
                                      _formatTime(duration),
                                      style: _timeStyle(),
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
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = CourseStrings.of(context);
    final duration = _durationSeconds;
    final currentLesson = _currentLesson;
    final course = context.read<CoursesCubit>().courseById(widget.courseId);
    final level = course?.levels
        .where((item) => item.id == widget.levelId)
        .firstOrNull;
    final watchedProgress = duration > 0
        ? (_maxWatchedSeconds / duration).clamp(0.0, 1.0)
        : 0.0;

    return PopScope(
      canPop: !_isFullscreen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _isFullscreen) unawaited(_toggleFullscreen());
      },
      child: Scaffold(
        backgroundColor: _isFullscreen ? Colors.black : palette.background,
        appBar: _isFullscreen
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
        body: _isFullscreen
            ? Center(child: _videoSurface(context, fullscreen: true))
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
                        _videoSurface(context, fullscreen: false),
                        SizedBox(height: 16.h),
                        Container(
                          padding: EdgeInsets.all(18.r),
                          decoration: BoxDecoration(
                            color: palette.card,
                            borderRadius: BorderRadius.circular(22.r),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: .045),
                                blurRadius: 18.r,
                                offset: Offset(0, 6.h),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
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
                              SizedBox(height: 14.h),
                              Text(
                                widget.lesson.title,
                                style: AppTextStyles.cardTitle(context)
                                    .copyWith(
                                      color: palette.text,
                                      fontSize: 20.sp,
                                    ),
                              ),
                              SizedBox(height: 8.h),
                              Text(
                                currentLesson.isCompleted
                                    ? strings.completed
                                    : strings.lessonPlayerSubtitle,
                                style: AppTextStyles.caption(context).copyWith(
                                  color: currentLesson.isCompleted
                                      ? palette.accent
                                      : palette.textSecondary,
                                ),
                              ),
                              SizedBox(height: 18.h),
                              Row(
                                children: [
                                  Icon(
                                    SolarIconsOutline.playCircle,
                                    size: 19.r,
                                    color: palette.accent,
                                  ),
                                  SizedBox(width: 7.w),
                                  Text(
                                    '${(_maxWatchedSeconds / 60).floor()} ${strings.minutesWatched}',
                                    style: AppTextStyles.caption(
                                      context,
                                    ).copyWith(color: palette.textSecondary),
                                  ),
                                  const Spacer(),
                                  Text(
                                    '${(watchedProgress * 100).round()}%',
                                    style: AppTextStyles.fieldLabel(context)
                                        .copyWith(
                                          color: palette.accent,
                                          fontSize: 13.sp,
                                        ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 8.h),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10.r),
                                child: LinearProgressIndicator(
                                  value: watchedProgress,
                                  minHeight: 7.h,
                                  backgroundColor: palette.accent.withValues(
                                    alpha: .12,
                                  ),
                                  valueColor: AlwaysStoppedAnimation(
                                    palette.accent,
                                  ),
                                ),
                              ),
                              if (duration == 0) ...[
                                SizedBox(height: 14.h),
                                Row(
                                  children: [
                                    SizedBox(
                                      width: 16.r,
                                      height: 16.r,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: palette.accent,
                                      ),
                                    ),
                                    SizedBox(width: 9.w),
                                    Text(
                                      strings.preparingVideo,
                                      style: AppTextStyles.caption(context),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (duration > 0 &&
                            _maxWatchedSeconds >= (duration * .9).ceil() &&
                            !currentLesson.isCompleted) ...[
                          SizedBox(height: 14.h),
                          SizedBox(
                            height: 54.h,
                            child: FilledButton.icon(
                              onPressed: _openQuizAfterSavingProgress,
                              icon: const Icon(SolarIconsBold.questionCircle),
                              label: Text(strings.takeQuiz),
                              style: FilledButton.styleFrom(
                                backgroundColor: palette.accent,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(17.r),
                                ),
                              ),
                            ),
                          ),
                        ],
                        if (currentLesson.isCompleted)
                          Container(
                            margin: EdgeInsets.only(top: 14.h),
                            padding: EdgeInsets.all(15.r),
                            decoration: BoxDecoration(
                              color: palette.accent.withValues(alpha: .09),
                              borderRadius: BorderRadius.circular(17.r),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  SolarIconsBold.verifiedCheck,
                                  color: palette.accent,
                                  size: 22.r,
                                ),
                                SizedBox(width: 9.w),
                                Expanded(
                                  child: Text(
                                    '${strings.quizPassed} · ${strings.quizScore}: ${currentLesson.bestQuizPercent}%',
                                    style: AppTextStyles.caption(
                                      context,
                                    ).copyWith(color: palette.text),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  TextStyle _timeStyle() => AppTextStyles.caption(
    context,
  ).copyWith(color: Colors.white, fontSize: 11.sp);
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
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption(
              context,
            ).copyWith(color: palette.accent, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _VideoTopLine extends StatelessWidget {
  const _VideoTopLine({
    required this.title,
    required this.fullscreen,
    required this.onToggleFullscreen,
  });

  final String title;
  final bool fullscreen;
  final VoidCallback onToggleFullscreen;

  @override
  Widget build(BuildContext context) {
    final strings = CourseStrings.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(12.w, 4.h, 6.w, 0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.fieldLabel(
                context,
              ).copyWith(color: Colors.white, fontSize: 12.sp),
            ),
          ),
          IconButton(
            onPressed: onToggleFullscreen,
            tooltip: fullscreen ? strings.exitFullScreen : strings.fullScreen,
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
    );
  }
}

class _CenterControls extends StatelessWidget {
  const _CenterControls({
    required this.isPlaying,
    required this.onPlayPause,
    required this.onBack,
    required this.onForward,
  });

  final bool isPlaying;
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
        SizedBox(width: 22.w),
        Material(
          color: accent,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPlayPause,
            child: Padding(
              padding: EdgeInsets.all(13.r),
              child: Icon(
                isPlaying ? SolarIconsBold.pause : SolarIconsBold.play,
                color: Colors.white,
                size: 30.r,
              ),
            ),
          ),
        ),
        SizedBox(width: 22.w),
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
    return Material(
      color: Colors.black.withValues(alpha: .42),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(11.r),
          child: Icon(icon, color: Colors.white, size: 23.r),
        ),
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
        padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.h),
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
