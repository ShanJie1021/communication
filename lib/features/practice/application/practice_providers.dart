import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/platform/audio_storage.dart';
import '../../settings/application/settings_providers.dart';
import '../data/audio_store.dart';
import '../data/follow_up_service.dart';
import '../data/practice_service.dart';

/// 音频存储：应用私有目录下的音频文件。
final audioStorageProvider = Provider<AudioStorage>((ref) {
  return createAudioStorage(ref.watch(databaseProvider));
});

final audioStoreProvider = Provider<AudioStore>((ref) {
  return AudioStore(ref.watch(audioStorageProvider));
});

/// 练习会话编排：落库 + 组装 Prompt + 调用 AI + 多版本管理 + 清理。
final practiceServiceProvider = Provider<PracticeService>((ref) {
  return PracticeService(
    ref.watch(databaseProvider),
    ref.watch(audioStoreProvider),
    ref.watch(settingsRepositoryProvider),
  );
});

/// 全部练习记录（按创建时间倒序）。
final sessionsProvider = StreamProvider<List<PracticeSessionRow>>((ref) {
  return ref.watch(databaseProvider).watchSessions();
});

final sessionProvider = StreamProvider.family<PracticeSessionRow?, String>((
  ref,
  sessionId,
) {
  return ref.watch(databaseProvider).watchSession(sessionId);
});

/// 某次练习的全部分析版本（最新创建的在前）。
final sessionResultsProvider =
    StreamProvider.family<List<AnalysisResultRow>, String>((ref, sessionId) {
      return ref.watch(databaseProvider).watchResults(sessionId);
    });

/// 某场景下的练习记录（按创建时间倒序）。
final scenarioSessionsProvider =
    StreamProvider.family<List<PracticeSessionRow>, String>((ref, scenarioId) {
      return ref.watch(databaseProvider).watchSessionsByScenario(scenarioId);
    });

/// 读取某段音频的原始字节（结果页回放用）；音频已被清理时返回 null。
final sessionAudioProvider = FutureProvider.family<Uint8List?, String>((
  ref,
  audioRef,
) async {
  if (audioRef.trim().isEmpty) return null;
  return ref.watch(practiceServiceProvider).readAudio(audioRef);
});

/// 报告页「继续和 AI 聊」的追问对话编排。
final followUpServiceProvider = Provider<FollowUpService>((ref) {
  return FollowUpService(
    ref.watch(databaseProvider),
    ref.watch(settingsRepositoryProvider),
  );
});

/// 某个分析结果版本下的追问消息（按时间正序，实时刷新）。
final followUpMessagesProvider =
    StreamProvider.family<List<FollowUpMessageRow>, String>((ref, resultId) {
      return ref.watch(followUpServiceProvider).watchMessages(resultId);
    });
