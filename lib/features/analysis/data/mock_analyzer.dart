import 'dart:convert';

import '../../scenarios/domain/scenario_models.dart';
import '../domain/analysis_models.dart';
import 'ai_analyzer.dart';

class _MockScript {
  const _MockScript({
    required this.transcript,
    required this.summary,
    required this.strengths,
    required this.issues,
    required this.rewrittenSample,
    required this.actionItems,
  });

  final String transcript;
  final String summary;
  final List<String> strengths;
  final List<IssueItem> issues;
  final String rewrittenSample;
  final List<String> actionItems;
}

const Map<String, _MockScript> _scripts = {
  'kaoyan': _MockScript(
    transcript:
        '老师好，我叫李明，本科就读于计算机科学与技术专业，报考的是人工智能方向。在本科阶段，我主要做了两个项目，一个是基于深度学习的图像识别系统，然后我负责数据清洗和模型训练，最后准确率达到了百分之九十二。另一个是参与老师的课题组，就是做了一些文献综述的工作。我觉得我最大的优势是对科研很有热情，也很有毅力，遇到问题会不断尝试。如果能有幸进入贵校学习，我会继续努力，多读论文，多做实验，争取在研究生阶段做出一些成果。',
    summary: '经历真实但叙述偏流水账，科研潜力表达空泛，需要用“问题—行动—结果—反思”重组成果。',
    strengths: [
      '自我介绍结构完整，覆盖了专业背景、项目经历与报考动机。',
      '能够用具体数据（准确率 92%）支撑项目成果，可信度较好。',
      '结尾表达了清晰的学习规划意愿，态度积极。',
    ],
    issues: [
      IssueItem(
        category: '逻辑结构',
        severity: IssueSeverity.medium,
        quote: '在本科阶段，我主要做了两个项目，一个是基于深度学习的图像识别系统，然后我负责数据清洗和模型训练，最后准确率达到了百分之九十二。',
        problem: '经历叙述停留在流水账，没有点明项目要解决的研究问题，也没有说明“为什么这么做”。',
        suggestion: '用“问题—方法—结果—反思”重组：先说项目要解决什么问题，再说你选择的方法与原因，最后给出量化结果和你的反思。',
      ),
      IssueItem(
        category: '语言规范',
        severity: IssueSeverity.medium,
        quote: '然后我负责数据清洗和模型训练',
        problem: '“然后”属于口头填充词，长句缺少停顿，听起来不够沉稳。',
        suggestion: '拆成短句，用“具体来说，我负责……”替代“然后我……”，并在要点之间停顿半秒。',
      ),
      IssueItem(
        category: '科研与潜力表达',
        severity: IssueSeverity.high,
        quote: '我觉得我最大的优势是对科研很有热情，也很有毅力，遇到问题会不断尝试。',
        problem: '“有热情、有毅力”是空泛表态，缺少事实支撑，复试导师更想听到具体的研究素养证据。',
        suggestion: '换成可验证的证据：例如为复现某篇论文自学了什么方法、失败过几次、如何定位问题并改进。',
      ),
      IssueItem(
        category: '专业严谨性',
        severity: IssueSeverity.low,
        quote: '另一个是参与老师的课题组，就是做了一些文献综述的工作。',
        problem: '“就是做了一些”弱化了工作价值，且未说明综述的主题、规模与收获。',
        suggestion: '明确说明综述的领域、文献数量与输出，例如“梳理 30 余篇文献并形成对比表，提炼出 3 个研究缺口”。',
      ),
    ],
    rewrittenSample:
        '老师好，我是李明，本科就读于计算机科学与技术专业，报考人工智能方向。本科期间我主要围绕“小样本图像识别”做了两件事：第一，在课程项目中负责数据清洗与模型训练，通过改进数据增强策略，把识别准确率从 86% 提升到 92%；第二，在课题组承担文献综述，系统梳理了 30 余篇文献，提炼出小样本场景下泛化能力不足这一研究缺口。这些经历让我意识到，自己对“把问题定义清楚、再用实验验证”的过程最有热情，也愿意为此投入长期训练。如果有幸进入贵校，我希望先在导师指导下夯实基础，再逐步形成自己的研究问题。',
    actionItems: [
      '把简历中的每段经历改写成“问题—行动—结果—反思”四句话，并背熟关键数据。',
      '为“科研潜力”准备 2 个具体证据（复现经历、失败与改进过程），替换所有空泛表态。',
      '录音练习时刻意去掉“然后、就是”，每两个要点之间停顿半秒。',
    ],
  ),
  'gongkao': _MockScript(
    transcript:
        '各位考官好，对于这道题，我认为开展反诈宣传是非常重要的。首先，现在电信诈骗的手段越来越多，很多老年人容易上当受骗，所以说做好宣传能够保护群众的财产安全。然后，我觉得应该从以下几个方面来做：第一，要加大宣传力度，通过发放传单、张贴海报、微信群转发等方式，让反诈知识家喻户晓；第二，要创新宣传方式，比如说搞一些有奖问答，提高大家的参与积极性；第三，要建立长效机制，定期开展宣传，形成常态化。最后，我相信只要我们把工作做实做细，就一定能够提高群众的反诈意识，营造安全稳定的社会环境。回答完毕。',
    summary: '结构完整、立场正确，但分析偏浅、对策笼统，结尾有万能套话痕迹，落地性是主要失分点。',
    strengths: [
      '开头明确表态，立场鲜明，符合结构化面试的基本要求。',
      '对策覆盖宣传、创新与长效机制三个层面，具备基本的条理意识。',
      '表达整体流畅，语气较稳重。',
    ],
    issues: [
      IssueItem(
        category: '务实落地',
        severity: IssueSeverity.high,
        quote: '第二，要创新宣传方式，比如说搞一些有奖问答，提高大家的参与积极性；',
        problem: '对策比较笼统，缺少对象、责任人和可检验的产出，落地性不足。',
        suggestion: '具体化：联合社区网格员与辖区派出所，在 3 个小区开展 2 轮“反诈情景问答”，现场帮助 60 岁以上老人安装国家反诈中心 App，并以安装人数作为效果指标。',
      ),
      IssueItem(
        category: '综合分析',
        severity: IssueSeverity.medium,
        quote: '首先，现在电信诈骗的手段越来越多，很多老年人容易上当受骗，所以说做好宣传能够保护群众的财产安全。',
        problem: '分析只停留在“手段多、易受骗”，没有指出宣传工作的难点（如信息触达率低、老年人辨识能力弱）。',
        suggestion: '用“现象—原因—影响”展开：指出诈骗手段迭代快、老年群体信息渠道单一，再点明宣传能降低发案率、减少财产损失。',
      ),
      IssueItem(
        category: '仪态语感',
        severity: IssueSeverity.medium,
        quote: '最后，我相信只要我们把工作做实做细，就一定能够提高群众的反诈意识，营造安全稳定的社会环境。',
        problem: '结尾是万能套话，与反诈宣传这一具体主题结合不够。',
        suggestion: '结尾回扣主题与群众感受，例如“让老人接到可疑电话时，第一时间想到先挂断、先核实、先联系社区”。',
      ),
      IssueItem(
        category: '条理层次',
        severity: IssueSeverity.low,
        quote: '然后，我觉得应该从以下几个方面来做：第一，要加大宣传力度',
        problem: '用“然后”衔接分点，开头缺少一句总括性的对策框架，层次感稍弱。',
        suggestion: '开头先总说“我会从精准宣传、创新形式、长效巩固三个层面推进”，再依次展开，删去“然后”。',
      ),
    ],
    rewrittenSample:
        '各位考官，反诈宣传是守住群众“钱袋子”的第一道防线，我会从精准宣传、创新形式、长效巩固三个层面推进。第一，精准宣传：联合社区网格员与辖区派出所，梳理近一年高发诈骗类型，重点面向独居老人开展“敲门行动”，发放案例明白卡；第二，创新形式：在 3 个小区开展“反诈情景问答”，现场帮老人安装国家反诈中心 App，并以安装数量作为效果指标；第三，长效巩固：依托楼栋微信群每周推送一个真实案例，培养 2 名社区反诈志愿者。总之，要让老人遇到可疑电话时，第一时间想到先挂断、先核实、先联系社区。',
    actionItems: [
      '针对组织管理题，练习“目标—对象—步骤—效果指标”四步法，每条对策至少包含一个可量化指标。',
      '把三条对策的开头改成“动词 + 对象 + 产出”的句式，避免“要加大、要创新”式空话。',
      '准备 2 句与题目主题强相关的收尾句，替换万能套话。',
    ],
  ),
  'interview': _MockScript(
    transcript:
        '面试官你好，我叫王芳，我应聘的是市场运营岗位。我在上一家公司做了两年的新媒体运营，主要是负责公众号和短视频账号。我们团队当时做了一个活动，然后效果还不错，涨了很多粉丝，我也学到了很多东西。我觉得我的优点是比较有责任心，也比较能抗压，遇到事情不会轻易放弃。为什么选择贵公司呢，因为我觉得你们公司发展前景很好，平台也很大，我想在这里提升自己。',
    summary: '基本背景清楚，但经历缺少 STAR 细节与量化成果，求职动机偏向“公司好、我想提升”，岗位匹配度需要补强。',
    strengths: [
      '开场简洁明了，清楚交代了应聘岗位与相关工作年限。',
      '态度诚恳、语气自然，没有明显紧张或背诵痕迹。',
      '能主动总结个人优点，展现积极的求职意愿。',
    ],
    issues: [
      IssueItem(
        category: 'STAR 完整性',
        severity: IssueSeverity.high,
        quote: '我们团队当时做了一个活动，然后效果还不错，涨了很多粉丝，我也学到了很多东西。',
        problem: '缺少情境、你的具体行动和可量化结果，面试官无法判断你的个人贡献。',
        suggestion: '按 STAR 重讲：活动背景与目标是什么、你独立负责哪一部分、采取了哪些动作、最终带来多少新增粉丝与转化。',
      ),
      IssueItem(
        category: '成果量化',
        severity: IssueSeverity.high,
        quote: '涨了很多粉丝',
        problem: '成果没有数字，说服力弱，容易被理解为“参与过但没有产出”。',
        suggestion: '给出具体数据，例如“3 个月新增粉丝 2.1 万，活动期间转化率从 1.8% 提升到 4.2%”。',
      ),
      IssueItem(
        category: '岗位匹配度',
        severity: IssueSeverity.medium,
        quote: '为什么选择贵公司呢，因为我觉得你们公司发展前景很好，平台也很大，我想在这里提升自己。',
        problem: '求职动机以“公司好、能提升自己”为主，偏利己且空泛，未体现与岗位的匹配。',
        suggestion: '把动机和岗位要求对应：说明你过往哪项能力能解决该岗位当前的什么问题，再表达希望共同成长。',
      ),
      IssueItem(
        category: '表达精炼度',
        severity: IssueSeverity.low,
        quote: '然后效果还不错，涨了很多粉丝，我也学到了很多东西。',
        problem: '“然后”“还不错”等表达模糊、拖沓，重点不突出。',
        suggestion: '删掉口头过渡词，用一句结论概括成果，再补充一个最关键的动作和数据。',
      ),
    ],
    rewrittenSample:
        '面试官您好，我叫王芳，有两年新媒体运营经验，主要服务公众号与短视频账号，应聘贵司市场运营岗位。我举一个最能代表我能力的例子：去年 9 月，团队要在预算不变的情况下为新品活动引流（S/T）；我独立负责短视频选题和数据复盘，拆解了 20 条竞品爆款，把发布时间调整到晚间 8 点，并设计了“测评 + 福利”的选题模板（A）；3 个月新增粉丝 2.1 万，活动期间转化率从 1.8% 提升到 4.2%（R）。我了解到贵司正在发力内容电商，我在爆款拆解和转化复盘上的经验，能帮助团队更快跑通选题到转化的链路。',
    actionItems: [
      '把简历上每段经历改写成“背景—我的行动—量化结果”三句话，并准备一个具体数字。',
      '针对目标岗位 JD 提炼 3 个关键词，每个关键词配一段对应经历。',
      '录音时统计“然后、就是”等口头词次数，下一次练习控制在 2 次以内。',
    ],
  ),
  'teacher': _MockScript(
    transcript:
        '同学们好，今天我们来学习三角形的内角和。首先呢，老师在黑板上画一个三角形，大家看这个三角形，它的三个角加起来是多少度呢？我听到有同学说是 180 度，非常好。然后我们就来验证一下。老师把三角形的三个角剪下来，拼在一起，大家看，是不是拼成了一个平角？平角就是 180 度，所以三角形的内角和是 180 度。那个，接下来请同学们自己动手剪一剪、拼一拼，然后同桌之间互相说一说。最后我们来做几道练习题巩固一下，第一题，已知两个角分别是 50 度和 60 度，第三个角是多少度？很好，是 70 度。',
    summary: '环节完整、教态亲切，但探究过程由教师包办，设问缺少候答与追问，“然后、那个”等口语冗余偏多。',
    strengths: [
      '教学环节基本完整，覆盖导入、验证、动手操作与练习巩固。',
      '教态亲切，能够用“同学们好”“非常好”营造课堂氛围。',
      '安排了剪一剪、拼一拼的同桌活动，有让学生动手的意识。',
    ],
    issues: [
      IssueItem(
        category: '启发互动感',
        severity: IssueSeverity.high,
        quote: '我听到有同学说是 180 度，非常好。',
        problem: '教师替学生说出答案，设问缺少思考过程与候答时间，互动流于形式。',
        suggestion: '把“是不是 180°”改为探究性设问：“你打算怎样验证这个猜想？”留出 3–5 秒候答，并模拟不同学生的错误猜想再引导。',
      ),
      IssueItem(
        category: '教学逻辑',
        severity: IssueSeverity.medium,
        quote: '老师把三角形的三个角剪下来，拼在一起，大家看，是不是拼成了一个平角？',
        problem: '直接由老师演示得出结论，缺少学生动手探究与从特殊到一般的归纳过程。',
        suggestion: '先让学生用量角器测量锐角、直角、钝角三角形的内角和并记录，再小组剪拼，最后共同归纳“任意三角形的内角和都是 180°”。',
      ),
      IssueItem(
        category: '语言亲和与规范',
        severity: IssueSeverity.medium,
        quote: '然后我们就来验证一下。',
        problem: '“然后”“那个”“首先呢”等口语冗余多次出现，削弱课堂语言的示范性。',
        suggestion: '用清晰的教学指令替代，例如“接下来，我们通过剪拼实验来验证这个猜想”。',
      ),
      IssueItem(
        category: '板书与过渡提示',
        severity: IssueSeverity.low,
        quote: '最后我们来做几道练习题巩固一下，第一题，已知两个角分别是 50 度和 60 度，第三个角是多少度？',
        problem: '缺少板书要点与环节过渡语，练习梯度较单一。',
        suggestion: '在关键处板书“三角形内角和 = 180°”“已知两角 → 求第三角”，并补充一道逆向思考题作为变式。',
      ),
    ],
    rewrittenSample:
        '同学们，上节课我们认识了三角形的分类。今天老师带来一个猜想：任意三角形的三个内角之和会是多少度呢？（停顿）请先在练习本上写下你的猜想。……有的同学猜 180°，有的猜 200°，光猜不够，我们动手验证。请每组拿出锐角、直角、钝角三角形各一个，先量一量、算一算，再把三个角剪下来拼一拼，看看能发现什么。（巡视）我看到第三组拼成了一个平角——平角是 180°，你们量出的结果也是吗？……所以，我们可以得出：任意三角形的内角和是 180°。',
    actionItems: [
      '把每个“是不是”式设问改成“你打算怎样”“你发现了什么”，并在提问后默数 3 秒再“点名”。',
      '把导入环节改成“猜想—验证—归纳”三步，至少安排一次学生动手操作后再总结结论。',
      '练习时统计“然后、那个、就是”次数，用“接下来、我们发现、请同学们”替换。',
    ],
  ),
  'sales': _MockScript(
    transcript:
        '王总您好，今天给您介绍一下我们的产品。我们公司是做企业协同办公软件的，我们的产品功能非常强大，有审批、打卡、文档、会议、客户管理等等，基本上您能想到的功能我们都有。而且我们最近正好有一个优惠活动，现在购买的话可以打八折，非常划算。我们的客户包括很多大公司，我相信您用了之后也一定会满意的。您看要不要今天就定下来？',
    summary: '开场礼貌、产品熟悉，但全程在“自嗨式”介绍功能并过早抛折扣，需求挖掘与推进动作都不到位。',
    strengths: [
      '开场礼貌、表达自信，语气积极，有主动促成成交的意识。',
      '对产品功能熟悉，能够连续介绍多个模块。',
      '提到了客户案例与优惠信息，具备基本的成交素材。',
    ],
    issues: [
      IssueItem(
        category: '需求挖掘',
        severity: IssueSeverity.high,
        quote: '今天给您介绍一下我们的产品。',
        problem: '没有开场提问就急于介绍产品，全程未了解客户现状、痛点与决策流程。',
        suggestion: '开场先用开放式问题破冰：“王总，目前团队在跨部门审批和文档协同上最耗时的是哪个环节？”并根据回答追问影响与发生频率。',
      ),
      IssueItem(
        category: '价值传递',
        severity: IssueSeverity.high,
        quote: '我们的产品功能非常强大，有审批、打卡、文档、会议、客户管理等等，基本上您能想到的功能我们都有。',
        problem: '功能罗列属于自嗨式介绍，没有把功能翻译成客户收益，客户难以感知价值。',
        suggestion: '聚焦一个痛点讲收益：例如“审批平均耗时从 2 天缩短到 4 小时，按贵司规模估算每月可节省约 60 人时的沟通成本”。',
      ),
      IssueItem(
        category: '信任建立',
        severity: IssueSeverity.medium,
        quote: '而且我们最近正好有一个优惠活动，现在购买的话可以打八折，非常划算。',
        problem: '过早抛出折扣，容易让客户把注意力放在价格上，也削弱专业信任感。',
        suggestion: '先确认需求与价值，再用优惠作为推进理由；同时补充同行业案例与两周试运行方案，让客户低风险验证。',
      ),
      IssueItem(
        category: '推进成交动作',
        severity: IssueSeverity.medium,
        quote: '您看要不要今天就定下来？',
        problem: '在需求尚未确认时直接逼单，且没有给出低门槛的下一步选项。',
        suggestion: '改为二选一推进：“我下周一带同行业案例，和您技术负责人一起做 30 分钟方案演示，您看周二上午还是周三下午方便？”',
      ),
    ],
    rewrittenSample:
        '王总，今天不急着介绍产品，我想先请教一个问题：目前团队在跨部门审批和文档协同上，最费时间和最容易出错的是哪个环节？……如果这类问题每月发生 3 次以上，我们可以先用两周试运行审批与文档两个模块，按贵司规模测算，审批平均耗时有望从 2 天缩短到 4 小时，每月节省约 60 人时的沟通成本。下周一我带上同行业案例，和您技术负责人做一次 30 分钟演示，您看周二上午还是周三下午方便？',
    actionItems: [
      '下一次沟通前写下 5 个开放式需求问题，前 3 分钟只问不讲，并复述确认客户痛点。',
      '把 3 个核心功能各改写为一句“客户收益 + 量化结果”的价值陈述。',
      '每次沟通结束前，至少约定一个带具体时间的下一步承诺，不用“要不要今天就定”。',
    ],
  ),
};

