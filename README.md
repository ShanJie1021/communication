# 沟通复盘 · 复盘 / 预训练 App

一个 Flutter 移动端（Android / iOS）的沟通**复盘 / 预训练**工具，界面采用 Apple 液态玻璃（Liquid Glass）风格：

> **复盘**：回放一段真实发生过的关键沟通 → AI 按场景考核维度拆解得失、提炼可复用的说法；**预训练**：在重要沟通开始前先预演一遍，带着反馈上场。
>
> 选一个场景 → 录下或上传一段表达 → 试听确认 → AI 按考核维度给出评分、问题诊断、改写示范与行动清单 → 同一段音频保留多个分析版本并对比。

所有场景、复盘与预训练记录、音频与 AI 配置默认**只保存在本机**，不需要注册账号，也没有自建后端。完整的需求、数据表与交互设计见 [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)。

---

## 视觉与交互风格

- **Apple 液态玻璃**：`GlassThemeData.ios26()` 主题；玻璃只用在标题栏、底部导航、主操作按钮、分段控件与输入框这类功能层，内容卡片保持中性白底、不透明优先，文字对比度不受背景影响。
- **安静的色彩系统**：`AppBackground` 为近中性的浅灰纵向渐变（`#F8F8FA → #F2F2F7 → #EAEAF0`），不使用彩色光斑、渐变或发光；全应用只有一个强调色（品牌蓝 `brand #0A84FF` 仅作填充与图标，`brandDeep #0060DF` 用于文字与实心按钮），每屏着色主操作不超过一两个。场景主题色只保留在场景图标底与场景卡片小图标上；成功 / 警告 / 危险 / 提示使用可访问的深色语义值，仅用于分数、问题诊断与失败记录。
- **排版**：`AppText` 定义全套字号与字重（页面大标题 30 / w700 + 14 号副标题 `pageTitle`/`pageSubtitle`，导航栏标题 17 / w600，展示标题 32 / w700，正文 15 / w400，说明 13 / w400），不使用 w800 及以上字重；统一 4px 间距节奏，按钮与可点控件触控高度 ≥ 44pt，卡片圆角 24。
- **优先复用 `liquid_glass_widgets` 现成组件**，共享层只做薄封装：`SectionCard` → `GlassContainer`（超椭圆大圆角），`PrimaryButton` / `SecondaryButton` → `GlassButton.custom`，`AppTextField` → `GlassTextField` / `GlassTextArea`，`SegmentedTabs` → `GlassSegmentedControl`，`ChoicePill` → `GlassToggle.button`，`StatTile` / `AudioPlayerBar` / 底部导航分别使用库的进度指示、按钮与 `GlassTabBar.bottom`。
- **顶部标题栏**：三个底部 Tab 页（场景 / 复盘 / 我的）统一使用 `LargeTitleScaffold`——静止时导航栏透明、只保留右上角操作，页面大标题直接排在内容顶部（带一句副标题）；页面上滑超过 48 逻辑像素后，导航栏中央渐显紧凑标题并出现磨砂底与细分隔线。其余全屏子页使用 `GlassAppBar` + 玻璃返回按钮 `AppBackButton`（有上一页就返回，直接打开时回到兜底路由），标题居中。所有 `GlassAppBar` 显式使用 `surfaceStyle: GlassAppBarSurfaceStyle.fullBlur`，避免正文滚动时与标题重叠。
- 小型展示标签 `TagPill` 为普通浅底描边胶囊（库的 `GlassChip` 在 1.35 已弃用，且在窄 `Wrap` 中会把文字截成省略号）；可点击筛选/选择统一用 `ChoicePill`。
- 文字统一走透明 `Material` builder 承接主题，避免默认样式产生黄色下划线；应用显式声明 `zh_CN` 本地化。

---

## 功能一览

