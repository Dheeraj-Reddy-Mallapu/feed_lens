import 'package:feed_lens/features/tts/bloc/tts_cubit.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class FeedLensBackButtonDispatcher extends RootBackButtonDispatcher {
  FeedLensBackButtonDispatcher({
    required this.ttsCubit,
    required this.router,
  });

  final TtsCubit ttsCubit;
  final GoRouter router;

  @override
  Future<bool> didPopRoute() async {
    // 1. If Focus TTS overlay is open, Back minimizes it without exiting/popping
    if (ttsCubit.state.isOverlayOpen) {
      ttsCubit.minimizeOverlay();
      return true;
    }

    // 2. Let GoRouter handle normal route pops (e.g., ArticleReader -> Feed)
    final handledByRouter = await super.didPopRoute();
    if (handledByRouter) {
      return true;
    }

    // 3. If on a secondary shell tab, navigate back to /feed instead of quitting
    final path = router.routerDelegate.currentConfiguration.uri.path;
    if (path == '/explore' || path == '/saved' || path == '/sources') {
      router.go('/feed');
      return true;
    }

    return false;
  }
}
