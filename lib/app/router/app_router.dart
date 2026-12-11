import 'package:feed_lens/app/bloc/app_cubit.dart';
import 'package:feed_lens/features/bookmarks/presentation/saved_page.dart';
import 'package:feed_lens/features/feed/presentation/feed_page.dart';
import 'package:feed_lens/features/onboarding/presentation/onboarding_page.dart';
import 'package:feed_lens/features/reader/presentation/article_reader_page.dart';
import 'package:feed_lens/features/reader/presentation/in_app_webview_page.dart';
import 'package:feed_lens/features/search/presentation/explore_page.dart';
import 'package:feed_lens/features/sources/presentation/contact_us_page.dart';
import 'package:feed_lens/features/sources/presentation/sources_page.dart';
import 'package:feed_lens/features/tts/bloc/tts_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

class AppRouter {
  static GoRouter create(AppCubit appCubit) {
    final exploreRefocusTick = ValueNotifier<int>(0);
    return GoRouter(
      initialLocation: '/feed',
      refreshListenable: _CubitStreamListenable(appCubit.stream),
      redirect: (context, state) {
        final appState = appCubit.state;
        if (!appState.isInitialized) return null;

        final goingToOnboarding = state.matchedLocation == '/onboarding';
        if (!appState.onboardingCompleted && !goingToOnboarding) {
          return '/onboarding';
        }
        if (appState.onboardingCompleted && goingToOnboarding) {
          return '/feed';
        }
        return null;
      },
      routes: [
        GoRoute(
          path: '/onboarding',
          builder: (context, state) => const OnboardingPage(),
        ),
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            return _MainScaffoldShell(
              navigationShell: navigationShell,
              exploreRefocusTick: exploreRefocusTick,
            );
          },
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/feed',
                  builder: (context, state) => const FeedPage(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/explore',
                  builder: (context, state) =>
                      ExplorePage(focusTrigger: exploreRefocusTick),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/saved',
                  builder: (context, state) => const SavedPage(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/sources',
                  builder: (context, state) => const SourcesPage(),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: '/article/:articleId',
          builder: (context, state) {
            final articleId = state.pathParameters['articleId']!;
            final examId =
                state.uri.queryParameters['examId'] ?? 'upsc_cse';
            return _OverlayPopGuard(
              child: ArticleReaderPage(
                articleId: articleId,
                examId: examId,
              ),
            );
          },
        ),
        GoRoute(
          path: '/webview',
          builder: (context, state) {
            final url = state.uri.queryParameters['url'] ?? '';
            final title = state.uri.queryParameters['title'] ?? 'Article';
            return _OverlayPopGuard(
              child: InAppWebViewPage(url: url, title: title),
            );
          },
        ),
        GoRoute(
          path: '/contact',
          builder: (context, state) => const ContactUsPage(),
        ),
      ],
    );
  }
}

class _OverlayPopGuard extends StatelessWidget {
  const _OverlayPopGuard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isOverlayOpen = context.select<TtsCubit?, bool>(
      (cubit) => cubit?.state.isOverlayOpen ?? false,
    );

    return PopScope(
      canPop: !isOverlayOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        final cubit = context.read<TtsCubit?>();
        if (cubit != null && cubit.state.isOverlayOpen) {
          cubit.minimizeOverlay();
        }
      },
      child: child,
    );
  }
}

class _MainScaffoldShell extends StatelessWidget {
  const _MainScaffoldShell({
    required this.navigationShell,
    required this.exploreRefocusTick,
  });

  final StatefulNavigationShell navigationShell;
  final ValueNotifier<int> exploreRefocusTick;

  @override
  Widget build(BuildContext context) {
    final isOverlayOpen = context.select<TtsCubit?, bool>(
      (cubit) => cubit?.state.isOverlayOpen ?? false,
    );
    final isSecondaryTab = navigationShell.currentIndex != 0;

    return PopScope(
      canPop: !isOverlayOpen && !isSecondaryTab,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        final cubit = context.read<TtsCubit?>();
        if (cubit != null && cubit.state.isOverlayOpen) {
          cubit.minimizeOverlay();
          return;
        }
        if (isSecondaryTab) {
          navigationShell.goBranch(0);
        }
      },
      child: Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          if (index == 1 && navigationShell.currentIndex == 1) {
            exploreRefocusTick.value++;
          }
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.auto_stories_outlined),
            selectedIcon: Icon(Icons.auto_stories),
            label: 'Feed',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border),
            selectedIcon: Icon(Icons.bookmark),
            label: 'Saved',
          ),
          NavigationDestination(
            icon: Icon(Icons.rss_feed_outlined),
            selectedIcon: Icon(Icons.rss_feed),
            label: 'Sources',
          ),
        ],
      ),
    ),
    );
  }
}

class _CubitStreamListenable extends ChangeNotifier {
  _CubitStreamListenable(Stream<dynamic> stream) {
    _sub = stream.listen((_) => notifyListeners());
  }

  late final dynamic _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
