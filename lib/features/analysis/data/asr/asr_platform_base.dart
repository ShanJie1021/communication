/// 内置 ASR 的本地异常，message 直接展示给用户。
class LocalAsrException implements Exception {
  const LocalAsrException(this.message);

  final String message;

  @override
  String toString() => message;
}
