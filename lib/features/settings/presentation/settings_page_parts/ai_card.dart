part of '../settings_page.dart';

// 「AI 分析通道」设置卡片（含提示条与内置模型状态）。

extension _SettingsAiCard on _SettingsPageState {
  Widget _hintBox({
    required IconData icon,
    required String text,
    Color color = AppPalette.inkSoft,
  }) {
    final neutral = color == AppPalette.inkSoft;
    return GlassWell(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      radius: 12,
      tint: neutral ? null : color,
      borderColor: neutral ? null : color.withValues(alpha: 0.18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 15, color: color),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: AppText.caption.copyWith(
                color: neutral ? AppPalette.inkSoft : color,
                height: 1.55,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocalModelStatus() {
    final probe = _modelProbe;
    if (_probingModel) {
      return _hintBox(
        icon: LucideIcons.hardDrive,
        text: '正在检查 App 内置的 VoxNexus 模型…',
      );
    }
    if (_modelProbeError != null) {
      return _hintBox(
        icon: LucideIcons.info,
        text: '检查内置模型失败：$_modelProbeError',
        color: AppPalette.warning,
      );
    }
    if (probe == null) {
      return _hintBox(
        icon: LucideIcons.info,
        text: '无法获取内置模型状态，请重新打开设置页再试。',
        color: AppPalette.warning,
      );
    }
    final info = probe.info;
    if (info != null) {
      return _hintBox(
        icon: LucideIcons.hardDrive,
        text:
            '内置模型已就绪：使用 ${info.label}（assets/asr/voxnexus/${info.folder}/，Powered by VoxNexus）。'
            '首次转写会在本机加载模型，可能需要数秒到十几秒，请耐心等待。',
        color: AppPalette.success,
      );
    }
    return _hintBox(
      icon: LucideIcons.info,
      text: probe.unavailableReason,
      color: AppPalette.warning,
    );
  }

  Widget _buildAiCard() {
    final isTwoStage = _channel == AnalysisChannel.twoStage;
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardHeader(
            title: 'AI 分析通道',
            subtitle: '全部调用真实 AI 接口；推荐两段式（内置离线转写 + 文本模型）',
            icon: LucideIcons.bot,
            trailing: _dirty
                ? const TagPill(
                    label: '有未保存的修改',
                    color: AppPalette.warning,
                    dense: true,
                  )
                : null,
          ),
          const AppGap(16),
          SegmentedTabs(
            items: const [
              SegmentItem(label: '多模态直连', icon: LucideIcons.sparkles),
              SegmentItem(label: '两段式', icon: LucideIcons.blocks),
            ],
            selectedIndex: _channel.index,
            onChanged: _onChannelChanged,
          ),
          const AppGap(10),
          Text(
            _channel.description,
            style: AppText.caption.copyWith(height: 1.55),
          ),
          const AppGap(16),
          const FieldLabel(label: '接口供应商'),
            SegmentedTabs(
              items: const [
                SegmentItem(label: 'OpenAI 兼容', icon: LucideIcons.server),
                SegmentItem(label: 'Gemini', icon: LucideIcons.sparkles),
              ],
              selectedIndex: _provider.index,
              onChanged: _onProviderChanged,
            ),
            const AppGap(16),
            FieldLabel(
              label: 'API Base URL',
              hint: _channel == AnalysisChannel.twoStage ? '同时用于文本模型' : null,
            ),
            AppTextField(
              controller: _baseUrl,
              hint: _provider.exampleBaseUrl,
              keyboardType: TextInputType.url,
              prefixIcon: LucideIcons.server,
            ),
            const AppGap(6),
            Text(
              '填写与所选供应商匹配的接口地址（通常以 /v1 结尾）；若使用自建网关或反向代理，请填其完整地址。',
              style: AppText.caption.copyWith(height: 1.5),
            ),
            const AppGap(16),
            const FieldLabel(label: 'API Key', hint: '保存在系统安全存储'),
            AppTextField(
              controller: _apiKey,
              hint: 'sk-…',
              obscureText: _obscureKey,
              prefixIcon: LucideIcons.keyRound,
              suffix: IconButton(
                tooltip: _obscureKey ? '显示密钥' : '隐藏密钥',
                onPressed: () => _setState(() => _obscureKey = !_obscureKey),
                icon: Icon(
                  _obscureKey ? LucideIcons.eye : LucideIcons.eyeOff,
                  size: 18,
                  color: AppPalette.inkFaint,
                ),
              ),
            ),
            const AppGap(16),
            const FieldLabel(label: '模型名称', hint: '只填模型 ID，不要粘贴整条命令'),
            AppTextField(
              controller: _model,
              hint: _provider.exampleModel,
              prefixIcon: LucideIcons.cpu,
            ),
            const AppGap(16),
            FieldLabel(
              label: '采样温度',
              hint: '越低越稳定，越高越发散',
              trailing: TagPill(
                label: _temperature.toStringAsFixed(1),
                dense: true,
              ),
            ),
            GlassSlider(
              value: _temperature.clamp(0.0, 1.5),
              min: 0,
              max: 1.5,
              divisions: 15,
              label: _temperature.toStringAsFixed(1),
              activeColor: AppPalette.brand,
              inactiveColor: AppPalette.line,
              thumbColor: AppPalette.brand,
              trackHeight: 5,
              thumbRadius: 11,
              glowColor: Colors.transparent,
              onChanged: (v) => _setState(() {
                _temperature = v.clamp(0.0, 1.5);
                _dirty = true;
              }),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('0.0 严谨', style: AppText.caption),
                  Text('1.5 发散', style: AppText.caption),
                ],
              ),
            ),
            if (isTwoStage) ...[
              const AppGap(18),
              const Divider(height: 1, color: AppPalette.line),
              const AppGap(16),
              Row(
                children: [
                  const Icon(
                    LucideIcons.audioLines,
                    size: 16,
                    color: AppPalette.brandDeep,
                  ),
                  const SizedBox(width: 6),
                  Text('第一段：语音转写（ASR）', style: AppText.h3),
                ],
              ),
              const AppGap(12),
              const FieldLabel(label: '转写方式'),
              SegmentedTabs(
                items: const [
                  SegmentItem(label: '内置 VoxNexus', icon: LucideIcons.mic),
                  SegmentItem(label: '远程 ASR 接口', icon: LucideIcons.server),
                ],
                selectedIndex: _asrSource.index,
                onChanged: _onAsrSourceChanged,
              ),
              const AppGap(10),
              Text(
                _asrSource.description,
                style: AppText.caption.copyWith(height: 1.55),
              ),
              const AppGap(12),
              if (_asrSource == AsrSource.builtIn) ...[
                _buildLocalModelStatus(),
                const AppGap(12),
                _hintBox(
                  icon: LucideIcons.lock,
                  text:
                      '内置模型随 App 一起运行，音频只在当前设备内转写，不会发送给 ASR 服务；'
                      '随后只把转写稿与声学摘要发给上方配置的 LLM 接口。如需更换模型，可按 README 放入 '
                      'assets/asr/voxnexus/offline/、offline-int8/（或 int8/）后重新构建。',
                ),
              ] else ...[
                const FieldLabel(label: 'ASR 模型名称', hint: '远程必填'),
                AppTextField(
                  controller: _asrModel,
                  hint: 'whisper-1 或 VoxNexus-ASR-zh-28M-v1',
                  prefixIcon: LucideIcons.mic,
                ),
                const AppGap(16),
                const FieldLabel(label: 'ASR Base URL', hint: '选填，留空复用上方地址'),
                AppTextField(
                  controller: _asrBaseUrl,
                  hint: '留空复用上方；本机侧车填 http://127.0.0.1:8765/v1',
                  keyboardType: TextInputType.url,
                  prefixIcon: LucideIcons.server,
                ),
                const AppGap(16),
                const FieldLabel(label: 'ASR API Key', hint: '选填，留空复用上方密钥'),
                AppTextField(
                  controller: _asrApiKey,
                  hint: '留空则复用主 API Key',
                  obscureText: _obscureAsrKey,
                  prefixIcon: LucideIcons.keyRound,
                  suffix: IconButton(
                    tooltip: _obscureAsrKey ? '显示密钥' : '隐藏密钥',
                    onPressed: () =>
                        _setState(() => _obscureAsrKey = !_obscureAsrKey),
                    icon: Icon(
                      _obscureAsrKey ? LucideIcons.eye : LucideIcons.eyeOff,
                      size: 18,
                      color: AppPalette.inkFaint,
                    ),
                  ),
                ),
                const AppGap(12),
                _hintBox(
                  icon: LucideIcons.hardDrive,
                  text:
                      '远程 ASR 调用 OpenAI 兼容的 /audio/transcriptions 接口。也可以指向本机侧车：'
                      '先运行 python tool/asr_server.py，再填 ASR 模型 VoxNexus-ASR-zh-28M-v1、'
                      'ASR Base URL http://127.0.0.1:8765/v1，ASR API Key 填任意非空字符串（如 local）。'
                      '第二段文本评估仍需可用的 LLM 接口。',
                ),
              ],
              const AppGap(18),
              const Divider(height: 1, color: AppPalette.line),
              const AppGap(16),
              Row(
                children: [
                  const Icon(
                    LucideIcons.fileText,
                    size: 16,
                    color: AppPalette.brandDeep,
                  ),
                  const SizedBox(width: 6),
                  Text('第二段：文本评估（LLM）', style: AppText.h3),
                ],
              ),
              const AppGap(12),
              const FieldLabel(label: '文本模型名称', hint: '选填，留空复用上方模型'),
              AppTextField(
                controller: _textModel,
                hint: '留空则复用模型名称（如 gpt-4o-mini）',
                prefixIcon: LucideIcons.cpu,
              ),
              const AppGap(12),
              _hintBox(
                icon: LucideIcons.info,
                text: '两段式仅支持 OpenAI 兼容接口：第一段由内置模型（或远程 ASR 接口）转写，第二段把转写稿与声学摘要交给文本模型评估。',
              ),
            ],
            const AppGap(12),
            _hintBox(
              icon: LucideIcons.lock,
              text: '密钥保存在系统安全存储（Android Keystore / iOS Keychain），不会写入数据库，也不会上传到除你所配置的接口以外的任何服务；在“数据与隐私”中清空全部数据会同时移除密钥。',
              color: AppPalette.success,
            ),
          const AppGap(18),
          Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  label: _saving ? '保存中…' : '保存配置',
                  icon: LucideIcons.save,
                  loading: _saving,
                  onTap: _save,
                ),
              ),
              const SizedBox(width: 10),
              SecondaryButton(
                label: '恢复默认',
                icon: LucideIcons.rotateCcw,
                onTap: _saving ? null : _resetDefaults,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
