import 'package:flutter/services.dart';

/// 内置 VoxNexus 模型在 assets 里的根目录。
const String kLocalModelAssetRoot = 'assets/asr/voxnexus';

/// offline/ 目录：FP32 整段离线导出，精度最好，同时存在时优先使用。
const String kOfflineModelFolder = 'offline';

/// offline-int8/ 目录：动态 INT8 整段离线导出，体积更小，缺少完整 offline/ 时优先使用。
const String kOfflineInt8ModelFolder = 'offline-int8';

/// int8/ 目录：流式导出，体积更小，仅在没有完整整段离线导出时回落使用。
const String kStreamingModelFolder = 'int8';

/// 一个可用内置模型必须同时具备的四个文件。
const List<String> kLocalModelFileNames = [
  'encoder.onnx',
  'decoder.onnx',
  'joiner.onnx',
  'tokens.txt',
];

enum LocalModelKind { offline, streaming }

/// 一个完整的、可加载的内置模型。
class LocalModelInfo {
  const LocalModelInfo({required this.folder, required this.kind});

  static const offline = LocalModelInfo(
    folder: kOfflineModelFolder,
    kind: LocalModelKind.offline,
  );
  static const offlineInt8 = LocalModelInfo(
    folder: kOfflineInt8ModelFolder,
    kind: LocalModelKind.offline,
  );
  static const streaming = LocalModelInfo(
    folder: kStreamingModelFolder,
    kind: LocalModelKind.streaming,
  );

  final String folder;
  final LocalModelKind kind;

  bool get isStreaming => kind == LocalModelKind.streaming;

  String get label => switch (kind) {
    LocalModelKind.streaming => 'int8 流式导出',
    LocalModelKind.offline =>
      folder == kOfflineInt8ModelFolder
          ? 'offline-int8 整段离线导出'
          : 'offline 整段离线导出',
  };

  String assetPath(String name) => '$kLocalModelAssetRoot/$folder/$name';
}

/// 对当前 App 包内模型文件的探测结果。
class LocalModelProbe {
  const LocalModelProbe({
    this.info,
    this.hasOffline = false,
    this.hasOfflineInt8 = false,
    this.hasInt8 = false,
  });

  /// 选中的可用模型；为 null 表示 App 包内没有完整的内置模型。
  final LocalModelInfo? info;

  /// assets 中是否已放齐 offline/ 的四个文件。
  final bool hasOffline;

  /// assets 中是否已放齐 offline-int8/ 的四个文件。
  final bool hasOfflineInt8;

  /// assets 中是否已放齐 int8/ 的四个文件。
  final bool hasInt8;

  bool get isAvailable => info != null;

  /// 不可用时的中文原因与处理办法，直接展示给用户。
  String get unavailableReason =>
      '未找到内置模型：请把 VoxNexus 的四个文件'
      '（encoder.onnx、decoder.onnx、joiner.onnx、tokens.txt）'
      '放进 assets/asr/voxnexus/offline/、offline-int8/（或 int8/）后重新构建。';
}

/// 根据资源路径集合判断是否打进完整模型；抽成纯函数便于测试。
///
/// 选择顺序：offline/（FP32 整段离线）优先；其次 offline-int8/（INT8 整段离线）；
/// 只有 int8/ 时回落到流式导出。
LocalModelProbe resolveLocalModelProbe(Set<String> assets) {
  bool complete(String folder) => kLocalModelFileNames.every(
    (name) => assets.contains('$kLocalModelAssetRoot/$folder/$name'),
  );

  final hasOffline = complete(kOfflineModelFolder);
  final hasOfflineInt8 = complete(kOfflineInt8ModelFolder);
  final hasInt8 = complete(kStreamingModelFolder);

  LocalModelInfo? info;
  if (hasOffline) {
    info = LocalModelInfo.offline;
  } else if (hasOfflineInt8) {
    info = LocalModelInfo.offlineInt8;
  } else if (hasInt8) {
    info = LocalModelInfo.streaming;
  }

  return LocalModelProbe(
    info: info,
    hasOffline: hasOffline,
    hasOfflineInt8: hasOfflineInt8,
    hasInt8: hasInt8,
  );
}

/// 扫描 AssetManifest，判断 App 里是否打进了完整的内置模型。
Future<LocalModelProbe> probeLocalModel({AssetBundle? bundle}) async {
  final manifest = await AssetManifest.loadFromAssetBundle(
    bundle ?? rootBundle,
  );
  return resolveLocalModelProbe(manifest.listAssets().toSet());
}