| 模块 | 已实现能力 |
| --- | --- |
| 场景 | 5 个官方预置场景（考研复试、公务员面试、求职面试、教资考试、销售沟通）；新建自定义场景；编辑；复制为新场景；软归档与恢复；预置场景「恢复官方默认」；修订历史（最多保留最近 20 条，可回滚，回滚作为新版本写入而不是删除后续版本） |
| 双层 Prompt | 用户可编辑的「分析 Prompt」+ 客户端锁定层（只读的输出契约，保证返回可解析的 JSON）；支持 5 个占位符 `{{scenario_name}}` `{{rubric_list}}` `{{question_text}}` `{{duration_sec}}` `{{custom_note}}`；未知占位符即时提示并在保存时拦截；可展开查看最终 Prompt 预览 |
| 复盘 / 预训练 | 进入场景后先选目的：**复盘**（回放已发生的沟通）或**预训练**（预演即将到来的沟通），两种目的的标题、按钮、提示与分析文案随 `SessionPurpose` 切换；现场录音（暂停 / 继续 / 取消 / 完成，单次最长 15 分钟）或上传音频（mp3 / m4a / wav / aac / ogg / webm，≤ 25 MB、≤ 15 分钟）；试听；选择引导题或自由表达；填写补充备注 |
| AI 分析双通道 | **两段式**（默认：第一段由 App 内置的 VoxNexus 离线模型转写，也可切到远程 OpenAI 兼容 ASR；第二段文本模型评估）；**多模态直连**（OpenAI 兼容 / Gemini，把音频与拼装后的 Prompt 一次发给模型）；全部调用真实 AI 接口，未配置完整时会提示并拦截发起；分析与重析进行中可点「取消分析」立即中止请求（音频与记录保留，可重试） |
| 结果报告 | 按目的显示标题（复盘反馈 / 预训练反馈）；综合得分与等级、考核维度得分与点评、转写稿、问题诊断、做得好的地方、改写示范、行动清单、原音频回放；多版本切换；「调整 Prompt 并重析」生成新版本；Prompt 快照可展开 |
| 报告后 AI 追问对话 | 报告页总分卡下方提供「还想追问？和 AI 接着聊」入口与 3 条左右建议追问（点击即发送）；进入独立对话页后围绕当前分析版本的报告与转写稿多轮追问、让 AI 改写话术或模拟练习。用户追问与 AI 回复按分析结果版本保存在本机（`follow_up_messages`），返回报告或重启 App 后再进入可继续聊；沿用当前 AI 通道（OpenAI 兼容 / Gemini 真实回复），失败时保留追问并可「重试上一条」；等待回复时可点「取消等待」（发送按钮同步变为停止键）立即中止请求，追问保留、可「重试上一条」补上回复 |
| 复盘记录 | 全部记录 / 近 7 天 / 已出报告统计；按题目、备注或场景名搜索；按场景筛选；记录卡片带复盘 / 预训练标签、分数环；查看报告；删除记录（同时删除其版本与音频；旧版本记录默认视为复盘） |
| 我的（页面展示） | 底部 Tab 3；顶部未登录个人信息占位（头像、游客模式标签）与「登录 / 注册」入口；常用功能列表（复盘记录、设置、帮助与反馈、关于）；仅页面展示，未接入账号体系与真实用户数据；设置页从「我的」进入 |
| 登录 / 注册（页面展示） | 登录页（账号、密码、忘记密码、协议勾选、立即注册）、注册页（手机号、验证码、获取验证码、设置密码、协议勾选、去登录）；仅页面展示，不发起请求、不保存任何账号数据，提交与验证码按钮只做本地提示 |
| 设置 | AI 配置（保存前校验、默认 Base URL / 模型 / 密钥全部留空由用户自行填写、切换供应商不改写已填内容、两段式仅支持 OpenAI 兼容、内置 VoxNexus / 远程 ASR 接口切换与模型就绪检查、恢复默认）；场景包导出 / 导入 JSON；实时语音预训练入口；仅清理音频（保留文字报告）；清空全部数据 |
| 实时语音预训练 | **预留能力**：已有占位页面、场景选择、提示词预览、`conversation_turns` 数据表与接口骨架，尚未接入实时语音引擎 |

---

## 快速开始

环境要求：Flutter 3.50.x / Dart 3.14.x（项目在 Flutter 3.50.0 上开发与验证）；Android 构建需要 Android SDK 与 JDK，iOS 构建需要 macOS + Xcode。项目只保留 Android 与 iOS 两个平台（`android/`、`ios/`）。

```bash
flutter pub get

# 1) 开发调试（连接 Android / iOS 设备或模拟器；用 flutter devices 查看设备 ID）
flutter run -d <device-id>

# 2) 构建安装包
flutter build apk --release         # Android APK（上架用 flutter build appbundle --release）
flutter build ios --release         # iOS（需 macOS + Xcode，配置签名后安装）

# 3) 静态检查与测试
dart analyze lib
dart analyze test
flutter test

# 4) 仅当修改了数据库表结构后需要重新生成 Drift 代码（当前 schemaVersion = 3）
dart run build_runner build --delete-conflicting-outputs
```

**第一次使用**需要先进入「设置 → AI 分析通道」填写真实接口：默认通道是「两段式 ASR + LLM」（内置 VoxNexus 离线转写 → 文本模型评估），只需填 OpenAI 兼容的 Base URL、API Key 与模型名并保存；也可以切到「多模态直连」（OpenAI 兼容 / Gemini）。未配置完整时，复盘 / 预训练页会提示缺少什么并拦截发起。配置完成后：任选一个场景 → 开始复盘 / 预训练 → 点麦克风录一段（或切到「上传音频」）→ 完成 → 开始复盘 / 开始预训练，即可看到完整报告。

**Android release 签名**：在 `android/key.properties` 提供 `keyAlias`、`keyPassword`、`storePassword`、`storeFile`（keystore 路径，相对 `android/app` 或绝对路径）即启用正式签名；该文件与 `*.jks` / `*.keystore` 已被 `android/.gitignore` 忽略，不会入库。未提供时 `release` 构建会安全回退到 debug 签名，仅适合本地 `flutter run --release` 验证，**不能用于上架**。

---

## 页面与路由

