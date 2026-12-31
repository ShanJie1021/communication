import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';

/// 全局唯一的 Drift 数据库实例。main() 启动时通过 overrideWithValue 注入预热好的实例。
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