const _MockScript _defaultScript = _MockScript(
  transcript:
      '大家好，我今天想和大家分享一下我对于这个问题的看法。首先，我觉得沟通是非常重要的，不管是在工作当中还是在生活当中，我们都需要和别人进行沟通。然后，我觉得沟通的时候要注意倾听，就是要听别人把话说完，不要急着表达自己的观点。另外，我觉得表达也要清晰，要让别人能够听懂你的意思。最后，如果出现分歧的话，我们要保持冷静，然后去理解对方的想法，找到大家都能接受的解决方案。以上就是我的分享，谢谢大家。',
  summary: '观点正确但偏空泛，结构是并列罗列而非层层推进，缺少具体事例与一条清晰的主线。',
  strengths: [
    '开篇点明主题，整体表达流畅，态度自然。',
    '提出了“倾听、表达清晰、保持冷静”三个可操作的方向。',
    '结尾有礼貌收束，具备完整的表达框架。',
  ],
  issues: [
    IssueItem(
      category: '内容深度',
      severity: IssueSeverity.high,
      quote: '我觉得沟通是非常重要的，不管是在工作当中还是在生活当中，我们都需要和别人进行沟通。',
      problem: '观点停留在“正确但空泛”的层面，缺少具体情境、例子或亲身体验的支撑。',
      suggestion: '用一段真实经历引出观点：描述一次因倾听不足导致的误解，说明你如何发现并修正，让论点有画面感。',
    ),
    IssueItem(
      category: '逻辑结构',
      severity: IssueSeverity.medium,
      quote: '首先，我觉得沟通是非常重要的',
      problem: '整体是“重要性—倾听—表达—冷静”的并列罗列，缺少一条贯穿的主线与收束。',
      suggestion: '在开头用一句话亮出核心观点，例如“有效沟通 = 先听懂，再讲清，最后求同”，结尾回扣这三点。',
    ),
    IssueItem(
      category: '语言表达',
      severity: IssueSeverity.low,
      quote: '然后，我觉得沟通的时候要注意倾听，就是要听别人把话说完，不要急着表达自己的观点。',
      problem: '“然后”“就是”重复出现，句子冗长，削弱了表达力度。',
      suggestion: '删去填充词并拆成短句：“倾听的第一步，是让对方把话说完。”',
    ),
  ],
  rewrittenSample:
      '我想先问大家一个问题：你上一次和人产生误会，是因为没说清楚，还是因为没听完？（停顿）我的观点是，有效沟通可以拆成三步：先听懂，再讲清，最后求同。上个月我和同事对接一个方案，我一开始急着讲自己的想法，结果理解错了他的需求，返工了两天。后来我改成先复述他的意思、确认无误后再表达建议，问题十分钟就解决了。所以，沟通不是说得更多，而是先让对方被听见，再用对方听得懂的方式讲清楚，最后在分歧里找到双方都能接受的下一步。',
  actionItems: [
    '为你的核心观点准备 1 个真实事例，按“情境—冲突—做法—结果”四句话写下来并口述一遍。',
    '用一句“总观点”开头，并在结尾回扣，避免要点并列、没有主线。',
    '录音回听并圈出所有“然后、就是、那个”，下一次练习把它们替换成停顿。',
  ],
);

