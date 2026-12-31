# 沟通能力提升 App 开发架构方案

> **版本**：v1.3（去除 H5，仅保留 Android / iOS；新增报告后 AI 追问对话）  
> **更新日期**：2026-12-31  
> **目标平台**：Android / iOS  
> **UI 组件库**：[`sdegenaar/liquid_glass_widgets`](https://github.com/sdegenaar/liquid_glass_widgets)  
> **当前边界**：无登录与用户体系；数据直接存储在本地 SQLite；支持自定义场景与独立编辑 Prompt；暂不包含具体实现代码。

> **v1.2 与 v1.1 要点（与下文 v1.0 描述不一致处，以本框与源码为准）**
>
> - **平台范围（v1.2）**：仅保留 Android / iOS 原生端；H5 / Web 的条件导出、`web/` 目录、`tool/serve_web.py` 与 `package:web` 依赖已移除，内置 ASR 只在原生进程内运行（模型选择顺序 `offline/` → `offline-int8/` → `int8/`）。当前本地已放入 `offline-int8/` 权重（魔搭公开镜像，约 32 MB），`offline/` 与 `int8/` 未放入。
> - **产品定位**：应用名“沟通复盘”，定位“复盘 · 预训练”，不再使用“练习 / 对练”作为功能名。场景内先选目的 `SessionPurpose { review, pretrain }`（`lib/features/practice/domain/session_purpose.dart`），标题、按钮、引导提示、分析中文案、记录标签均随目的切换；数据库新增 `practice_sessions.purpose TEXT NOT NULL DEFAULT 'review'`（v2 通过 `onUpgrade` 自动加列，旧记录视为复盘；v3 新增 `follow_up_messages` 后当前 `schemaVersion = 3`）。
> - **报告后 AI 追问对话（v1.3，schemaVersion = 3）**：报告页新增「继续和 AI 聊」入口，进入 `/sessions/:sessionId/chat?resultId=&ask=`。新表 `follow_up_messages` 按分析结果版本归档多轮追问（`role` user/assistant、`content`、`model_name`、`created_at`，索引 `(result_id, created_at)`）；`onUpgrade` 从 v2 自动建表与索引，`deleteSessionCascade` / `clearAllData` 一并清理。发送时由 `buildFollowUpSystemPrompt` 把场景、题目、备注、分数、维度、转写稿（截断 4000 字）、问题诊断、亮点、改写示范与行动清单拼成 system 提示，带最近 16 条历史（`kFollowUpHistoryLimit`）发往当前配置的通道：OpenAI 兼容走 `/chat/completions`（两段式用文本模型 `effectiveTextModel`）；Gemini 直连走 `models/{model}:generateContent`（`systemInstruction` + `contents`，assistant→model、首条必须 user、连续同角色合并）。回复以纯文本落库并记录 `model_name`；失败时保留用户消息并提供「重试上一条」。代码见 `features/practice/domain/follow_up_models.dart`、`data/follow_up_service.dart`、`presentation/follow_up_chat_page.dart`。
> - **仅真实通道（移除 Mock）**：Mock 演示通道、样例分析脚本、`mock_analyzer.dart` 与相关测试数据已全部删除；`AnalysisChannel` 只保留 `direct`（多模态直连）与 `twoStage`（两段式 ASR + LLM），默认 `twoStage`；旧的 `channel: "mock"` 配置读取时自动回落到 `twoStage`（`AnalysisChannel.parse` 的兜底值）。`AiConfig.validate()` 不再有免检分支：未填 Base URL / API Key / 模型时，设置页保存前拦截，`PracticeService.analyzeSession` 与 `FollowUpService` 在发请求前拦截并给出中文提示，练习页通道卡片会显示「AI 通道尚未配置完整：…」并引导到设置。默认配置的 `baseUrl`、`model`、`apiKey`、`asrModel` 全部为空，不预填任何供应商的地址或模型（`AiProvider.exampleBaseUrl` / `exampleModel` 只用作输入框占位提示）；切换供应商或通道不会预填或改写已填写内容。
> - **视觉方案**：`GlassThemeData.ios26()`（原 v1.0 计划的 `classic` 已替换）；颜色系统保持克制：`AppBackground` 为中性浅灰纵向渐变（无彩色光斑、渐变或发光）；`AppPalette` 仅保留一个品牌强调色（`brand` 作填充/图标、`brandDeep` 作文本与实心按钮）、中性墨色/表面色与可访问的深色语义色（`success #1E7B34`、`warning #A05A00`、`danger #D70015`、`info #0060DF`）；场景主题色只用于场景图标底与卡片小图标。`MaterialApp.router` 的 builder 保留透明 `Material` 承接文字样式，并显式声明 `zh_CN` 本地化。
> - **优先使用库现成组件（共享层薄封装，页面 API 基本不变）**：`SectionCard` → `GlassContainer(LiquidRoundedSuperellipse)`；`PrimaryButton` / `SecondaryButton` → `GlassButton.custom`；`LinkButton` → 透明 `GlassButton.custom`；`AppTextField` → `GlassTextField` / `GlassTextArea`；`SegmentedTabs` → `GlassSegmentedControl`；`ChoicePill` → `GlassToggle.button`；`LoadingView` → `GlassProgressIndicator.circular`；`AudioPlayerBar` 使用 `GlassButton` + `GlassProgressIndicator.linear`；底部 Tab 为 `GlassTabBar.bottom`。
> - **例外**：`TagPill`（只读小标签）为浅底描边胶囊 `Container`，因为库的 `GlassChip` 在 1.35 已弃用，且在窄 `Wrap` 中会把文字截成省略号；`GlassWell` 为更轻的浅色内嵌提示块。
> - **视觉规范（样式改版约定）**：玻璃只用于标题栏、底部导航、主操作按钮、分段控件、输入框等功能层，内容卡片/内嵌提示块（`SectionCard` 默认半径 24、`GlassWell` 中性白 0.55）保持中性；每屏着色主操作只保留一两个；`PrimaryButton` 默认 `brandDeep` 且无发光，`ChoicePill` / `SegmentedTabs` / `Slider` 的发光半径统一为 0；`TagPill` 默认中性墨色（底 8% / 描边 16%）；`CardHeader` 图标默认中性（ink 6% 底、36 尺寸、图标 18），仅显式传 `iconColor` 才着色；报告页维度数字与维度条统一用墨色与品牌蓝，语义色只留给分数、问题诊断与失败状态；字重用 `AppText`（display 32/w700、pageTitle 30/w700 + pageSubtitle 14/w400、navTitle 17/w600、h2 20/w600、h3 16/w600、body 15/w400、caption 13/w400），禁用 w800 及以上；间距按 4px 节奏（卡片之间 16）；主按钮高 52（小号 44），所有可点控件触控高度 ≥ 44pt。
- **页面宽度**：`PageScroll.maxWidth` 首页 1040、场景编辑 760–960、复盘记录与设置 840、报告 800（空态 640）、复盘页 760、实时语音 780，窄屏自动收缩。
- **顶栏与返回**：三个底部 Tab 页（场景 / 复盘 / 我的）统一使用 `LargeTitleScaffold`（`lib/core/ui/page_header.dart`）——`GlassScaffold` + `SingleChildScrollView`，静止时导航栏透明并只保留右侧操作，页面大标题（`AppText.pageTitle`）与一句副标题直接排在内容顶部；页面上滑超过 48 逻辑像素后导航栏中央渐显紧凑标题（`AnimatedOpacity`）。全屏子页统一用 `GlassAppBar` + `AppBackButton`（`lib/core/ui/app_back_button.dart`：有上一页则 `pop`，直接打开时 `go` 到兜底路由）并居中显示标题。所有 `GlassAppBar` 显式设置 `surfaceStyle: GlassAppBarSurfaceStyle.fullBlur`——`ios26` 主题下 `.automatic` 解析为 `.transparent`，正文滚动时会与居中标题重叠。
> - **网络重试与分析取消**：`isRetryableAiError`（`features/analysis/data/remote_analyzers.dart`）只对连接类错误（connectionError / connectionTimeout）与 HTTP 5xx / 429 重试一次，发送 / 接收超时与用户取消不再重试，避免 180 秒超时后再白等一轮；`OpenAiCompatibleAnalyzer` / `GeminiAnalyzer` / `buildAnalyzer` / `PracticeService.analyzeSession` 支持可选 `CancelToken`，练习页与报告页重析在请求进行中显示「取消分析」，取消后会话记为失败并写入「已取消分析，音频与本次记录已保留，可稍后重试。」，音频与记录保留，可直接重试（数据库结构不变，`schemaVersion` 仍为 3）。追问对话同样支持取消等待：`FollowUpChatClient` / `FollowUpService.send` / `retry` 接受可选 `CancelToken`，等待时思考气泡右侧提供「取消等待」、底部发送按钮临时变为停止键；取消后仅保留已落库的用户追问、不写入 AI 回复，并提示可点「重试上一条」补上回复。
> - **页面骨架**：全屏子页使用 `GlassScaffold(extendBody: true)` + `PageScroll`；`PageScroll` 默认 `appBarInset: true`，顶部留出 `MediaQuery.padding.top + 44 + 12 + top`，避免首屏内容被 `GlassAppBar` 遮挡（若某页自定义 `toolbarHeight` 需同步）。底部 Tab 页使用 `LargeTitleScaffold`，头部留白为 `MediaQuery.padding.top + 44 + 10 + top`。
> - **分析列表存储**：`encodeAnalysisList` 将纯字符串直接写入 JSON 数组；`decodeStringList` 兼容旧数据 / 模型偶发的 `{"text": ...}` 对象条目（依次取 `text/content/value/title`）。
> - **实现落地与 v1.0 草案的差异**（源码为准）：领域模型为手写不可变类（未用 freezed / json_serializable），仅 Drift 使用 `build_runner`；历史记录页位于 `lib/features/practice/presentation/history_page.dart`（没有独立的 `lib/features/history/`）；场景编辑页前后端参数与组件以实际页面为准；验证记录见 `README.md`。

---

## 目录

1. [总体架构与模块划分](#一总体架构与模块划分)
2. [核心页面与交互流程](#二核心页面与交互流程)
3. [双层 Prompt 与自定义场景设计](#三双层-prompt-与自定义场景设计)
4. [录音、上传与 AI 分析链路](#四录音上传与-ai-分析链路)
5. [SQLite 本地数据结构设计](#五sqlite-本地数据结构设计)
6. [外部依赖与开源复用策略](#六外部依赖与开源复用策略)
7. [原生平台与调试注意事项](#七原生平台与调试注意事项)
8. [后续扩展为语音实时沟通的预留设计](#八后续扩展为语音实时沟通的预留设计)
9. [实施阶段与验证里程碑](#九实施阶段与验证里程碑)

---

## 一、总体架构与模块划分

### 1.1 分层架构

采用 **Feature-First + 轻量 Clean Architecture** 分层，在保证测试期开发效率的前提下，将 **平台适配（Android / iOS 原生能力）** 和 **AI 供应商差异** 隔离在接口之后，便于后续平滑接入登录态、云端同步和实时语音通话。

```mermaid
flowchart TD
    subgraph UI["表现层 (Presentation)"]
        LG["liquid_glass_widgets 统一封装层"]
        Pages["场景页 / 场景与Prompt编辑页 / 练习页 / 结果页 / 历史页 / 设置页"]
        State["Riverpod 状态管理 (Notifier / AsyncNotifier)"]
    end

    subgraph Domain["领域层 (Domain)"]
        Models["不可变实体 (Scenario / PromptRevision / Session / AnalysisResult / Turn)"]
        RepoIf["抽象契约 (SessionRepository / AudioCapture / AiAnalyzer / VoiceSession)"]
        Prompt["双层 PromptComposer 拼装器与占位符引擎"]
    end

    subgraph Data["数据与基础设施层 (Data & Platform)"]
        Drift["Drift + SQLite (原生 FFI，应用私有目录)"]
        AudioStore["音频存储适配器 (应用私有目录文件)"]
        Recorder["录音与文件选择器适配器 (record / file_picker)"]
        Player["音频播放器适配器 (just_audio)"]
        AiClient["AI 分析适配器 (多模态直连 / ASR+LLM 两段式)"]
        Net["Dio 网络客户端 (超时 / 重试 / CancelToken / SSE)"]
    end

    Pages --> LG
    Pages --> State
    State --> Models
    State --> RepoIf
    State --> Prompt
    RepoIf -.实现.-> Drift
    RepoIf -.实现.-> AudioStore
    RepoIf -.实现.-> Recorder
    RepoIf -.实现.-> Player
    RepoIf -.实现.-> AiClient
    AiClient --> Net
```

### 1.2 目录模块划分

| 模块路径 | 职责说明 |
| :--- | :--- |
| `lib/app/` | 应用入口、启动初始化（`LiquidGlassWidgets.initialize`、数据库预热、种子场景写入）、路由配置（`go_router`）、主题与玻璃质感全局配置 |
| `lib/core/ui/` | 基于 `liquid_glass_widgets` 的薄封装（`SectionCard`/`GlassWell`、按钮、输入框、分段控件、`ChoicePill`/`TagPill`、播放条、底部导航、`PageScroll`、`LargeTitleScaffold`（Tab 页大标题骨架）、`AppBackButton`（统一返回键）、中性渐变背景层、弹窗 / Toast / 空错加载态） |
| `lib/core/platform/` | 原生平台适配：录音（`recorder_platform_io.dart`：AAC-LC m4a 临时文件）、音频文件存储（`audio_storage_io.dart`：应用私有文档目录） |
| `lib/core/network/` | `Dio` 客户端、统一异常映射、可配置的 Base URL（支持自建代理网关与后期隐藏 Key） |
| `lib/core/database/` | `Drift` 数据库定义、表结构、DAO、原生连接（`driftDatabase`）与 Schema 迁移管理 |
| `lib/core/prompt/` | 双层 `PromptComposer` 拼装器、占位符解析与校验、系统锁定 JSON Schema 定义 |
| `lib/features/scenarios/` | 沟通场景管理：预置场景（考研、公考、面试、教资、销售）、自定义场景创建/复制/归档、独立 Prompt 编辑与历史版本回滚、考核维度与引导题库配置 |
| `lib/features/practice/` | 复盘 / 预训练：`SessionPurpose` 目的切换、实时录音（计时 / 暂停续录 / 取消）、音频上传、格式/大小/时长校验、试听预览、补充备注、发起分析、结果报告页与复盘记录页（`history_page.dart`） |
| `lib/features/analysis/` | AI 分析：分析进度状态机、结构化建议展示（总评、维度得分、逐字稿、问题标注、改写示范、行动清单）、调整 Prompt 并重析、多版本分析对比 |
| `lib/features/history/` | 历史记录：按场景筛选、搜索、查看过往分析、回放原录音、删除记录与联动清理音频 |
| `lib/features/settings/` | AI 通道配置（多模态直连 / 两段式、供应商、API Base URL / Key / 模型、内置或远程 ASR）、场景与 Prompt 包导入/导出（JSON）、本地数据清理；密钥只写系统安全存储 |
| `lib/features/auth/` | **仅页面展示**：登录页（账号 / 密码 / 忘记密码 / 协议勾选 / 去注册）、注册页（手机号 / 验证码 / 设置密码 / 协议勾选 / 去登录）；未接入账号体系、网络请求或本地数据，提交与验证码按钮只做本地提示 |
| `lib/features/profile/` | **仅页面展示**：我的页（未登录头像占位、游客模式标签、登录 / 注册入口、常用功能列表：复盘记录 / 设置 / 帮助与反馈 / 关于、版本与本地存储提示）；设置页由此进入 |
| `lib/features/realtime_voice/` | **预留骨架**：面向后续“实时语音预训练”的会话引擎接口、流式音频通道与状态模型；占位页支持场景选择与实时系统 Prompt 预览 |

---

## 二、核心页面与交互流程

### 2.1 路由与页面结构

采用 **3 个主 Tab（场景 / 复盘 / 我的）+ 若干全屏子页**：

| 页面 | 路由建议 | 核心功能 | 主要 Liquid Glass 组件 |
| :--- | :--- | :--- | :--- |
| **场景选择（入口首页）** | `/scenarios` | 展示预置与自定义沟通场景网格（考研复试、公务员面试、求职面试、教资试讲/答辩、销售沟通及自建场景），右上角提供 **“新建场景”**；卡片菜单支持编辑场景与 Prompt、复制为新场景、软归档 | `LargeTitleScaffold`、`GlassCard`、`GlassMenu`、`GlassTabBar.bottom` |
| **场景与 Prompt 编辑页** | `/scenarios/new` / `/scenarios/:id/edit` | 配置基础信息（名称、简介、图标/色系）、动态增删考核维度与权重、高频引导题目管理、独立 Prompt 编辑器 + 变量占位符快捷插入条、实时预览最终拼接 Prompt、恢复官方默认、历史版本回滚 | `GlassTextField`、`GlassSlider`、`GlassSegmentedControl`、`GlassSheet`、`GlassButton` |
| **练习工作台** | `/scenarios/:id/practice` | 顶部展示当前场景与可选练习题目；中部提供 **实时录音 / 上传音频** 双模式切换；可填写一句本次补充备注（注入 `{{custom_note}}`）；采集后可试听、重录/重选，一键发起 AI 分析 | `GlassSegmentedControl`、`GlassButton`、`GlassSheet`、`GlassTextField` |
| **分析结果页** | `/sessions/:sessionId` | 展示总评与分项得分、转写稿（问题句高亮）、结构化整改建议、示范改写对比、原音频迷你播放器；支持 **“调整 Prompt 并重析”** 及 **同一录音的多版本分析切换对比** | `GlassCard`、`GlassSegmentedControl`、`GlassDialog`、`GlassSheet`、`GlassButton` |
| **追问对话页** | `/sessions/:sessionId/chat?resultId=&ask=` | 报告页「继续和 AI 聊」进入；按分析结果版本加载并实时保存多轮追问（用户 / AI 气泡、复制、建议追问、错误重试），`ask` 非空时进入后自动发送首条追问；对话绑定当前查看的分析版本，返回报告后再进入消息仍在 | `GlassScaffold`、`GlassAppBar`、`GlassWell`、`GlassTextArea`、`ChoicePill`、`GlassIconButton` |
| **历史记录** | `/history` | 按场景筛选历史练习，展示日期、时长、总分、模式标识（录音/上传）、最新分析版本号；支持跳转结果页、回放、删除 | `GlassTabBar.searchable`（或 `GlassCard` + 筛选条）、`GlassDialog` |
| **我的** | `/profile` | 底部 Tab 3：未登录头像占位、游客模式标签、登录 / 注册入口、常用功能列表（复盘记录、设置、帮助与反馈、关于）、版本与本地存储提示；仅页面展示，无账号数据 | `LargeTitleScaffold`、`SectionCard`、`GlassWell`、`PrimaryButton`、`SecondaryButton`、`GlassTabBar.bottom` |
| **登录 / 注册** | `/login`、`/register` | 登录页（账号 / 密码 / 显示隐藏密码 / 忘记密码 / 协议勾选 / 去注册）、注册页（手机号 / 验证码 / 获取验证码 / 设置密码 / 协议勾选 / 去登录）；仅页面展示，不发起请求、不保存任何数据 | `GlassScaffold`、`GlassAppBar`、`GlassTextField`、`GlassWell`、`PrimaryButton`、`SecondaryButton` |
| **设置与调试** | `/settings` | 全屏子页（由「我的 → 设置」或复盘页「调整通道」进入，带返回键）；切换 AI 通道（多模态直连 / 两段式）、配置 API 地址、Key 与模型、**场景与 Prompt 包 JSON 导入/导出**、清理音频缓存或清空全部 SQLite 数据 | `GlassSwitch`、`GlassTextField`、`GlassSegmentedControl`、`GlassDialog` |

### 2.2 响应式视口策略（宽屏与窄屏）

- 常规业务页（场景选择、复盘、报告、复盘记录、设置、实时语音）在宽屏（≥ 760 逻辑像素，如平板横屏）下居中展示并按页限制最大宽度（首页 `1040`、复盘 `760`、报告 `800`（空态 `640`）、复盘记录与设置 `840`、实时语音 `780`），窄屏自动收缩为单列；
- **场景与 Prompt 编辑页**在宽屏下自动放宽（`760px–960px`），采用 **左侧编辑 / 右侧实时预览** 分栏布局，移动端窄屏自动切换为双 Tab。

### 2.3 核心交互状态流转

```mermaid
stateDiagram-v2
    [*] --> 选择场景: 应用启动 (无登录直接进入)
    选择场景 --> 场景编辑: 新建 / 编辑 / 复制场景与 Prompt
    场景编辑 --> 选择场景: 保存 (版本自增并写入修订记录)
    选择场景 --> 练习准备: 选择场景
    练习准备 --> 录音中: 开始实时录音 (授权麦克风)
    录音中 --> 已暂停: 暂停
    已暂停 --> 录音中: 继续
    录音中 --> 待分析预览: 停止录音
    已暂停 --> 待分析预览: 结束并保存
    练习准备 --> 待分析预览: 上传音频文件 (校验格式/大小/时长)
    待分析预览 --> 练习准备: 重录 / 更换文件
    待分析预览 --> AI分析中: 点击分析 (先落库会话草稿)
    AI分析中 --> 分析结果展示: 分析成功 (写入结果与 Prompt 快照)
    AI分析中 --> 分析失败: 网络/配额/解析异常 (保留录音)
    分析失败 --> AI分析中: 一键重试
    分析结果展示 --> 场景编辑: 觉得分析不准 → 微调 Prompt
    分析结果展示 --> AI分析中: 用新 Prompt 重析同一录音 (新增版本)
    分析结果展示 --> 追问对话: 继续和 AI 聊 (绑定当前分析版本)
    追问对话 --> 追问对话: 多轮追问 (历史 + 报告上下文持久化)
    追问对话 --> 分析结果展示: 返回报告
    分析结果展示 --> 历史记录: 自动归档
    历史记录 --> 分析结果展示: 回看 / 回放 / 切换分析版本
```

---

## 三、双层 Prompt 与自定义场景设计

### 3.1 双层 Prompt 拼装机制（防误改崩溃）

若允许用户自由编辑整段 Prompt，误删 JSON 输出格式指令会导致 UI 卡片与评分条解析失败。因此将 Prompt 拆为两层：

```mermaid
flowchart LR
    subgraph Editable["可编辑层 (随场景存 SQLite)"]
        Role["角色设定与背景语境"]
        Rubric["考核维度与权重 (可增删)"]
        Focus["重点诊断规则与改写风格"]
        Vars["占位符: 题目 / 时长 / 维度清单 / 备注"]
    end

    subgraph Locked["系统锁定层 (内置只读)"]
        Schema["严格 JSON 结构化输出契约"]
        Guard["防幻觉 / 兜底 / 语言约束"]
    end

    Editable --> Composer["PromptComposer 拼装器"]
    Locked --> Composer
    AudioMeta["本次练习上下文"] --> Composer
    Composer --> Final["最终请求 Prompt + 快照存档"]
```

- **可编辑层**：用户自由定义 AI 角色、评判标准、口癖/逻辑诊断重点和改写语气。
- **系统锁定层**：由客户端内置追加，保障无论用户如何编辑 Prompt，结果结构始终稳定可渲染；编辑页提供只读预览。
- **变量占位符**：支持快捷插入与保存前校验（高亮未知占位符）：
  - `{{scenario_name}}`：当前场景名称
  - `{{rubric_list}}`：根据考核维度配置动态生成的评分维度与权重清单
  - `{{question_text}}`：本次练习选择的引导题目（未选时为空或“自由表达”）
  - `{{duration_sec}}`：音频时长（秒）
  - `{{custom_note}}`：用户在分析前填写的补充说明

### 3.2 5 个预置场景的差异化默认基线

新建库时自动写入 5 套差异化种子配置（均可编辑、复制、恢复官方默认）：

| 场景 | `code` | AI 角色定位 | 默认核心考核维度（`rubric_json`） | Prompt 诊断侧重 |
| :--- | :--- | :--- | :--- | :--- |
| **考研复试** | `kaoyan` | 高校研究生复试导师 | 专业严谨性、逻辑结构、科研/潜力表达、临场应变、语言规范 | 概念准确性、学术化表达升级、避免口语化与空泛表态 |
| **公务员考试** | `gongkao` | 结构化面试主考官 | 综合分析、政治/政策站位、条理层次、务实落地、仪态语感提示 | “总-分-总”框架、对策可行性、政府视角用语、去模板化 |
| **求职面试** | `interview` | 业务主管 / 资深 HR | STAR 完整性、成果量化、岗位匹配、表达精炼度、自信与节奏 | 突出个人贡献（“我” vs “我们”）、补足数据与复盘反思 |
| **教资考试** | `teacher` | 教师资格试讲/答辩评委 | 教学逻辑、知识准确、启发互动感、语言亲和力与规范、板书/过渡提示 | 口语冗余（“那个/然后”）、设问有效性、课堂指令清晰度 |
| **销售沟通** | `sales` | 资深销售总监 / 大客户顾问 | 需求挖掘、价值传递、异议处理、信任建立、推进成交动作 | 少自嗨多利他、用痛点与结果说话、检查是否遗漏下一步承诺 |

### 3.3 模板升级与版本安全

- **升级不覆盖用户编辑**：`default_prompt_template` 与 `prompt_template` 分离。未来版本更新官方模板时仅更新 `default_prompt_template`，不会静默覆盖用户已修改内容，界面仅提示“发现新版官方模板，可对比或套用”。
- **软归档保护**：自定义场景或预置场景删除均走 `is_archived = 1`，避免破坏关联历史记录。
- **配置迁移**：无登录阶段通过设置页导出/导入 JSON 场景包，方便在不同设备或开发者之间迁移自定义场景与 Prompt。

---

## 四、录音、上传与 AI 分析链路

### 4.1 跨端音频采集与统一载荷

定义统一模型 `AudioAsset`：
- **核心属性**：唯一 ID、来源（`recorded` / `uploaded`）、MIME 类型、扩展名、时长（ms）、大小（字节）；音频引用 `audio_ref` 为应用私有目录中的相对路径（`audio/<uuid>.<ext>`）。
- **采集格式策略**：Android / iOS 均录制 `AAC-LC (.m4a)`，24 kHz、单声道、64 kbps（`IoRecorderPlatform`），单次最长 15 分钟。
- **上传文件校验**：允许 `mp3`、`m4a`、`wav`、`aac`、`ogg`、`webm`；客户端先做大小上限（`25MB`）与时长上限（`15 分钟`）校验，防止内存占用过高或接口超时。

### 4.2 AI 分析双通道设计（可插拔）

定义统一接口 `AiAnalyzer`，支持 2 种实现切换（全部调用真实 AI 接口）：

```mermaid
flowchart LR
    Audio["AudioAsset (录音/上传)"] --> Mode{"分析策略开关"}

    Mode -->|"方案A: 原生多模态 LLM"| Direct["直传音频 + 拼装后 Prompt<br/>(如 Gemini 等支持音频输入的模型)"]
    Direct --> Parser["JSON Schema 解析与容错校验"]

    Mode -->|"方案B: 两段式 ASR + LLM"| ASR["语音转写<br/>(内置 VoxNexus / 远程 ASR 接口)"]
    ASR --> TextLLM["转写文本 + 声学摘要(时长/语速/停顿) + 拼装后 Prompt"]
    TextLLM --> Parser

    Parser --> Result["AnalysisResult<br/>(总评 / 维度分 / 转写 / 问题定位 / 改写示范 / 行动清单)"]
```

- **两段式第一段：内置 VoxNexus 模型（`AsrSource.builtIn`，默认）**：
  - 通过 `sherpa_onnx` 2.0.4 在 Android / iOS App 进程内运行 VoxNexus-ASR-zh-28M-v1 的官方 ONNX 导出，不需要侧车或 ASR 地址 / Key；音频只在当前设备内转写，只有转写稿与声学摘要会发给第二段文本模型。
  - 模型资产放在 `assets/asr/voxnexus/` 下，按以下顺序探测：`offline/`（FP32 整段离线导出，约 100 MB，精度最好）→ `offline-int8/`（动态 INT8 整段离线导出，约 32 MB）→ `int8/`（流式导出，整段送入后补 0.66 s 静音再取结果）。每个目录都要求 `encoder.onnx`、`decoder.onnx`、`joiner.onnx`、`tokens.txt` 四个文件齐全；`offline/` 与 `offline-int8/` 走 `OfflineRecognizer`，`int8/` 走 `OnlineRecognizer`。`resolveLocalModelProbe` 根据 `AssetManifest` 的资源路径集合选择模型，三者都不完整时给出未找到模型的原因与放置说明。
  - 当前已放入的权重：`assets/asr/voxnexus/offline-int8/`（四个模型文件 + `LICENSE`、`NOTICE`、`SOURCE.txt`），来自魔搭社区公开镜像 `hedonist/VoxNexus-ASR-zh-28M-v1`（镜像说明为官方 revision `99550627df0e9ec343914bf922612a6c3043180e` 的未修改副本）；官方 Hugging Face 与魔搭仓库需登录并同意许可才能下载。文件 SHA-256 已与镜像清单核对一致，但未能与官方哈希交叉核对；在 Windows 上用 Python `sherpa-onnx` 2.0.4 以相同的 `OfflineRecognizer.from_transducer` 参数加载该权重并解码中文合成语音成功（仅证明模型文件可用）。在 MuMu 模拟器（Android 15 / API 35，x86_64，debug 构建）上，Flutter 端已通过两段式分析流程实际完成模型复制、加载与整段转写（见 `README.md` 的验证范围）。
  - 许可证与入库策略：权重受 VoxNexus ASR Community License 1.0 约束（评测、研究与商用免费；商用前需注册，商用产品需标注 “Powered by VoxNexus”）。`offline-int8/` 权重（约 32 MB）已随仓库提交并随构建打包；FP32 `offline/` 与流式 `int8/` 权重未入库，如需改用按 README 下载到对应目录后重建即可。
  - 平台适配（`asr_platform_io.dart`）：模型复制到应用支持目录 `asr_models/voxnexus/<folder>`；WAV 用纯 Dart `tryDecodeWav` 解析（8/16/24/32 位 PCM、float32/64、多声道混单声道、重采样到 16 kHz），其它格式交给 `ffmpeg_kit_flutter_new` 解码为 16 kHz 单声道 f32le 并清理临时文件。
  - 引擎：`VoxNexusLocalAsr` 单例串行执行“探测 → 解码 → 加载（按导出目录缓存识别器）→ 推理”；探测结果缓存、失败可重试；所有失败统一包成 `LocalAsrException`，两段式分析器再包成中文的 `AiAnalysisException('内置语音转写失败：…')`。
  - 设置页：两段式下新增「转写方式」分段（内置 VoxNexus / 远程 ASR 接口）与模型状态（已就绪 / 未找到及放置说明 / 检查失败）；选内置时隐藏 ASR 模型、Base URL、Key 三个字段，模型未就绪时保存被拦截。`_analyzeTwoStage` 按 `ai_config.asrSource` 分流。
- **两段式第一段：远程 ASR 接口（`AsrSource.remote`，可选）**：调用任意 OpenAI 兼容 `/audio/transcriptions`（multipart `file` + `model`，返回 `{"text": ...}`），也可指向本机侧车 `tool/asr_server.py`（用 sherpa-onnx 运行同一份 VoxNexus 导出，`--model-dir` 默认 `tool/asr_models/voxnexus-asr-zh-28m`，监听 `http://127.0.0.1:8765/v1`）。请求契约与 `_transcribe` 一致；选远程时 `asrModel` 必填。
- **旧配置兼容**：旧 JSON 没有 `asrSource` 时，若 `asrModel` 不是 `whisper-1` 或 `asrBaseUrl` / `asrApiKey` 非空则回落到 `remote`，否则为 `builtIn`；显式 `asrSource` 优先。
- **结构化输出契约**（系统锁定层保障）：
  - `overallScore`（0–100 综合分）与 `summary`（一句话核心诊断）
  - `dimensionScores`（按当前场景 `rubric_json` 动态返回维度名称、分数、简评）
  - `transcript`（转写全文）
  - `strengths`（亮点列表）
  - `issues`（问题列表：类别、严重程度、原句摘录、问题说明、具体改法）
  - `rewrittenSample`（结合场景风格优化后的示范表达）
  - `actionItems`（下次练习立即可执行的 2–3 条行动建议）
- **容错机制**：若返回内容非严格 JSON，客户端做一次清洗/提取重试；仍失败时保留 `raw_response` 原文落库供排错，绝不丢失已录制的音频。

### 4.3 报告后 AI 追问对话（v1.3）

```mermaid
flowchart LR
    Report["报告页 (当前分析版本 vN)"] -->|继续和 AI 聊 / 点建议追问| Chat["追问对话页"]
    Chat -->|用户消息先落库| DB[("follow_up_messages")]
    DB -->|最近 16 条历史| Prompt["buildFollowUpSystemPrompt<br/>报告 + 转写稿 + 历史"]
    Report -->|AnalysisResult.fromRow| Prompt
    Prompt --> Client{"FollowUpChatClient<br/>复用当前 AI 配置"}
    Client -->|OpenAI 兼容 /chat/completions| OAI["文本模型: 两段式 effectiveTextModel / 其余 model"]
    Client -->|Gemini 直连 generateContent| Gem["systemInstruction + contents"]
    OAI --> DB
    Gem --> DB
    DB -->|Stream 实时刷新| Chat
```

- **入口与路由**：报告页总分卡下方新增「还想追问？和 AI 接着聊」卡片（`result_page.dart` 的 `_buildFollowUpEntry`），按报告生成 3 条左右建议追问（`followUpSuggestions`）；点建议问题走 `/sessions/:sessionId/chat?resultId=...&ask=...` 自动发送，点主按钮只带 `resultId` 进入空对话。对话按分析结果版本归属：切换报告版本后进入的是该版本自己的对话。
- **系统提示**（`buildFollowUpSystemPrompt`）：场景与用途（复盘 / 预训练）、题目（标题为「自由表达」时留空）、补充备注、综合得分、一句话总结、维度得分与点评、转写稿（截断到 4000 字）、问题诊断（严重度 / 类别 / 原句 / 问题 / 建议）、亮点、改写示范、行动清单，以及回答要求（简体中文、结论先行、约 300 字、只依据报告与对话、不编造音色等未提供的信息、可直接照说的话术、不输出 JSON）。
- **历史与裁剪**（`recentFollowUpTurns`）：过滤空内容与非法角色，只取最近 `kFollowUpHistoryLimit = 16` 条，单条截断到 `kFollowUpMessageMaxChars = 4000` 字；单条用户追问上限 `kFollowUpQuestionMaxChars = 2000` 字（超出时输入栏提示并禁用发送）。
- **通道复用**（`FollowUpChatClient`）：读取 `SettingsRepository.loadAiConfig()`，不新增任何配置项；配置未通过 `validate()` 时在发请求前抛中文错误（提示到「设置 → AI 分析通道」完成配置）。OpenAI 兼容通道 POST `{baseUrl}/chat/completions`（baseUrl 已以 `/chat/completions` 结尾则直接使用），body 为 `{model, temperature, messages: [system, ...历史]}`，两段式使用 `effectiveTextModel`；Gemini 直连 POST `{baseUrl}/models/{model}:generateContent`，带 `x-goog-api-key`，body 为 `{systemInstruction: {parts:[{text}]}, contents, generationConfig: {temperature}}`，`geminiFollowUpContents` 负责把 assistant 映射为 model、丢弃开头非 user 的条目、合并连续同角色消息。响应解析复用 `extractOpenAiText` / `extractGeminiText`，失败复用 `friendlyAiError(action: 'AI 回复')`，空回复抛「模型没有返回内容，请稍后重试。」。
- **发送编排**（`FollowUpService`）：`send` 先校验并写入用户消息（失败也保留），再调用 `_generateReply` 读取该版本的全部消息、生成 system 提示、请求模型并写入 assistant 消息（记录 `model_name`）；`retry` 仅在最后一条为 user 时重新生成，不重复插入用户消息。对话页在等待时显示「AI 正在思考…」气泡（提示复杂问题可能需要 1–2 分钟），失败显示错误与「重试上一条」。
- **界面**：`FollowUpChatPage` 使用 `GlassScaffold(extendBody: false, resizeToAvoidBottomInset: true)`（键盘弹起时输入栏随之上移），顶部为 `fullBlur` 的 `GlassAppBar`（标题「和 AI 继续聊」、返回按钮）；内容区顶部是「已结合 vN 报告 · 分数 · 场景名」上下文条；用户气泡右对齐（`brandDeep` 实心、白字），AI 气泡左对齐（`GlassWell` + 可选中文本，下方显示 `AI · 模型名 · 时间` 与「复制」）；空状态给出图标、说明与建议追问芯片；底部输入栏为 1–4 行 `GlassTextArea` + 48×48 发送按钮，有内容且未超限时着色为 `brandDeep`。新消息到达时自动滚到底部。

### 4.4 网络与 Base URL 配置

- 设置页提供可配置的 `Base URL`：默认留空，由用户自行填写（可填官方接口、自建网关或反向代理；后续可直接演进为正式后端网关并收回客户端 Key）；
- 多模态直连与两段式远程 ASR 需要设备联网；若 Base URL 是明文 `http://` 的自建服务（如本机侧车），需在平台上允许明文流量（Android `usesCleartextTraffic` / network security config、iOS ATS 例外），或改用 HTTPS。工程在 Android 端自带 `android/app/src/main/res/xml/network_security_config.xml`，只对 `127.0.0.1` 与 `localhost` 放行明文 HTTP（供 just_audio 的 `StreamAudioSource` 本地代理提供内存音频字节，试听与时长探测都走它），其它域名维持系统默认的仅 HTTPS，不影响云端接口。

---

## 五、SQLite 本地数据结构设计

选用 **Drift（基于 SQLite）**：
- **Android / iOS**：原生 `sqlite3` FFI 引擎（`driftDatabase(name: 'communication')`），本地文件持久化。

### 5.1 实体关系图（ER）

```mermaid
erDiagram
    SCENARIOS ||--o{ SCENARIO_PROMPT_REVISIONS : "记录修订"
    SCENARIOS ||--o{ PRACTICE_SESSIONS : "包含复盘/预训练记录"
    PRACTICE_SESSIONS ||--o{ ANALYSIS_RESULTS : "支持多版本重析"
    PRACTICE_SESSIONS ||--o{ CONVERSATION_TURNS : "预留_多轮实时语音对话"
    ANALYSIS_RESULTS ||--o{ FOLLOW_UP_MESSAGES : "v3新增_按结果版本的追问对话"

    SCENARIOS {
        text id PK
        text code UK "预置场景标识或自定义slug"
        text name "场景名称"
        text description "场景简介"
        text icon_key "图标标识"
        text accent_color "主题色值"
        text rubric_json "可编辑考核维度与权重"
        text prompt_template "当前生效的可编辑Prompt"
        text default_prompt_template "官方默认模板(预置场景用)"
        text realtime_system_prompt "预留_实时语音对练系统指令"
        int prompt_version "Prompt递增版本号"
        text sample_prompts_json "高频引导题目列表"
        int is_preset "1预置 0自定义"
        int is_archived "0正常 1软归档"
        int sort_order "排序"
        int created_at "毫秒时间戳"
        int updated_at "毫秒时间戳"
    }

    SCENARIO_PROMPT_REVISIONS {
        text id PK
        text scenario_id FK
        int version "版本号"
        text prompt_template "当次Prompt正文"
        text rubric_json "当次考核维度"
        text change_note "可选修改备注"
        int created_at
    }

    PRACTICE_SESSIONS {
        text id PK
        text scenario_id FK
        text purpose "v2新增：review复盘 / pretrain预训练，默认review"
        text session_mode "monologue_record/upload/realtime_voice"
        text source_type "recorded/uploaded/stream"
        text status "draft/analyzing/completed/failed"
        text title "记录标题"
        text prompt_used "本次选择的引导题目"
        text custom_note "用户补充上下文(注入Prompt)"
        text audio_ref "应用私有目录下的相对路径（audio/<uuid>.<ext>）"
        text audio_mime "MIME类型"
        int duration_ms "音频时长"
        int file_size_bytes "文件大小"
        text error_message "失败原因"
        int created_at
        int updated_at
    }

    ANALYSIS_RESULTS {
        text id PK
        text session_id FK "1:N 支持同一录音重析对比"
        int prompt_version_used "分析时使用的场景Prompt版本"
        text prompt_snapshot "分析时实际发送的可编辑Prompt快照"
        int is_latest "1最新 0历史对比版本"
        text provider "gemini/openai/custom"
        text model_name "实际调用模型"
        int overall_score "0-100综合分"
        text summary "总评"
        text transcript "转写稿"
        text dimension_scores_json "各维度得分明细"
        text strengths_json "亮点列表"
        text issues_json "问题与逐句修改建议"
        text rewritten_sample "示范改写"
        text action_items_json "下次开口行动清单"
        text raw_response "原始AI返回文本(排错兜底)"
        int latency_ms "分析耗时"
        int created_at
    }

    FOLLOW_UP_MESSAGES {
        text id PK
        text session_id FK
        text result_id FK "绑定 analysis_results 版本"
        text role "user追问 / assistant模型回复"
        text content "消息正文(纯文本)"
        text model_name "回复所用模型,默认空串"
        int created_at "毫秒时间戳"
    }

    CONVERSATION_TURNS {
        text id PK
        text session_id FK
        int turn_index "轮次序号"
        text role "user/assistant"
        text transcript "本轮文本"
        text audio_ref "本轮音频引用"
        int start_ms "相对会话开始偏移"
        int end_ms
        text turn_feedback_json "单轮实时提示(预留)"
        int created_at
    }

    AUDIO_BLOBS {
        text key PK
        text mime_type
        blob bytes "早期兜底表：保留以兼容旧库，当前不再写入"
        int size_bytes
        int created_at
    }

    APP_SETTINGS {
        text key PK
        text value_json
        int updated_at
    }
```

### 5.2 音频存储与索引策略

- **Android / iOS**：音频保存在应用私有文档目录下的 `communication_audio/` 目录，`audio_ref` 仅存相对路径；播放时由 `just_audio` 的 `StreamAudioSource` 直接读取字节流；删除会话联动清理文件。
- **核心索引**：
  - `scenarios(is_archived, sort_order)`
  - `scenario_prompt_revisions(scenario_id, version DESC)`
  - `practice_sessions(scenario_id, created_at DESC)`
  - `practice_sessions(status)`
  - `analysis_results(session_id, created_at DESC)`
  - `follow_up_messages(result_id, created_at)`（v3 新增，按版本正序读取对话）
  - `conversation_turns(session_id, turn_index)`
- **容量治理**：修订表默认仅保留每个场景最近 `20` 条版本；设置页提供“仅清理音频保留文字报告”和“清空全部数据”能力，避免音频与历史版本无限占用设备存储。

---

## 六、外部依赖与开源复用策略

| 领域 | 推荐开源组件 | 选型理由 | 原生（Android / iOS）注意点 |
| :--- | :--- | :--- | :--- |
| **UI 组件库** | `liquid_glass_widgets`（当前 1.35.0） | 指定组件库，60+ 液态玻璃组件；实际使用 `GlassThemeData.ios26()`、`GlassScaffold`、`GlassAppBar(fullBlur)`、`GlassContainer`、`GlassButton.custom`、`GlassToggle.button`、`GlassSegmentedControl`、`GlassTextField`/`GlassTextArea`、`GlassTabBar.bottom`、`GlassProgressIndicator`、`GlassDialog`、`GlassMenu` 等 | 启动前 `initialize()` 并用 `wrap()` 包裹；`GlassChip` 已弃用（项目改用 `TagPill` 胶囊 / `GlassToggle.button`）；`ios26` 主题下 `GlassAppBar` 需显式 `surfaceStyle: fullBlur` 才有滚动遮罩 |
| **状态管理** | `flutter_riverpod` | 轻量、无 Context 强依赖、`AsyncValue` 契合录音与 AI 分析状态机 | 与 `Drift` 响应式 `Stream` 衔接自然 |
| **路由导航** | `go_router` | 官方维护，声明式路由与路径参数 | 适配 Android 返回键与 iOS 侧滑返回、全屏子页 push |
| **本地 SQLite** | `drift` + `drift_flutter`（开发：`drift_dev` / `build_runner`） | 强类型 SQL 与响应式 `Stream`，本地文件持久化 | 使用原生 `sqlite3` FFI（经 `drift_flutter` 传递引入，未直接依赖）；`audio_blobs` 表保留以兼容已有数据库，当前不再写入 |
| **录音采集** | `record` | 一套 API 覆盖 Android / iOS，含权限检查与实时音量振幅流 | 需声明 Android `RECORD_AUDIO` 与 iOS `NSMicrophoneUsageDescription`（已在工程中配置） |
| **文件上传** | `file_picker` | 成熟的原生文件选择 | 严格校验大小上限（25 MB）与时长上限（15 分钟），避免大文件占用内存 |
| **音频播放** | `just_audio` | 原生稳定，进度/倍速/拖拽完善 | 通过 `StreamAudioSource` 播放内存字节流 |
| **网络请求** | `dio` | 拦截器、超时、重试、Multipart、取消令牌成熟 | 明文 `http://` 自建地址需配置平台例外，云端接口使用 HTTPS |
| **不可变模型** | 手写不可变类（v1.0 曾计划 `freezed` + `json_serializable`，实际未引入） | 项目约定领域模型手写；只有 Drift 生成代码 | `build_runner` 仅用于 `app_database.g.dart` |
| **基础工具** | `uuid`、`path_provider`、`path`、`intl` | 成熟基础库 | `path_provider` 仅在原生适配器中调用 |
| **密钥安全存储** | `flutter_secure_storage`（当前 ^11.2.0） | API Key 不落 SQLite：Android 走 Keystore 包装的 AES-GCM（API 23+，工程 minSdk 24），iOS 走 Keychain；`SettingsRepository` 只把非敏感字段写入 `app_settings.ai_config`，旧版本遗留的明文密钥在首次读取时自动迁移并抹除 | 通过 `lib/core/platform/secret_store.dart` 的 `SecretStore` 抽象隔离，测试注入内存实现；安全存储不可用时回退读取 SQLite 旧值；「清空全部数据」同步删除密钥 |
| **图表/波形** | 自绘 `CustomPainter`（`ScoreRing` 评分环）+ 轻量振幅柱 | 当前只有评分环与维度进度条，未引入图表库；录音实时波形消费 `record` 振幅流 | 控制重绘频率，保持帧率流畅 |
| **图标** | `lucide_icons_flutter` | 线条简洁统一，适配液态玻璃风格 | 矢量图标按需引入 |
| **内置语音识别** | `sherpa_onnx`（当前 2.0.4） | 官方 Flutter 插件，App 进程内运行 VoxNexus-ASR-zh-28M-v1 的 ONNX 导出，无需侧车；仅在 Android / iOS 进程内运行 | 支持 `offline/`（FP32 整段离线）、`offline-int8/`（INT8 整段离线）与 `int8/`（流式）三种导出，按此顺序选择；当前仓库已提交 `offline-int8/` 权重，会随构建打包；首次加载会把模型复制到应用支持目录 `asr_models/voxnexus/<folder>` 并初始化识别器 |
| **原生音频解码** | `ffmpeg_kit_flutter_new`（当前 ^4.7.2） | 把 mp3 / m4a / aac / ogg / webm 等解码为 16 kHz 单声道 f32le；WAV 走纯 Dart 解析，不依赖它 | 仅在 Android / iOS 使用；会明显增加安装包体积 |

---

## 七、原生平台与调试注意事项

1. **平台范围**：项目只保留 Android 与 iOS（`android/`、`ios/`）；H5 / Web 平台支持、`web/` 目录、Web 条件导出与 `tool/serve_web.py` 均已移除，`pubspec.yaml` 不再依赖 `package:web`，`drift_flutter` 使用默认原生连接。
2. **权限声明**：Android `android/app/src/main/AndroidManifest.xml` 已声明 `RECORD_AUDIO` 与 `INTERNET`；iOS `ios/Runner/Info.plist` 已添加 `NSMicrophoneUsageDescription`。真机首次录音需在系统弹窗中允许麦克风权限，拒绝后需到系统设置开启。
3. **明文 HTTP**：Android 9+ 默认禁止明文 HTTP，iOS ATS 也会拦截；Base URL 指向本机侧车或自建 HTTP 服务时，需要配置 `usesCleartextTraffic` / network security config 或 ATS 例外，或改用 HTTPS。工程已在 Android 端配置 `res/xml/network_security_config.xml`（经 `AndroidManifest.xml` 的 `android:networkSecurityConfig` 引用），仅对 `127.0.0.1` / `localhost` 放行明文，用于 just_audio 本地代理的试听与时长探测；这不会放行局域网或公网 HTTP 地址。
4. **Shader 与玻璃层性能**：液态玻璃依赖 Fragment Shader，只在功能层使用玻璃；长列表中避免逐项叠加复杂玻璃折射层，优先使用 `AdaptiveLiquidGlassLayer` 等推荐包裹方式。
5. **构建环境**：Android 需要 Android SDK 与 JDK 17+（本机使用 JDK 21；默认的 JDK 8 无法运行当前 AGP / Gradle）；iOS 需要 macOS + Xcode（最低 iOS 15.0）并配置签名团队。`android/gradle.properties` 关闭了 Kotlin 增量编译（`kotlin.incremental=false`），避免 Windows 上偶发 `Could not close incremental caches` 导致构建失败。当前开发机为 Windows：Android debug APK 已构建并在 MuMu 模拟器（Android 15 / API 35，x86_64）上验证；iOS 未构建，实体真机回归属于阶段 4。Android release 签名：`android/app/build.gradle.kts` 在存在 `android/key.properties`（`keyAlias` / `keyPassword` / `storePassword` / `storeFile`）时自动启用正式签名配置，缺失时回退 debug 签名（仅本地验证，不可上架）；`key.properties` 与 `*.jks` / `*.keystore` 已在 `android/.gitignore` 中忽略。

---

---

## 八、后续扩展为语音实时沟通的预留设计

实时语音预训练仍为预留能力，不引入 WebRTC 等实时音视频 SDK，仅通过以下轻量契约确保后续可平滑升级为“AI 语音实时对练”（两段式离线转写用的 `sherpa_onnx` 与原生端 `ffmpeg_kit_flutter_new` 不属于实时语音引擎）：

1. **传输与会话抽象（`VoiceSessionEngine`）**：
   - 定义统一生命周期（连接、开始发言、打断 Barge-in、静音、结束）与状态流（连接中 / 聆听中 / 思考中 / 播报中 / 已断开）、实时字幕流、实时音量电平流；
   - 未来可按需二选一或并存接入：
     - **WebSocket 双向 PCM 流**：直连 Gemini Live / OpenAI Realtime 等原生语音大模型，延迟低、链路简单；
     - **WebRTC / LiveKit**（`livekit_client` + LiveKit Agents）：面向弱网、移动端回声消除（AEC）、降噪与复杂 Agent 编排。
2. **音频流采集预留**：`AudioCaptureService` 除录制文件外，预留 `startStream`（PCM16 / 16kHz / 单声道）能力契约（`record` 插件原生已支持）。
3. **数据库与 Prompt 预留**：
   - `practice_sessions.session_mode` 已预留 `realtime_voice`；
   - `conversation_turns` 表已预留多轮对话结构；
   - `scenarios.realtime_system_prompt` 已预留实时对练时的口语追问指令；
   - 实时对练结束后的复盘报告直接复用 `analysis_results` 表。
4. **UI 预留**：练习页 `GlassSegmentedControl` 后续只需新增第 3 个分段“实时对练”，直接复用现有波形组件与播放器条。

---

## 九、实施阶段与验证里程碑

| 阶段 | 核心目标 | 验收标准 |
| :--- | :--- | :--- |
| **阶段 1：工程骨架与基础验证** | 创建 Flutter 工程（Android / iOS）；集成 `liquid_glass_widgets` + `go_router` + `riverpod` + `drift`；落地 5 个预置场景、新建/编辑 Prompt 页与设置页 | 原生设备 / 模拟器上玻璃效果正常渲染；新建/修改 Prompt 后数据持久化；占位符校验与预览可用 |
| **阶段 2：录音/上传与本地回放闭环** | 集成 `record` + `file_picker` + `just_audio` + `AudioStorage` 适配器 | Android / iOS 完成实时录音、文件上传、试听回放、重启后回放、删除记录与联动清理音频 |
| **阶段 3：AI 分析与 Prompt 调优闭环** | 接入真实大模型与两段式（内置 VoxNexus / 远程 ASR），用假 HTTP 适配器在测试中覆盖结果页全字段与重试 | 可基于同一段录音微调 Prompt 并多次重析对比；解析失败可保留 `raw_response`；支持 JSON 导入/导出场景包 |
| **阶段 4：Android / iOS 真机回归** | 适配原生权限弹窗、音频编码、后台/中断恢复、磁盘路径与 Impeller 完整折射渲染；验证内置 VoxNexus 权重（offline / offline-int8 / int8）与 FFmpeg 解码 | Android / iOS 真机端全流程可用，导入别的设备导出的场景包即可复用配置 |