import 'package:feed_lens/app/theme/app_theme.dart';
import 'package:feed_lens/features/tts/bloc/tts_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class TtsMiniPlayerBar extends StatelessWidget {
  const TtsMiniPlayerBar({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TtsCubit, TtsState>(
      builder: (context, state) {
        if (!state.hasActiveSession || state.isOverlayOpen) {
          return const SizedBox.shrink();
        }

        final article = state.article!;
        final accent = AppTheme.accentForExam(article.examId);
        final cubit = context.read<TtsCubit>();

        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 86),
            child: Material(
              elevation: 6,
              borderRadius: BorderRadius.circular(16),
              color: const Color(0xFF141824),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: cubit.openOverlay,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    LinearProgressIndicator(
                      value: state.progressFraction,
                      minHeight: 3,
                      color: accent,
                      backgroundColor: Colors.white12,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            color: Colors.white,
                            icon: Icon(
                              state.isPlaying
                                  ? Icons.pause_circle_filled_rounded
                                  : Icons.play_circle_filled_rounded,
                              size: 32,
                              color: accent,
                            ),
                            onPressed: cubit.togglePlayPause,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  article.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13.5,
                                  ),
                                ),
                                Text(
                                  'Line ${state.currentIndex + 1}/${state.segments.length} · ${state.speechRateMultiplier}x · Tap for Focus Mode',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Stop audio',
                            color: Colors.white70,
                            icon: const Icon(Icons.close, size: 20),
                            onPressed: cubit.stopAndClose,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