/// 本地 Mock 分析器：不联网、不需要 Key，生成结构完整且与场景匹配的样例结果。
class MockAiAnalyzer implements AiAnalyzer {
  const MockAiAnalyzer({this.simulatedDelay = const Duration(milliseconds: 1400)});

  final Duration simulatedDelay;

  @override
  String get provider => 'mock';

  @override
  String get modelName => 'mock-communication-coach';

  @override
  Future<AiAnalysisOutput> analyze(AnalyzeRequest request) async {
    final sw = Stopwatch()..start();
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    final result = buildResult(request);
    sw.stop();
    return AiAnalysisOutput(
      result: result,
      rawResponse: jsonEncode(result.toJson()),
      provider: provider,
      modelName: modelName,
      latencyMs: sw.elapsedMilliseconds,
    );
  }

  /// 供单元测试与界面演示复用：根据场景与考核维度生成结果。
  static AnalysisResult buildResult(AnalyzeRequest request) {
    final script = _scripts[request.scenarioCode] ?? _defaultScript;
    final seed = '${request.scenarioCode}|${request.scenarioName}|${request.questionText}';

    var rubric = request.rubric;
    if (rubric.isEmpty) {
      rubric = const [
        RubricDimension(name: '内容深度', weight: 30, hint: '观点有依据、有例子'),
        RubricDimension(name: '逻辑结构', weight: 25, hint: '主线清晰、层次分明'),
        RubricDimension(name: '语言表达', weight: 25, hint: '简洁、准确、流畅'),
        RubricDimension(name: '沟通感染力', weight: 20, hint: '节奏与交流感'),
      ];
    }

    final percents = RubricCodec.normalizedPercents(rubric);
    final comments = _commentsFor(script, rubric);
    final dimensionScores = <DimensionScore>[];
    var weighted = 0.0;
    for (var i = 0; i < rubric.length; i++) {
      final d = rubric[i];
      // 尽量让被诊断出问题的维度得分低一些，结果更自洽。
      final mentioned = script.issues.any((issue) => issue.category == d.name);
      final highIssue = script.issues.any((issue) => issue.category == d.name && issue.severity == IssueSeverity.high);
      final base = 70 + (_stableHash('$seed|${d.name}') % 17); // 70..86
      final adjusted = (base - (mentioned ? 4 : 0) - (highIssue ? 4 : 0)).clamp(55, 93);
      dimensionScores.add(DimensionScore(name: d.name, score: adjusted, comment: comments[i]));
      weighted += adjusted * percents[i];
    }
    final overall = (weighted / 100).round().clamp(60, 95);

    return AnalysisResult(
      overallScore: overall,
      summary: script.summary,
      dimensionScores: dimensionScores,
      transcript: script.transcript,
      strengths: script.strengths,
      issues: script.issues,
      rewrittenSample: script.rewrittenSample,
      actionItems: script.actionItems,
    );
  }

  static List<String> _commentsFor(_MockScript script, List<RubricDimension> rubric) {
    return rubric.map((d) {
      final related = script.issues.where((issue) => issue.category == d.name).toList();
      if (related.isEmpty) {
        return '${d.hint.isEmpty ? '整体表现稳定' : d.hint}，本段录音中表现较好，继续保持。';
      }
      final top = related.first;
      final prefix = top.severity == IssueSeverity.high ? '需优先改进：' : '仍有提升空间：';
      return '$prefix${top.problem}';
    }).toList();
  }

  static int _stableHash(String input) {
    var hash = 2166136261;
    for (final unit in input.codeUnits) {
      hash ^= unit;
      hash = (hash * 16777619) & 0x7fffffff;
    }
    return hash;
  }
}
