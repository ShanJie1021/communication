import 'package:go_router/go_router.dart';

import '../features/practice/presentation/follow_up_chat_page.dart';
import '../features/practice/presentation/history_page.dart';
import '../features/practice/presentation/practice_page.dart';
import '../features/practice/presentation/result_page.dart';
import '../features/realtime_voice/presentation/realtime_voice_page.dart';
import '../features/scenarios/presentation/scenario_editor_page.dart';
import '../features/scenarios/presentation/scenarios_page.dart';
import '../features/settings/presentation/settings_page.dart';
import 'home_shell.dart';

/// 应用路由：三个底部 Tab（场景 / 记录 / 设置）+ 顶层全屏页面。
final GoRouter appRouter = GoRouter(
  initialLocation: '/scenarios',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) => HomeShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/scenarios',
              builder: (context, state) => const ScenariosPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/history',
              builder: (context, state) => const HistoryPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/settings',
              builder: (context, state) => const SettingsPage(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/scenarios/new',
      builder: (context, state) => const ScenarioEditorPage(),
    ),
    GoRoute(
      path: '/scenarios/:id/edit',
      builder: (context, state) => ScenarioEditorPage(scenarioId: state.pathParameters['id']),
    ),
    GoRoute(
      path: '/scenarios/:id/practice',
      builder: (context, state) => PracticePage(scenarioId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/sessions/:sessionId',
      builder: (context, state) => ResultPage(sessionId: state.pathParameters['sessionId']!),
    ),
    // 报告页「继续和 AI 聊」：resultId 指定对话绑定的分析版本，ask 为进入后自动发送的追问。
    GoRoute(
      path: '/sessions/:sessionId/chat',
      builder: (context, state) => FollowUpChatPage(
        sessionId: state.pathParameters['sessionId']!,
        resultId: state.uri.queryParameters['resultId'],
        initialQuestion: state.uri.queryParameters['ask'],
      ),
    ),
    GoRoute(
      path: '/realtime',
      builder: (context, state) => RealtimeVoicePage(scenarioId: state.uri.queryParameters['scenarioId']),
    ),
  ],
);