| 路由 | 页面 | 说明 |
| --- | --- | --- |
| `/scenarios` | 场景（底部 Tab 1） | 首页：大标题「沟通复盘」+ 定位副标题、一句话说明、统计、场景卡片、卡片菜单（编辑 / 复制 / 恢复官方默认 / 归档）、底部「已归档场景」 |
| `/history` | 复盘（底部 Tab 2） | 统计、搜索、场景筛选、按日期分组的记录卡片（查看报告 / 删除记录） |
| `/profile` | 我的（底部 Tab 3） | 未登录占位（头像、「游客模式」标签、登录 / 注册入口）、常用功能列表（复盘记录、设置、帮助与反馈、关于）、版本与本地存储提示 |
| `/settings` | 设置（全屏） | 从「我的 → 设置」或复盘页「调整通道」进入，带返回键；AI 配置、场景包、实时语音预训练、数据与隐私、关于 |
| `/login` | 登录（全屏） | 账号 / 密码输入（密码可显隐）、忘记密码（占位提示）、协议勾选、登录按钮（仅本地提示）、去注册；仅页面展示 |
| `/register` | 注册（全屏） | 手机号、验证码（获取验证码，仅本地提示）、设置密码（6–20 位、可显隐）、协议勾选、注册按钮（仅本地提示）、去登录；仅页面展示 |
| `/scenarios/new`、`/scenarios/:id/edit` | 场景新建 / 编辑（全屏） | 基本信息、考核维度、引导题目、分析 Prompt、最终预览、修订历史 |
| `/scenarios/:id/practice` | 复盘 / 预训练（全屏） | 目的切换（复盘 / 预训练）、题目、录音 / 上传、补充备注、当前通道提示、开始复盘 / 开始预训练 |
| `/sessions/:sessionId` | 结果报告（全屏） | 即历史记录的报告页，版本切换、调整 Prompt 并重析；总分卡下方为「继续和 AI 聊」入口 |
| `/sessions/:sessionId/chat?resultId=&ask=` | 追问对话（全屏） | 报告后的 AI 多轮追问：`resultId` 指定对话绑定的分析版本（缺省取最新版），`ask` 非空时进入后自动发送首条追问；气泡消息（用户右 / AI 左）、复制回复、空状态建议追问、AI 思考中提示、失败重试上一条、底部多行输入栏（单条最多 2000 字） |
| `/realtime?scenarioId=` | 实时语音预训练（全屏，占位） | 预留能力说明、场景选择、提示词预览、路线图 |

---

## 目录结构

```text
lib/
  app/                    路由（go_router）、底部 Tab 外壳
  core/
    database/             Drift 数据库、表定义与连接（app_database.dart / .g.dart）
    platform/             录音适配、音频存储（应用私有目录文件）、字节流播放器
    prompt/               双层 Prompt 拼装、占位符校验、系统锁定层
    theme/ ui/            主题（ios26 液态玻璃）、色板、壁纸与通用组件（卡片、弹窗、Toast、播放条等）
  features/
    scenarios/            场景模型、仓库、预置场景、场景包导入导出、列表与编辑页
    practice/             复盘 / 预训练页、结果页、历史页、追问对话页、录音上传、会话与追问服务、Provider、SessionPurpose
    analysis/             AI 分析接口、OpenAI 兼容 / Gemini 分析器、内置 ASR 适配、JSON 解析与校验
    auth/                 登录 / 注册页面（仅页面展示，未接入账号体系）
    profile/              我的页面（未登录占位、登录注册入口、常用功能列表）
    realtime_voice/       实时语音预训练占位页与预留骨架
    settings/             设置页、AI 配置模型与校验、维护服务（清理音频 / 清空数据）
assets/asr/voxnexus/      内置模型目录（offline/、offline-int8/、int8/；已随仓库提交 offline-int8/ 权重，offline/ 与 int8/ 未入库）
tool/asr_server.py        可选的本机 ASR 侧车（OpenAI 兼容 /v1/audio/transcriptions，运行 VoxNexus-ASR-zh-28M-v1，供「远程 ASR 接口」使用）
test/                     单元测试
docs/ARCHITECTURE.md      架构与需求文档
```

一些约定：

- Material 组件统一从 `package:material_ui/material_ui.dart` 导入（不再使用已弃用的 `package:flutter/material.dart`）；主题基于 `material_ui` + `liquid_glass_widgets`（`GlassThemeData.ios26()`）；`MaterialApp.router` 的 builder 保留透明 `Material` 承接文字样式。
- 领域模型为手写不可变类（未引入 freezed / json_serializable），只有 Drift 使用 build_runner。
- Riverpod 3.5 的 `AsyncValue` 没有 `valueOrNull`，项目统一使用 `.value`。
- 大页面（报告页 `result_page.dart`、场景编辑页 `scenario_editor_page.dart`、设置页 `settings_page.dart`）按 `xxx_page_parts/*.dart` 的 `part` 文件拆分：分段构建 / 逻辑方法放在同库的 `extension ... on _XxxPageState` 中，可照常访问 State 私有成员且调用点不变；扩展不能直接调用受保护的 `State.setState`，统一走 State 里的 `_setState` 包装。纯搬运式拆分，行为与样式不变。

---

## AI 配置说明

进入「设置 → AI 分析通道」：

