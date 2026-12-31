import 'package:go_router/go_router.dart';

import '../features/auth/presentation/login_page.dart';
import '../features/auth/presentation/register_page.dart';
import '../features/practice/presentation/follow_up_chat_page.dart';
import '../features/practice/presentation/history_page.dart';
import '../features/practice/presentation/practice_page.dart';
import '../features/practice/presentation/result_page.dart';
import '../features/profile/presentation/profile_page.dart';
import '../features/realtime_voice/presentation/realtime_voice_page.dart';
import '../features/scenarios/presentation/scenario_editor_page.dart';
import '../features/scenarios/presentation/scenarios_page.dart';
import '../features/settings/presentation/settings_page.dart';
import 'home_shell.dart';

/// 应用路由：三个底部 Tab（场景 / 复盘 / 我的）+ 顶层全屏页面（设置、登录、注册等）。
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
              path: '/profile',
              builder: (context, state) => const ProfilePage(),
            ),
          ],
        ),
      ],
    ),
    // 设置页：从「我的」进入，复盘页的「调整通道」也会 push 到这里。
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsPage(),
    ),
    // 登录 / 注册：当前仅页面展示，未接入账号体系与真实数据。
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterPage(),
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
