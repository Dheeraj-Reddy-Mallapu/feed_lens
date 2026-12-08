import 'dart:async';

import 'package:feed_lens/app/theme/app_theme.dart';
import 'package:feed_lens/features/tts/bloc/tts_cubit.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class TtsFocusOverlay extends StatefulWidget {
  const TtsFocusOverlay({
    super.key,
    required this.onOpenArticle,
  });

  final void Function(String articleId, String examId) onOpenArticle;

  @override
  State<TtsFocusOverlay> createState() => _TtsFocusOverlayState();
}

class _TtsFocusOverlayState extends State<TtsFocusOverlay>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  final Map<int, GlobalKey> _lineKeys = {};
  late final AnimationController _overlayAnim;
  late final Animation<Offset> _slideAnim;
  late final Animation<double> _fadeAnim;

  bool _userScrolling = false;
  bool _showVoicePicker = false;
  bool _isVisible = false;
  Timer? _resumeAutoFollowTimer;

  @override
  void initState() {
    super.initState();
    _overlayAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
      reverseDuration: const Duration(milliseconds: 220),
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.16),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _overlayAnim,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      ),
    );
    _fadeAnim = CurvedAnimation(
      parent: _overlayAnim,
      curve: Curves.easeOut,
      reverseCurve: Curves.easeIn,
    );

    _overlayAnim.addStatusListener((status) {
      if (status == AnimationStatus.dismissed && mounted) {
        setState(() {
          _isVisible = false;
          _showVoicePicker = false;
        });
      }
    });

    final initialState = context.read<TtsCubit>().state;
    if (initialState.hasActiveSession && initialState.isOverlayOpen) {
      _isVisible = true;
      _overlayAnim.value = 1.0;
    }
  }

  GlobalKey _keyForIndex(int index) =>
      _lineKeys.putIfAbsent(index, GlobalKey.new);

  void _syncOverlayVisibility(TtsState state) {
    final shouldShow = state.hasActiveSession && state.isOverlayOpen;
    if (shouldShow) {
      if (!_isVisible) {
        setState(() => _isVisible = true);
      }
      _overlayAnim.forward();
    } else if (_isVisible) {
      _overlayAnim.reverse();
    }
  }

  Future<void> _scrollToLine(
    int index, {
    bool force = false,
    int? totalSegments,
  }) async {
    if (_userScrolling && !force) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final ctx = _lineKeys[index]?.currentContext;
      if (ctx != null && ctx.mounted) {
        await Scrollable.ensureVisible(
          ctx,
          alignment: 0.36,
          duration: const Duration(milliseconds: 380),
          curve: Curves.easeInOutCubic,
        );
        return;
      }

      if (!_scrollController.hasClients) return;
      final pos = _scrollController.position;
      final denom =
          (totalSegments != null && totalSegments > 1) ? totalSegments - 1 : 1;
      final ratio = (index / denom).clamp(0.0, 1.0);
      await _scrollController.animateTo(
        (ratio * pos.maxScrollExtent).clamp(0.0, pos.maxScrollExtent),
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
      if (!mounted) return;

      // In case uneven paragraph heights placed the target slightly off-screen,
      // converge toward its mounted neighbors using binary-bounded steps.
      for (var attempt = 0; attempt < 4; attempt++) {
        if (!mounted || !_scrollController.hasClients) return;
        final mountedCtx = _lineKeys[index]?.currentContext;
        if (mountedCtx != null && mountedCtx.mounted) {
          await Scrollable.ensureVisible(
            mountedCtx,
            alignment: 0.36,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
          );
          return;
        }
        final mountedIndices = _lineKeys.entries
            .where((e) => e.value.currentContext?.mounted == true)
            .map((e) => e.key)
            .toList();
        if (mountedIndices.isEmpty) return;
        mountedIndices.sort();
        final currentPos = _scrollController.position;
        final step = currentPos.viewportDimension * 0.75;
        final nextOffset = index < mountedIndices.first
            ? (currentPos.pixels - step).clamp(0.0, currentPos.maxScrollExtent)
            : (index > mountedIndices.last
                ? (currentPos.pixels + step)
                    .clamp(0.0, currentPos.maxScrollExtent)
                : currentPos.pixels);
        if ((nextOffset - currentPos.pixels).abs() < 1.0) break;
        _scrollController.jumpTo(nextOffset);
        await WidgetsBinding.instance.endOfFrame;
      }
    });
  }

  void _onUserScroll() {
    if (!_userScrolling) {
      setState(() => _userScrolling = true);
    }
    _resumeAutoFollowTimer?.cancel();
    _resumeAutoFollowTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) {
        setState(() => _userScrolling = false);
      }
    });
  }

  @override
  void dispose() {
    _resumeAutoFollowTimer?.cancel();
    _overlayAnim.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TtsCubit, TtsState>(
      listenWhen: (prev, curr) =>
          prev.currentIndex != curr.currentIndex ||
          prev.isOverlayOpen != curr.isOverlayOpen ||
          prev.hasActiveSession != curr.hasActiveSession ||
          prev.article?.id != curr.article?.id,
      listener: (context, state) {
        _syncOverlayVisibility(state);
        if (state.hasActiveSession && state.isOverlayOpen) {
          _scrollToLine(
            state.currentIndex,
            totalSegments: state.segments.length,
          );
        }
      },
      builder: (context, state) {
        if (!_isVisible || !state.hasActiveSession) {
          return const SizedBox.shrink();
        }

        final article = state.article!;
        final accent = AppTheme.accentForExam(article.examId);
        final cubit = context.read<TtsCubit>();
        final bgTop = Color.lerp(const Color(0xFF0A0D16), accent, 0.28)!;
        const bgBottom = Color(0xFF07090F);

        return IgnorePointer(
          ignoring: !state.isOverlayOpen,
          child: FadeTransition(
            opacity: _fadeAnim,
            child: SlideTransition(
              position: _slideAnim,
              child: Material(
                color: Colors.transparent,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [bgTop, bgBottom],
                    ),
                  ),
                  child: SafeArea(
                    child: Stack(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Top Header
                            Padding(
                              padding: const EdgeInsets.fromLTRB(8, 8, 10, 4),
                              child: Row(
                                children: [
                                  IconButton(
                                    tooltip: 'Minimize player',
                                    color: Colors.white,
                                    icon: const Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      size: 30,
                                    ),
                                    onPressed: cubit.minimizeOverlay,
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          article.sourceTitle,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: Colors.white
                                                .withValues(alpha: 0.72),
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          article.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Choose voice',
                                    color: _showVoicePicker
                                        ? accent
                                        : Colors.white,
                                    icon: const Icon(
                                      Icons.record_voice_over_outlined,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _showVoicePicker = !_showVoicePicker;
                                      });
                                    },
                                  ),
                                  IconButton(
                                    tooltip: 'Open article text',
                                    color: Colors.white,
                                    icon: const Icon(Icons.article_outlined),
                                    onPressed: () {
                                      cubit.minimizeOverlay();
                                      widget.onOpenArticle(
                                        article.id,
                                        article.examId,
                                      );
                                    },
                                  ),
                                  IconButton(
                                    tooltip: 'Stop & close',
                                    color: Colors.white70,
                                    icon: const Icon(Icons.close_rounded),
                                    onPressed: cubit.stopAndClose,
                                  ),
                                ],
                              ),
                            ),

                            // Status Banner (Preparing / Resumed / Skipped Table / Voice)
                            if (state.isPreparing || state.statusNote != null)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 4,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (state.isPreparing) ...[
                                        const SizedBox(
                                          width: 13,
                                          height: 13,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                      ] else ...[
                                        Icon(
                                          Icons.graphic_eq_rounded,
                                          size: 15,
                                          color: accent,
                                        ),
                                        const SizedBox(width: 6),
                                      ],
                                      Expanded(
                                        child: Text(
                                          state.isPreparing
                                              ? 'Preparing full article for listening...'
                                              : state.statusNote!,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 12.5,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                            // Zero-Reflow Smooth Lyrics Viewport
                            Expanded(
                              child: Stack(
                                children: [
                                  NotificationListener<UserScrollNotification>(
                                    onNotification: (notification) {
                                      if (notification.direction !=
                                          ScrollDirection.idle) {
                                        _onUserScroll();
                                      }
                                      return false;
                                    },
                                    child: ListView.builder(
                                      controller: _scrollController,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 18,
                                        vertical: 120,
                                      ),
                                      itemCount: state.segments.length,
                                      itemBuilder: (context, index) {
                                        final segment = state.segments[index];
                                        final line = segment.text;
                                        final isActive =
                                            index == state.currentIndex;
                                        final isPast =
                                            index < state.currentIndex;

                                        if (segment.isSkipped) {
                                          return Container(
                                            key: _keyForIndex(index),
                                            margin: const EdgeInsets.symmetric(
                                              vertical: 8,
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 14,
                                              vertical: 11,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.white
                                                  .withValues(alpha: 0.07),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              border: Border.all(
                                                color: Colors.white
                                                    .withValues(alpha: 0.14),
                                              ),
                                            ),
                                            child: Row(
                                              children: [
                                                Icon(
                                                  Icons.table_chart_outlined,
                                                  size: 18,
                                                  color: accent,
                                                ),
                                                const SizedBox(width: 10),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        line,
                                                        style: const TextStyle(
                                                          color: Colors.white,
                                                          fontSize: 13.5,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                        ),
                                                      ),
                                                      Text(
                                                        'Skipped in audio · Tap Open to view',
                                                        style: TextStyle(
                                                          color: Colors.white
                                                              .withValues(
                                                            alpha: 0.65,
                                                          ),
                                                          fontSize: 11.5,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                TextButton(
                                                  onPressed: () {
                                                    cubit.minimizeOverlay();
                                                    widget.onOpenArticle(
                                                      article.id,
                                                      article.examId,
                                                    );
                                                  },
                                                  child: const Text('Open'),
                                                ),
                                              ],
                                            ),
                                          );
                                        }

                                        // Fixed geometry: identical padding, font metrics, and reserved left bar
                                        // so scrolling never jerks from layout reflow.
                                        return Container(
                                          key: _keyForIndex(index),
                                          margin: const EdgeInsets.symmetric(
                                            vertical: 4,
                                          ),
                                          child: InkWell(
                                            borderRadius:
                                                BorderRadius.circular(14),
                                            onTap: () {
                                              _resumeAutoFollowTimer?.cancel();
                                              setState(
                                                () => _userScrolling = false,
                                              );
                                              cubit.seekToSegment(index);
                                            },
                                            child: AnimatedContainer(
                                              duration: const Duration(
                                                milliseconds: 240,
                                              ),
                                              curve: Curves.easeOutCubic,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 12,
                                                vertical: 10,
                                              ),
                                              decoration: BoxDecoration(
                                                color: isActive
                                                    ? Colors.white
                                                        .withValues(alpha: 0.1)
                                                    : Colors.transparent,
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                              ),
                                              child: Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.center,
                                                children: [
                                                  AnimatedContainer(
                                                    duration: const Duration(
                                                      milliseconds: 240,
                                                    ),
                                                    width: 4,
                                                    height: 28,
                                                    margin:
                                                        const EdgeInsets.only(
                                                      right: 12,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: isActive
                                                          ? accent
                                                          : Colors.transparent,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                        4,
                                                      ),
                                                    ),
                                                  ),
                                                  Expanded(
                                                    child: AnimatedOpacity(
                                                      duration: const Duration(
                                                        milliseconds: 240,
                                                      ),
                                                      opacity: isActive
                                                          ? 1.0
                                                          : (isPast
                                                              ? 0.36
                                                              : 0.60),
                                                      child: AnimatedScale(
                                                        duration:
                                                            const Duration(
                                                          milliseconds: 240,
                                                        ),
                                                        curve:
                                                            Curves.easeOutCubic,
                                                        alignment:
                                                            Alignment.centerLeft,
                                                        scale: isActive
                                                            ? 1.0
                                                            : 0.93,
                                                        child: isActive
                                                            ? _HighlightedActiveLine(
                                                                text: line,
                                                                wordStart: state
                                                                    .wordStart,
                                                                wordEnd: state
                                                                    .wordEnd,
                                                                accent: accent,
                                                              )
                                                            : Text(
                                                                line,
                                                                style:
                                                                    const TextStyle(
                                                                  color: Colors
                                                                      .white,
                                                                  fontSize: 20.5,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w700,
                                                                  height: 1.4,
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
                                      },
                                    ),
                                  ),
                                  if (_userScrolling)
                                    Positioned(
                                      right: 18,
                                      bottom: 14,
                                      child: FilledButton.tonalIcon(
                                        style: FilledButton.styleFrom(
                                          backgroundColor:
                                              accent.withValues(alpha: 0.9),
                                          foregroundColor: Colors.white,
                                        ),
                                        onPressed: () {
                                          _resumeAutoFollowTimer?.cancel();
                                          setState(
                                            () => _userScrolling = false,
                                          );
                                          _scrollToLine(
                                            state.currentIndex,
                                            force: true,
                                            totalSegments:
                                                state.segments.length,
                                          );
                                        },
                                        icon: const Icon(
                                          Icons.my_location,
                                          size: 16,
                                        ),
                                        label: const Text('Sync to active'),
                                      ),
                                    ),
                                ],
                              ),
                            ),

                            // Bottom Scrubber & Transport Controls
                            Container(
                              padding:
                                  const EdgeInsets.fromLTRB(20, 10, 20, 20),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.35),
                                border: Border(
                                  top: BorderSide(
                                    color: Colors.white.withValues(alpha: 0.08),
                                  ),
                                ),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        'Line ${state.currentIndex + 1} / ${state.segments.length}',
                                        style: TextStyle(
                                          color: Colors.white
                                              .withValues(alpha: 0.78),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const Spacer(),
                                      InkWell(
                                        borderRadius: BorderRadius.circular(20),
                                        onTap: cubit.cycleSpeechRate,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 7,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white
                                                .withValues(alpha: 0.16),
                                            borderRadius:
                                                BorderRadius.circular(20),
                                            border: Border.all(
                                              color: Colors.white
                                                  .withValues(alpha: 0.24),
                                            ),
                                          ),
                                          child: Text(
                                            '${state.speechRateMultiplier}x',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (state.segments.length > 1)
                                    SliderTheme(
                                      data: SliderTheme.of(context).copyWith(
                                        activeTrackColor: accent,
                                        inactiveTrackColor:
                                            Colors.white.withValues(alpha: 0.2),
                                        thumbColor: Colors.white,
                                      ),
                                      child: Slider(
                                        min: 0,
                                        max: (state.segments.length - 1)
                                            .toDouble(),
                                        divisions: state.segments.length - 1,
                                        value: state.currentIndex
                                            .clamp(0, state.segments.length - 1)
                                            .toDouble(),
                                        onChanged: (v) {
                                          cubit.seekToSegment(
                                            v.round(),
                                            autoPlay: state.isPlaying,
                                          );
                                        },
                                      ),
                                    ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      IconButton(
                                        tooltip: 'Previous line',
                                        color: Colors.white,
                                        iconSize: 36,
                                        icon: const Icon(
                                          Icons.skip_previous_rounded,
                                        ),
                                        onPressed: state.currentIndex > 0
                                            ? cubit.previousSegment
                                            : null,
                                      ),
                                      const SizedBox(width: 22),
                                      FilledButton(
                                        style: FilledButton.styleFrom(
                                          shape: const CircleBorder(),
                                          padding: const EdgeInsets.all(18),
                                          backgroundColor: accent,
                                          foregroundColor: Colors.white,
                                        ),
                                        onPressed: cubit.togglePlayPause,
                                        child: Icon(
                                          state.isPlaying
                                              ? Icons.pause_rounded
                                              : Icons.play_arrow_rounded,
                                          size: 36,
                                        ),
                                      ),
                                      const SizedBox(width: 22),
                                      IconButton(
                                        tooltip: 'Next line',
                                        color: Colors.white,
                                        iconSize: 36,
                                        icon:
                                            const Icon(Icons.skip_next_rounded),
                                        onPressed: state.currentIndex <
                                                state.segments.length - 1
                                            ? cubit.nextSegment
                                            : null,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        // Inline Voice Picker Drawer (inside Overlay, no Navigator needed)
                        if (_showVoicePicker)
                          Positioned.fill(
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _showVoicePicker = false),
                              child: Container(
                                color: Colors.black.withValues(alpha: 0.55),
                                alignment: Alignment.bottomCenter,
                                child: GestureDetector(
                                  onTap: () {},
                                  child: Container(
                                    constraints: BoxConstraints(
                                      maxHeight:
                                          MediaQuery.of(context).size.height *
                                              0.55,
                                    ),
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF141824),
                                      borderRadius: BorderRadius.vertical(
                                        top: Radius.circular(22),
                                      ),
                                    ),
                                    padding: const EdgeInsets.fromLTRB(
                                      20,
                                      16,
                                      20,
                                      24,
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.record_voice_over_rounded,
                                              color: accent,
                                            ),
                                            const SizedBox(width: 10),
                                            const Expanded(
                                              child: Text(
                                                'Choose Reading Voice',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 17,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                            IconButton(
                                              color: Colors.white70,
                                              icon: const Icon(Icons.close),
                                              onPressed: () => setState(
                                                () => _showVoicePicker = false,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Text(
                                          'Voices come from Google / Android Speech Services on your phone.',
                                          style: TextStyle(
                                            color: Colors.white
                                                .withValues(alpha: 0.65),
                                            fontSize: 12,
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        if (state.availableVoices.isEmpty)
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 20,
                                            ),
                                            child: Text(
                                              'Using your phone\'s default English voice.',
                                              style: TextStyle(
                                                color: Colors.white
                                                    .withValues(alpha: 0.78),
                                              ),
                                            ),
                                          )
                                        else
                                          Flexible(
                                            child: ListView.builder(
                                              shrinkWrap: true,
                                              itemCount:
                                                  state.availableVoices.length,
                                              itemBuilder: (ctx, i) {
                                                final voice =
                                                    state.availableVoices[i];
                                                final isSelected =
                                                    state.selectedVoice ==
                                                        voice;
                                                return ListTile(
                                                  dense: true,
                                                  contentPadding:
                                                      const EdgeInsets
                                                          .symmetric(
                                                    horizontal: 8,
                                                  ),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      12,
                                                    ),
                                                  ),
                                                  tileColor: isSelected
                                                      ? accent.withValues(
                                                          alpha: 0.2,
                                                        )
                                                      : null,
                                                  leading: Icon(
                                                    isSelected
                                                        ? Icons.check_circle
                                                        : Icons
                                                            .graphic_eq_rounded,
                                                    color: isSelected
                                                        ? accent
                                                        : Colors.white54,
                                                  ),
                                                  title: Text(
                                                    voice.label,
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                  subtitle: Text(
                                                    voice.genderLabel != null
                                                        ? '${voice.locale} · ${voice.genderLabel} · On-device'
                                                        : '${voice.locale} · On-device',
                                                    style: const TextStyle(
                                                      color: Colors.white54,
                                                      fontSize: 11.5,
                                                    ),
                                                  ),
                                                  onTap: () {
                                                    cubit.selectVoice(voice);
                                                    setState(
                                                      () => _showVoicePicker =
                                                          false,
                                                    );
                                                  },
                                                );
                                              },
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HighlightedActiveLine extends StatelessWidget {
  const _HighlightedActiveLine({
    required this.text,
    required this.wordStart,
    required this.wordEnd,
    required this.accent,
  });

  final String text;
  final int wordStart;
  final int wordEnd;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final safeStart = wordStart.clamp(0, text.length);
    final safeEnd = wordEnd.clamp(safeStart, text.length);
    final hasWordSpan = safeEnd > safeStart;

    if (!hasWordSpan) {
      return Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 20.5,
          fontWeight: FontWeight.w700,
          height: 1.4,
        ),
      );
    }

    final before = text.substring(0, safeStart);
    final spokenWord = text.substring(safeStart, safeEnd);
    final after = text.substring(safeEnd);

    return Text.rich(
      TextSpan(
        style: const TextStyle(
          fontSize: 20.5,
          fontWeight: FontWeight.w700,
          height: 1.4,
        ),
        children: [
          TextSpan(
            text: before,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.92)),
          ),
          TextSpan(
            text: spokenWord,
            style: TextStyle(
              color: Colors.white,
              backgroundColor: accent.withValues(alpha: 0.72),
            ),
          ),
          TextSpan(
            text: after,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.75)),
          ),
        ],
      ),
    );
  }
}