| 通道 | 支持供应商 | 需要填写 | 适用场景 |
| --- | --- | --- | --- |
| 两段式 ASR + LLM（默认） | 仅 OpenAI 兼容接口 | API Base URL、API Key、模型名称 + 第一段转写方式（默认「内置 VoxNexus」，当前构建已放入 offline-int8 权重，可按需按上文放入 offline/ 或 int8/ 后重建；切到「远程 ASR 接口」时再填 ASR 模型、可选独立 Base URL / Key）+ 第二段文本模型 | 先转写再评估；第一段默认在设备内离线转写（不需要 ASR 地址与 Key），也可走远程 ASR |
| 多模态直连 | OpenAI 兼容接口 / Gemini | API Base URL、API Key、模型名称（均需自行填写，例如 `gpt-4o-mini` / `gemini-2.5-flash`，或支持音频输入的模型） | 把音频与 Prompt 一次发给多模态模型；上传的 mp3 / wav 最稳妥 |

- **地址、模型与密钥全部由你自己填写**：默认配置（`AiConfig.defaults`）里的 `baseUrl`、`model`、`apiKey`、`asrModel` 都为空，不预填任何供应商的地址或模型；设置页输入框里的 `https://api.openai.com/v1`、`gpt-4o-mini`、`gemini-2.5-flash` 等只是占位提示。切换供应商只改变请求格式与鉴权方式（Gemini 用 `x-goog-api-key`），不会改写你已填（或留空）的内容；切到 Gemini 时若当前是两段式会自动切回多模态直连并提示。
- **重试与取消**：真实通道只在连接失败、连接超时与 HTTP 5xx / 429 时自动重试一次（间隔 0.9 秒）；发送 / 接收超时、4xx 与用户取消不重试，避免一次超时被拖成两倍等待（`isRetryableAiError`）。分析 / 重析进行中可点「取消分析」立即中止请求，音频与会话保留并记为失败（错误信息为「已取消分析…」），可直接重试同一个会话。
- 选择 Gemini 时再点「两段式」会自动切回 OpenAI 兼容并提示。
- 保存前会校验必填项，错误以 Toast 提示，不会写入半截配置；「恢复默认」会先确认，然后恢复为默认配置（两段式 ASR + LLM、OpenAI 兼容接口，并清空已填写的 Base URL、模型与密钥）。
- 未配置完整时（例如没填 API Key）：设置页保存会被拦截；复盘 / 预训练页会显示缺少的配置并拦截发起，报告页重析与追问也会给出同样的中文提示。
- **密钥不落 SQLite**：API Key 与 ASR API Key 写入系统安全存储（Android 用 Keystore 包装的 AES-GCM 加密，iOS 用 Keychain；`flutter_secure_storage`），数据库里的 AI 配置只保留通道、地址、模型与温度等非敏感字段。旧版本把密钥明文写在 SQLite 里，首次读取时会自动迁移到安全存储并把库里的明文抹掉；安全存储暂时不可用时回退读取旧值，不会让应用卡住。密钥不会上传到除你配置的 AI 接口以外的任何地方；建议使用临时 / 限额 Key。导出场景包不包含密钥。「清空全部数据」会一并删除安全存储中的密钥。
- 真实通道未附带任何密钥，需要你自行在设置页填写。

### 内置离线语音转写（VoxNexus-ASR-zh-28M-v1）

两段式通道的第一段（ASR）默认由 **App 内置**的端侧模型 [VoxNexus-ASR-zh-28M-v1](https://huggingface.co/voxnexusai/VoxNexus-ASR-zh-28M-v1)（28M 参数 Zipformer2，中文含中英混说，流式 12.76% / 离线 11.35% CER）完成：通过 `sherpa_onnx` 2.0.4 在 Android / iOS 设备内直接运行，不需要 Python 侧车、ASR 地址或 Key。音频只在当前设备内转写，只有转写稿与声学摘要会发给第二段文本模型。

模型权重受 VoxNexus ASR Community License 1.0 约束：评测、研究与商用均可免费使用；商用前需在 [社区许可注册页](https://voxnexus.ai/community-license/register) 免费注册，商用产品需展示 “Powered by VoxNexus”。仓库已提交 `offline-int8/` 权重（约 32 MB，首次克隆会一并拉取），放在 `assets/asr/voxnexus/` 下的权重会随构建一起打包；`offline/` 与 `int8/` 权重未入库，需要时按下方步骤自行下载。

**当前已放入的权重（`offline-int8/`）**

- 目录：`assets/asr/voxnexus/offline-int8/`，包含 `encoder.onnx`、`decoder.onnx`、`joiner.onnx`、`tokens.txt` 四个模型文件（共约 32 MB），以及 `LICENSE`、`NOTICE`、`SOURCE.txt`。
- 来源：魔搭社区公开镜像 [`hedonist/VoxNexus-ASR-zh-28M-v1`](https://modelscope.cn/models/hedonist/VoxNexus-ASR-zh-28M-v1)；镜像说明称其为官方 `voxnexusai/VoxNexus-ASR-zh-28M-v1`（revision `99550627df0e9ec343914bf922612a6c3043180e`）的未修改副本。官方 Hugging Face 与魔搭仓库都需要登录并同意许可后才能下载（匿名访问返回 401 / 404），因此本次从该镜像下载。
- 校验：四个模型文件与 `LICENSE`、`NOTICE` 的 SHA-256 均与镜像清单、魔搭文件接口一致（记录在 `SOURCE.txt`）；由于官方仓库受门控，**未能与官方哈希交叉核对**。
- 这是官方 README 推荐的 `offline-int8/` 全上下文离线导出（动态 INT8），使用 `OfflineRecognizer` 整段离线识别；精度低于 FP32 `offline/`，但高于把流式 `int8/` 整段送入。

**App 的模型选择顺序**：`offline/`（FP32 整段离线，约 100 MB，精度最好）→ `offline-int8/`（动态 INT8 整段离线，约 32 MB）→ `int8/`（流式导出，约 28 MB，整段送入后补 0.66 s 静音再取结果）。每个目录都要求四个文件齐全；三者都不完整时设置页提示「未找到内置模型」并拦截保存。

如需改用精度最好的 FP32 `offline/` 或更小的流式 `int8/`，可自行从官方仓库下载（Hugging Face 需先 `hf auth login` 并在模型页同意许可；也可用魔搭 `modelscope download --model voxnexusai/VoxNexus-ASR-zh-28M-v1 ...`）：

1. **下载并放入模型文件**（在项目根目录执行）：

   ```powershell
   pip install -U huggingface_hub
   hf download voxnexusai/VoxNexus-ASR-zh-28M-v1 config.json offline/encoder.onnx offline/decoder.onnx offline/joiner.onnx offline/tokens.txt offline/SHA256SUMS offline/export_info.json --local-dir tool/asr_models/voxnexus-asr-zh-28m
   New-Item -ItemType Directory -Force assets/asr/voxnexus/offline | Out-Null
   Copy-Item tool/asr_models/voxnexus-asr-zh-28m/offline/encoder.onnx, tool/asr_models/voxnexus-asr-zh-28m/offline/decoder.onnx, tool/asr_models/voxnexus-asr-zh-28m/offline/joiner.onnx, tool/asr_models/voxnexus-asr-zh-28m/offline/tokens.txt assets/asr/voxnexus/offline/
   ```

   - 换成流式 `int8/`：把上面命令里的 `offline/` 全部换成 `int8/`，下载到 `assets/asr/voxnexus/int8/`。App 只在 `offline/` 与 `offline-int8/` 都不完整时才使用 `int8/`。
   - 换成动态 INT8 整段离线导出：把 `offline/` 换成 `offline-int8/`，放到 `assets/asr/voxnexus/offline-int8/`（官方 `offline-int8/` 没有 `export_info.json`，只需要四个模型文件与 `SHA256SUMS`）。
   - 放好 FP32 `offline/` 后无需删除 `offline-int8/`，App 会自动优先使用 `offline/`。

2. **重新构建**：

   ```powershell
   flutter pub get
   flutter build apk --release      # Android
   flutter build ios --release      # iOS（在 macOS 上执行）
   ```

3. **在 App 里使用**（设置 → AI 分析通道 → 两段式 → 转写方式）：
   - 转写方式选「内置 VoxNexus」，下方会显示模型状态：已就绪（含导出目录，当前构建会显示「使用 offline-int8 整段离线导出」）/ 未找到（附放置说明）。
   - 只需要填写第二段文本评估的 OpenAI 兼容接口（Base URL / Key / 模型）。内置模型未就绪时保存会被拦截并提示缺哪些文件。

说明：

- **首次转写需要加载模型**：首次调用会把模型文件复制到应用支持目录并初始化识别器，通常需要数秒到十几秒（视设备性能而定），之后识别器缓存在进程内，后续转写明显更快；首次加载时内存占用会上升。
- **音频解码**：WAV 直接解析，mp3 / m4a / aac / ogg / webm 交给 `ffmpeg_kit_flutter_new` 解码为 16 kHz 单声道。
- 识别结果是纯文本，同音字、标点与英文大小写可能有误差，第二段 LLM 会按语境理解与校对；模型只支持中文，不含方言与其它语种。
- 想继续用云端或自建 ASR 时，把转写方式切到「远程 ASR 接口」，填写 ASR 模型名称、ASR Base URL、ASR API Key（留空复用上方配置）。仓库里的 `tool/asr_server.py` 保留为可选的本机侧车：`python tool/asr_server.py` 监听 `http://127.0.0.1:8765/v1`，模型名填 `VoxNexus-ASR-zh-28M-v1`，Key 填任意非空字符串（如 `local`）；模型目录默认 `tool/asr_models/voxnexus-asr-zh-28m`，与上面的下载命令一致。手机要连这台电脑时，启动加 `--host 0.0.0.0` 并让手机与电脑在同一 Wi-Fi，ASR Base URL 填电脑的局域网地址（明文 HTTP 需按「平台说明与注意事项」配置）。
- 内置引擎走官方 ONNX 导出 + 开源 sherpa-onnx（CPU）。官方另提供体积更小的 MNN W8 包及其 C++ 运行时 VoxNexus-sherpa-mnn，本项目没有接入。

---

## 场景包格式

「设置 → 场景包」可以把全部场景导出为 JSON 备份或分享给他人，也可以导入别人分享的场景包：

```json
{
  "format": "communication-scenario-pack",
  "formatVersion": 1,
  "exportedAt": "2026-12-29T17:25:00.000Z",
  "scenarios": [
    {
      "code": "product-pitch-demo",
      "name": "产品路演",
      "description": "向投资人用 3 分钟讲清楚产品价值与商业模式。",
      "iconKey": "briefcase",
      "accentColor": "#1E9E8A",
      "rubric": [
        { "name": "价值主张", "weight": 50, "hint": "是否一句话说清解决什么问题" },
        { "name": "表达感染力", "weight": 50 }
      ],
      "promptTemplate": "你是一位资深投资经理。场景：{{scenario_name}}。维度：{{rubric_list}}。题目：{{question_text}}。时长：{{duration_sec}} 秒。备注：{{custom_note}}。",
      "samplePrompts": ["请用一句话介绍你的产品", "为什么是现在做这件事？"],
      "realtimeSystemPrompt": "你是一位犀利的早期投资经理，请围绕用户价值与商业化连续追问。"
    }
  ]
}
```

导入规则：

- 与已有**自定义场景**的 `code` 相同 → 更新该场景（Prompt / 维度变化时生成新版本）；
- 与**预置场景**的 `code` 相同 → 作为自定义副本导入，绝不覆盖预置内容，并在结果弹窗里给出提示；
- `code` 为空或不冲突 → 新建为自定义场景；
- 校验失败（未知占位符、维度数量 / 权重不合法等）的条目会跳过并在结果中说明；`formatVersion` 高于当前支持的版本时拒绝导入。

- 合法 `iconKey`：`graduation-cap`、`landmark`、`briefcase`、`presentation`、`handshake`、`message-circle`、`mic`、`users`。
- 合法 `accentColor`：`#4F6BFF`、`#C4453C`、`#1E9E8A`、`#D9822B`、`#9B4FD6`、`#2F7FD6`、`#C2557A`、`#5B6B7F`。
- 导出内容包含全部可用场景（含预置），**不包含**复盘 / 预训练记录、分析报告与密钥。

---

## 数据与隐私

- 所有场景、复盘 / 预训练记录、分析版本、报告后的 AI 追问对话、AI 配置（不含密钥）都保存在设备本机的数据库（当前 `schemaVersion = 3`：v2 新增 `practice_sessions.purpose` 区分复盘 / 预训练，旧库启动时自动加列，历史记录默认为复盘；v3 新增 `follow_up_messages` 表与 `(result_id, created_at)` 索引，旧库启动时自动建表，追问对话按分析结果版本归属，删除记录或「清空全部数据」时一并删除）；AI 接口的密钥单独存在系统安全存储（Android Keystore / iOS Keychain）；音频保存在应用私有文档目录下的 `communication_audio/` 目录，卸载 App 会一并清除。
- **追问对话的数据去向**：发送追问时，会把本次场景名、题目、备注、得分、维度、转写稿（截断 4000 字）、问题诊断、改写示范、行动清单以及最近 16 条对话一并发给你在设置里配置的 AI 接口；消息正文与回复所用模型名保存在本机数据库，不会发往其它地方。
- **中断恢复**：分析只在 App 当前进程内执行。如果分析过程中 App 被系统回收或用户强杀，记录原本会一直停在「分析中」；现在每次启动时会把这类残留记录统一标记为「分析失败」，报告页提示「上次分析没有完成（App 被关闭或系统中断），请重试。」，音频与记录都不丢，点「重试复盘」即可，不会重复创建记录。
- **仅清理音频（保留文字报告）**：删除全部原始录音与上传文件，文字报告、转写稿、历史记录保留，之后报告页会提示没有保存原始音频且不再显示播放条。
- **清空全部数据**：删除所有场景、记录、报告、音频与 AI 配置，并恢复为 5 个官方预置场景和默认配置；不可撤销，有二次确认。

---

## 平台说明与注意事项

1. **权限**：首次现场录音时系统会请求麦克风权限（Android 的 `RECORD_AUDIO` 与 iOS 的 `NSMicrophoneUsageDescription` 已在工程中声明）。若之前拒绝过，需要到系统设置中为「沟通复盘」开启麦克风权限，或改用「上传音频」。
2. **网络与明文 HTTP**：多模态直连、两段式远程 ASR 与文本评估需要设备联网，调用云端接口使用 HTTPS。若把 Base URL 指向电脑上的 `python tool/asr_server.py` 侧车或其他自建服务（如 `http://192.168.x.x:8765/v1`），Android 9+ 默认禁止明文 HTTP，iOS 的 ATS 也会拦截；调试时可改用 HTTPS 隧道，或在 `android/app/src/main/AndroidManifest.xml` 的 `<application>` 上添加 `android:usesCleartextTraffic="true"`（或更细粒度的 network security config），并在 iOS 的 `Info.plist` 中配置对应的 ATS 例外。工程已自带 `android/app/src/main/res/xml/network_security_config.xml`，仅对 `127.0.0.1` 与 `localhost` 放行明文 HTTP，供 just_audio 的本地代理做试听与时长探测；其它域名仍只允许 HTTPS，指向局域网自建服务时仍需按上面的方式自行配置。
3. **录音格式与上传**：现场录音在原生端录制为 AAC-LC / 24 kHz / 单声道 / 64 kbps 的 `m4a`，单次最长 15 分钟（约 7 MB，低于 25 MB 上限）；上传支持 mp3 / m4a / wav / aac / ogg / webm，单个文件不超过 25 MB、时长不超过 15 分钟。
4. **宽屏 / 窄屏**：宽屏（≥ 760 逻辑像素，如平板横屏）时场景编辑页为左右两列，窄屏自动改为单列；页面内容最大宽度按页设定（首页 1040、场景编辑 760–960、复盘记录与设置 840、报告 800 / 空态 640、复盘页 760、实时语音 780），两侧留白与背景不受影响。
5. **iOS 构建环境**：`ios/` 工程已配置（最低 iOS 15.0），但必须在 macOS + Xcode 上执行 `flutter build ios` / `flutter run` 并配置签名团队；Windows / Linux 只能构建 Android。
6. **安装包体积**：`ffmpeg_kit_flutter_new` 会明显增加安装包体积；当前已放入的 `offline-int8/` 权重约 32 MB。若再放入 FP32 `offline/` 会额外增加约 100 MB（届时优先加载 `offline/`）。

---

## 测试与已验证范围

- `dart analyze lib` / `dart analyze test`：No issues found（含已弃用 API 检查）。
- `flutter test`：91 个用例全部通过（其中 3 个为登录 / 注册 / 我的页面冒烟用例，1 个为大标题页静止 / 上滑后导航栏标题渐显用例，12 个为报告后 AI 追问对话；7 个为设置仓库的安全存储用例——密钥只进安全存储 / SQLite 无明文、`watchAiConfig` 合并密钥、旧明文迁移并抹除、空密钥与恢复默认清理、安全存储失败回退；5 个网络重试 / 取消行为用例与 10 个基于内存 Drift 的 `PracticeService` / `FollowUpService` 编排集成用例——建会话、真实通道分析（假 HTTP 适配器）与多版本、未配置拦截、音频缺失失败留痕、重析失败保留旧版、取消分析、级联删除、启动清理残留 `analyzing`、追问落库与拦截、追问取消等待后重试、连续追问时间戳严格递增；其余覆盖内置模型探测（offline 优先、offline-int8 次之、仅 int8 回落流式导出、文件不齐不可用）与本地转写引擎的错误分支、WAV 解析与重采样、场景模型与 Rubric 编解码、`decodeStringList` 对纯字符串与旧对象条目的兼容、`encodeAnalysisList` 往返、Prompt 拼装与占位符校验、AI 配置校验与供应商占位示例、分析 JSON 解析与兜底、远程分析器请求构造与错误映射、基础组件与导航冒烟）。
- 去除 H5 后已确认 `lib/`、`test/`、`pubspec.yaml`、`tool/` 中不再包含 Web 条件导出、`package:web`、`dart:js_interop`、`kIsWeb`、`DriftWebOptions`、`web/` 目录与 `tool/serve_web.py`；`flutter pub get` 正常解析。
- **H5 移除前的浏览器实测（历史验证，仅作参考）**：液态玻璃改版后的首页、设置页、复盘 / 预训练页、报告页、复盘记录页、场景编辑页与实时语音占位页的布局、磨砂标题栏与交互，以及 AI 通道切换与保存校验、场景包导出 / 导入、录音 → 分析 → 多版本切换、仅清理音频、清空全部数据、内置 ASR 设置页状态与保存拦截等流程，均是在已移除的 Web 运行时上完成的。这些结果只能说明共享的界面与业务逻辑代码在当时行为正确，不代表 Android / iOS 真机表现。
- **已放入的 `offline-int8/` 权重冒烟验证（Python sherpa-onnx 2.0.4）**：在 Windows 上用官方 README 相同的 `OfflineRecognizer.from_transducer` 参数（`modified_beam_search`、`max_active_paths=4`、`blank_penalty=0.6`）加载 `assets/asr/voxnexus/offline-int8/` 的四个文件，模型加载约 3.19 秒；对系统中文语音合成（Microsoft Huihui，16 kHz 单声道 16-bit PCM）的 9.60 秒测试语音解码约 0.45 秒，识别结果与原文一致（仅中文逗号变为半角）。这只说明模型文件可被 sherpa-onnx 离线识别器正确加载与解码，不代表 Flutter 原生端已在真机验证。- **Android 模拟器实测（MuMu 模拟器，Android 15 / API 35，x86_64，debug 构建）**：用 `flutter build apk --debug --target-platform android-x64` 构建并安装到模拟器（需 JDK 17+，本机用 JDK 21，以及 Android SDK：platform 35/36、build-tools 36.0.0、NDK 28.2）。已验证：首页、设置页、复盘 / 预训练页正常渲染；设置页在两段式下显示「内置模型已就绪：使用 offline-int8 整段离线导出」；上传 9.6 秒 WAV 后预览稳定显示「已上传音频 · WAV · 0:10 · 299.9 KB」，试听进度从 0:00 正常推进到 0:05 且无报错；用占位 Key 触发两段式分析时，四个模型文件被复制到应用私有目录 `files/asr_models/voxnexus/offline-int8/`，随后报错为第二段 LLM 的「AI 分析失败：请求超时」（没有真实密钥时的预期结果），而不是「内置语音转写失败」或「语音转写结果为空」，说明第一段内置转写在 x86_64 模拟器上实际完成。期间发现并修复了一个真实 Android 问题：just_audio 的 `StreamAudioSource` 通过 `http://127.0.0.1:<port>` 本地代理提供内存音频字节，被 Android 9+ 的明文 HTTP 策略拦截，导致上传后时长探测返回 0 并报「无法解析该音频文件」、试听也会失败；现在通过只放行回环地址的 `network_security_config.xml` 解决。

**未覆盖 / 已知限制**

- **实体真机与 iOS 尚未回归**：Android 只在同主机的 MuMu 模拟器（x86_64，debug 构建）上跑过，尚未在实体 Android 手机（arm64-v8a）与 iOS 设备上验证；现场录音与麦克风权限弹窗、非 WAV 音频的 FFmpeg 解码、`int8/` 流式回退路径、真机上的玻璃折射效果仍未实测；iOS 构建需要 macOS + Xcode，本轮未执行。
- **内置 ASR 的验证范围**：`offline-int8/` 已在 Android 模拟器上通过两段式流程实际完成模型复制、加载与整段转写（9.6 秒 WAV，从点击到进入 LLM 请求约 1–2 秒），但转写文本未做人工准确率核对，首次加载的内存占用也未测量；`OnlineRecognizer`（`int8/` 流式）在任何平台都还没实际跑过（当前也未放入 `int8/` 权重）；FP32 `offline/` 权重尚未放入。
- **权重来源**：`offline-int8/` 权重来自魔搭第三方镜像，SHA-256 只与镜像清单核对过，未能与官方哈希交叉核对。
- 真实 AI 通道未能在模拟器上拿到真实回复：仓库与测试中不含任何密钥，真实通道由编译、单元测试与逻辑检查保证请求格式；在 MuMu 模拟器上使用设备已配置的真实接口实测时，模拟器到接口的 TCP 可连通，但两段式分析的第一段内置转写完成后，第二阶段 LLM 请求两次等满 180 秒接收超时仍无返回，页面按预期报「AI 分析失败：请求超时」并保留重试入口（无法区分是模拟器代理链路问题还是该推理模型本身耗时超过 3 分钟）。同一页面随后曾用现已移除的 Mock 演示通道完成界面端到端验证（内置转写完成并生成报告 → 报告页出现追问入口卡片 → 点建议追问进入对话页自动发送 → 手动发送第二轮 → 返回报告再进入消息仍在 → 强杀重启后对话记录仍在）；Mock 通道已移除，当前所有分析与追问均走真实接口，真机端到端仍待验证。首次在真机使用真实通道时，请先用短音频或一条追问验证连通性与耗时。
- 实时语音预训练为占位能力，未接入 WebRTC / 实时语音引擎。

---

## 常见问题

**Q：点麦克风没反应或提示无法录音？**
A：首次使用请在系统弹窗中允许麦克风权限；若之前拒绝过，到系统设置里为「沟通复盘」开启麦克风权限，或改用「上传音频」。

**Q：分析报错「网络连接失败」？**
A：检查设备网络与设置里的 Base URL 是否可访问；若 Base URL 是明文 `http://` 地址（例如电脑上的本机侧车），Android / iOS 默认会拦截，处理方式见「平台说明与注意事项」。

**Q：重新构建 / 升级 App 后数据还在吗？**
A：数据保存在设备上的应用私有目录与本地数据库，覆盖安装升级不会清空；卸载 App 或执行「清空全部数据」才会删除。

**Q：想导出备份？**
A：设置 → 场景包 → 导出场景包（只含场景，不含复盘记录与密钥）。复盘记录当前仅保存在本机。

**Q：从旧版本升级后历史记录没有「预训练」标记？**
A：数据库从 v1 自动升级到 v2，新增的 `purpose` 字段默认值为 `review`，因此旧记录统一视为复盘；新发起的预训练会标记为预训练。旧版本写入的「做得好的地方 / 行动清单」若为对象形态，也会在展示时自动兼容还原为纯文本。

**Q：报告页的「继续和 AI 聊」发送后一直显示「AI 正在思考…」或失败？**
A：追问沿用「设置 → AI 分析通道」里的配置，需要先填好 Base URL、API Key 与模型；未配置完整时会直接提示并拦截，不会发出请求。推理型模型可能要 1–2 分钟才返回，请保持页面打开；等太久可以点思考气泡右侧的「取消等待」（或底部发送按钮），已发出的追问会保留，之后点「重试上一条」即可。失败时追问同样保留，可直接点「重试上一条」，或点右上角返回报告后再进入。单条追问最多 2000 字。

**Q：内置模型来自哪里？可以换成别的吗？**
A：当前构建放入的是魔搭社区公开镜像提供的官方 `offline-int8/` 整段离线导出（约 32 MB）。想换成 FP32 `offline/` 或流式 `int8/`，按「内置离线语音转写」一节的命令下载到对应目录后重新构建即可；App 按 `offline/` → `offline-int8/` → `int8/` 的顺序选择。
