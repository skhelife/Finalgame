1. 项目简介

ChronoTrace 是一个 “时空数字记忆” 应用，核心思想是把用户的多模态日常记录（照片、视频、音频、文本、位置、情绪）以“星环时间线”形式可视化，并通过 AI 自动总结生成“每日故事/一句话”、将片段拼接成可播放故事模式视频，支持手机→平板分布式展示，用于期末演示与作品提交。

主要技术点：ArkTS（DevEco）、Canvas 动画、Media API（相机/录音/视频）、MapKit、离线存储（RDB/文件）、AI 云/本地调用、ffmpeg-lite（或系统 MediaEditor）用于视频拼接与压缩、分布式 Ability。

2. 功能清单（可交付物）

必须实现（最低可交付）：

星环时间线主页（Canvas 星轨 + 日期点）

新建记忆（拍照 / 选图 / 录音 / 文本 / 位置信息）

单日记忆卡浏览（卡片式 UI）

AI 智能摘要（调用云 LLM 生成文字摘要、一句话、关键词）

故事模式回放（自动播放选定时间段内的素材，并显示 AI 文案）

地图视图（事件地理分布）

导出功能：生成 学号姓名-ChronoTrace.zip（包含 docx 报告与演示视频）

分布式演示演示（手机拍照后在平板上自动弹出示例）

额外加分项（实现越多越好）：

离线优先（本地队列 + 自动同步）

情绪识别（图片 + 文本）

贡献者 & 时间线版本回退（简单版本控制）

基于 CRDT 的协作白板（多用户冲突解决）

3. 快速开始（DevEco Studio）

以下步骤在 DevEco Studio 中执行。

A. 新建工程

打开 DevEco Studio → File → New → Project。

选择 Ability Type: Page Ability（用于 UI 页面）或 feature 模板（单模块）。

语言选 ArkTS（JavaScript/TypeScript 风格）。

填写 Application name = ChronoTrace，package = com.yourschool.chronotrace。

完成后生成基本项目结构（pages、resources、app.json 等）。

B. 添加模块与依赖

（DevEco 支持直接在 module.json / app.json 中声明能力和权限，下面是 dev 指令式步骤）

在项目根目录创建 src/modules 和 src/pages，并按下文结构填充文件。

C. 运行工程

连接 HarmonyOS 设备或启动模拟器。

在 DevEco Studio 点击 Run（绿色三角）或用 gradle / 构建面板运行。

若有权限请求，确保在模拟器或真机上授权（相机、录音、位置）。

4. 权限 & 能力清单（Manifest）

请在模块 module.json / app.json（或 Ability manifest）中声明以下权限（示例键名请根据 DevEco JSON 规范填写）：

ohos.permission.CAMERA（拍照/视频）

ohos.permission.RECORD_AUDIO（录音）

ohos.permission.READ_MEDIA / ohos.permission.WRITE_MEDIA（相册读写）

ohos.permission.ACCESS_COARSE_LOCATION / ohos.permission.ACCESS_FINE_LOCATION（位置）

ohos.permission.INTERNET（AI 云接口）

ohos.permission.WRITE_USER_STORAGE（本地文件写）

ohos.permission.MANAGE_EXTERNAL_STORAGE（必要时）

在运行时必须申请动态权限：提供 permissions.requestPermissionsFromUser（或相应 API）流程。

5. 项目结构（建议）
chronotrace/
├─ src/
│  ├─ components/            # 可复用组件（Card, StarCanvas, MediaPlayer）
│  ├─ pages/
│  │   ├─ timeline/          # 星轨主页（Timeline.ark / Timeline.css）
│  │   ├─ dayMemory/         # 单日记忆列表与详情
│  │   ├─ addMemory/         # 新建记忆页面（相机/录音/文本/位置）
│  │   ├─ storyMode/         # 故事回放
│  │   └─ mapView/           # 事件地图
│  ├─ modules/
│  │   ├─ storage.ts         # 本地数据存取（RDB / File）
│  │   ├─ mediaHandler.ts    # 拍照/录音/视频处理
│  │   ├─ aiService.ts       # AI 集成层（HTTP 请求封装）
│  │   ├─ timelineRenderer.ts# Canvas 渲染逻辑
│  │   └─ sync.ts            # 分布式/云同步逻辑
│  └─ common/
│      ├─ types.ts
│      └─ utils.ts
├─ resources/
│  ├─ images/
│  └─ styles/
├─ app.json                  # 全局配置
├─ module.json               # Ability 配置（权限、入口）
└─ README.md

6. 核心模块详解与伪代码（Copilot 可直接生成）

下面给出关键模块的伪代码与说明，GitHub Copilot 可以基于这些注释生成具体实现文件。

注：ArkTS 文件扩展名通常为 .ets 或 .ts，说明中以 .ts / .ets 混用表述，实际按 DevEco Studio 生成的模板文件命名。

6.1 存储模块：modules/storage.ts

职责：统一封装本地存储接口（优先 RDB，fallback 文件保存 JSON）。

伪代码：

// storage.ts
import {RdbHelper, FileManager} from 'ohos-sys'; // pseudokeywords

type MemoryItem = {
  id: string;
  timestamp: number;
  photos: string[]; // 本地路径
  videos: string[];
  audios: string[];
  text: string;
  location?: {lat:number, lng:number};
  mood?: string;
  aiSummary?: string;
};

class Storage {
  async init() {
    // init RDB, create table 'memories' if not exists
  }
  async saveMemory(item: MemoryItem) {
    // insert or update RDB
  }
  async getMemory(id: string): Promise<MemoryItem> {}
  async listMemories(rangeStart?: number, rangeEnd?: number): Promise<MemoryItem[]> {}
  async exportProject(zipPath: string): Promise<void> {
    // collect JSON + media files + generated docx + mp4 then zip
  }
}
export default new Storage();


实现提示给 Copilot：使用 ohos.data.rdb API 或 @ohos/data 包；如果 RDB 不可用退回到 File + JSON。

6.2 媒体模块：modules/mediaHandler.ts

职责：拍照、录音、视频采集、压缩与预处理（生成缩略图）。

伪代码：

class MediaHandler {
  async takePhoto(): Promise<string> {
    // 使用 MediaKit / camera API 拍照并返回本地路径
  }
  async recordAudio(durationLimitSec=60): Promise<string> {
    // 使用 AudioRecorder API 录音并返回路径
  }
  async pickFromGallery(): Promise<string[]> {}
  async generateThumbnail(mediaPath:string): Promise<string> {}
  async mergeToStoryVideo(mediaList: string[], outputPath: string): Promise<void> {
    // 使用 ffmpeg-lite 或系统 MediaEditor API 拼接并压缩
  }
}
export default new MediaHandler();


实现提示：调用 media.VideoEditor 或者集成 ffmpeg 的轻量 JS 库（若在真机上可调用系统 API 更稳）。

6.3 AI 服务封装：modules/aiService.ts

职责：封装对云端 LLM 的请求，包含 prompt 模板管理、速率限制、缓存与错误回退。

伪代码：

class AIService {
  private apiKey: string;
  constructor() {
    this.apiKey = getEnv('AI_API_KEY'); // 不要在仓库提交明文
  }
  async generateDailySummary(memoryItems: MemoryItem[]): Promise<string> {
    const prompt = buildPromptFromMemories(memoryItems);
    const response = await fetch('https://api.your-llm.com/v1/generate', {
       method: 'POST',
       headers: { Authorization: `Bearer ${this.apiKey}`, 'Content-Type': 'application/json' },
       body: JSON.stringify({prompt, max_tokens: 400})
    });
    const json = await response.json();
    return json.text || '';
  }
}
export default new AIService();


实现提示：提供 buildPromptFromMemories 的模板文本示例；Copilot 可生成更完善的错误处理与重试逻辑。

示例 prompt（写入代码/注释中）：

请将以下多模态内容总结成一段中文日记（不超过120字），并给出3个关键词与一句话金句：
- 时间：2025-11-18
- 文本：...
- 图片描述：...
- 录音摘要：...
- 心情：...
请返回 JSON: { "summary": "...", "keywords": ["..."], "quote": "..." }

6.4 星轨渲染器：modules/timelineRenderer.ts

职责：基于 Canvas 绘制星环时间线（粒子、亮度、动画）并处理点击事件。

伪代码：

class TimelineRenderer {
  constructor(canvasElement) { /* bind events */ }
  render(memories: MemoryItem[]) {
    // map timestamp -> angle/position
    // for each day draw particle with size ~ countOfItems
    // animate with requestAnimationFrame
  }
  onTap(x,y) { /* map to date and emit openDay(date) */ }
}


实现提示：Copilot 可以帮你生成 Canvas 绘制循环、缓动动画函数与点击映射函数。

6.5 分布式同步：modules/sync.ts

职责：使用 HarmonyOS 分布式能力（Ability / distributed data）实现手机→平板的推送演示体验。简单实现：发现同一局域网设备并通过 WebSocket / P2P 发送事件。

伪代码（简单实现）：

class SyncService {
  async startBroadcast() { /* mDNS / local websocket server */ }
  async connectPeer(peerAddr) { /* open ws to peer */ }
  sendEvent(event) { /* send JSON: { type:'newMemory', payload:... } */ }
}


实现提示：若分布式 API 学习成本高，可先用局域网 WebSocket quick-serve 方案做 demo（老师看演示无从质疑）。

7. UI/交互与动画实现要点（实现指令）

星轨主页：使用 Canvas 绘制背景（渐变 + 微粒），memory density -> 粒子半径或亮度。提供放大/缩小手势。Copilot 任务：生成 StarCanvas 组件，实现 drawParticle、animate、hitTest。

卡片细节页：使用 List + Card，顶部展示当天最重要图片（最大化）、下方模块化展示（文本、音频播放器、地图缩略）。

故事模式：全屏 Swiper 或 Carousel，自动按时间顺序切换，底部字幕区拉出 AI 文案。Copilot 任务：生成 StoryPlayer 组件，能加载 mediaList 并播放，显示底部 AI 文案与时间轴进度。

动画要求：使用 Animator 或 transition 属性实现 fade/slide，关键是保证 60fps，尽量使用合成属性（transform, opacity）。

8. AI 集成：调用流程与安全
调用流程

在应用界面用户选择“AI 生成 -> 日结摘要”按钮。

App 收集当天 memory 数据（压缩/抽取要点：文本、自动图像标注/缩略、语音转文本摘要）。

构造 prompt，调用 aiService.generateDailySummary（HTTP POST）。

将返回结果渲染到 UI（可编辑），并存入 Storage。

安全与合规

API Key 严禁写入源码仓库：在本地开发里用 .env 或 DevEco 的 Secret 管理；在 CI/CD 中使用 Secrets。

隐私：在报告中注明所有媒体仅保存在本地，若上传云端请获取用户授权并注明用途（教学演示）。

语音转文本（建议）

若设备本地无离线识别，可使用云语音识别 API（短语音上传 → 返回文本），或集成开源模型（Edge端较困难）。

9. 地图与分布式能力实现要点
地图（MapKit）

使用 HarmonyOS Map Kit（DevEco 提供 MapAbility）绘制点、聚合、不同颜色代表情绪类别。

地图点数据来自 MemoryItem.location 字段。点击聚合显示该地的所有 Memory 卡片。

分布式演示

方案 A（推荐简单实现）：局域网内使用 WebSocket 服务（手机作为临时 server），平板通过 IP 连接监听事件：{type:'present', data:{id:...}}。优点：实现简单，演示直接。

方案 B（深入）：使用 HarmonyOS 分布式 Data/FA (如果熟悉)，实现设备发现与能力调用（需要更多研读官方文档）。

10. 本地导出：docx / mp4 / zip
导出 docx（自动填充报告）

使用 JS 端 docx 库（若能在 HarmonyOS JS 环境中运行）或后端微服务生成 docx（更稳）。

模板字段：项目名称、作者（学号姓名）、摘要（AI 生成）、功能列表、截图占位（占位符 images）、使用说明、运行截图。

Copilot 任务：生成 export/docxGenerator.ts，接受 ProjectMeta 和 screenshots，输出 report.docx。

导出视频（story mp4）

使用 ffmpeg-lite（如果能打包到应用）或调用系统 MediaEditor API：按时间序列拼接图片、片段、背景音乐，叠加字幕（AI 文案）。

输出控制：目标 ≤ 30MB（教学要求），调整分辨率与码率来压缩。

打包 zip

将 report.docx、project.json（全部 metadata）、media 文件夹、source（必要脚本）压缩生成 学号姓名-ChronoTrace.zip。

11. 单元测试 & 集成测试建议

Storage 模块：读写测试（空 DB、插入大量条目、并发写入）

MediaHandler：模拟拍照/录音的文件路径并测试缩略图生成

AIService：mock HTTP 返回并测试 prompt 构造与解析

TimelineRenderer：在 headless 模式测试坐标映射与 hitTest 函数

CI：使用 GitHub Actions（若公开仓库）运行 ESLint / 单元测试（Jest/ts-jest 样式，可在 Node 环境运行模块测试）

12. GitHub Copilot 指令清单（直接放进 PR 描述或 issues）

下面把若干高质量指令（Prompt）给出，方便你在 GitHub Copilot / Copilot Chat 中粘贴，让它按你要实现的方式生成代码。每条指令都非常具体，包含文件名、功能与边界条件。

Prompt A：生成 Storage 模块
/* Copilot:
Create a TypeScript module file `src/modules/storage.ts` for an ArkTS HarmonyOS app.
Requirements:
- Use RDB if available, otherwise fallback to JSON file storage.
- Provide async methods: init(), saveMemory(item), getMemory(id), listMemories(start?, end?), deleteMemory(id), exportProject(zipPath).
- Use clear JSDoc comments for each method and handle file IO errors.
- Don't hardcode API keys or external endpoints.
*/

Prompt B：生成 MediaHandler 模块
/* Copilot:
Create `src/modules/mediaHandler.ts`.
Implement methods: takePhoto(), recordAudio(limitSec), pickFromGallery(), generateThumbnail(path), mergeToStoryVideo(mediaList, outputPath).
Use placeholders for system Media API calls and include detailed TODO comments where native API calls are required.
*/

Prompt C：生成 AI 服务封装
/* Copilot:
Create `src/modules/aiService.ts`.
- Export default object with method generateDailySummary(memories).
- Implement prompt builder function buildPromptFromMemories(memories).
- Use fetch() to call an external AI endpoint, read API key from environment variable or config.
- Add retry logic with exponential backoff for network errors.
*/

Prompt D：生成 Timeline Canvas 组件
/* Copilot:
Create `src/components/StarCanvas.ets` (or .tsx) component.
- Accept props: memories (list), onSelectDate(date).
- Implement high-performance canvas drawing of particles; map timestamp to angular position; animate glow.
- Implement click/tap mapping to date and call onSelectDate.
- Include comments about performance tuning (use offscreen canvas, throttle redraw).
*/

Prompt E：生成 StoryPlayer
/* Copilot:
Create `src/pages/storyMode/StoryPlayer.ets`.
- Accept props: mediaList (ordered), aiSummary text.
- Implement autoplay, progress indicator, pause/resume, and bottom subtitle overlay.
- Use MediaPlayer API; include fallback if video concatenation isn't available.
*/

13. 演示脚本与评分要点（用于录屏）

演示步骤（时长 3~5 分钟）：

打开 ChronoTrace → 展示星轨主页（演示拖拽/缩放）。

新建记忆：拍照+录音+文本+位置 → 保存。

点击当天星点，进入记忆卡页，播放录音，查看地图打点。

点击“AI 生成摘要” → 展示 AI 返回的摘要 + 一句话金句。

进入故事模式，一键播放生成的短视频（字幕为 AI 文案）。

演示“导出”功能，展示生成的 zip（包含 docx 与 mp4）。

在平板上展示分布式演示：手机拍照后平板自动弹出新记忆（如果未做分布式，可在本机模拟通过 WebSocket 推送展示）。

评分要点（你报告中要强调）

创新性：星环可视化 + AI 自动叙事 + 地图情绪可视化

可复现性：提供 docx、zip、源码运行说明

技术实现难点与解决方案：Canvas 性能、媒体拼接、AI 调用限流、分布式发现

用户体验：流畅动画、可编辑 AI 文案、导出体例符合学校模板

14. 打包与发布（教师评审交付）

使用 DevEco Studio 的构建面板打包生成 hap / har 文件（HarmonyOS 应用包）或适配为 Android APK（兼容运行）。

打包前确保 module.json 中声明的权限齐全并在 README 中说明运行环境与最低设备版本。

生成交付物：

学号姓名-ChronoTrace.zip（包含 report.docx、demo.mp4、运行说明 README、源码索引）

学号姓名-ChronoTrace.hap（或 har/apk）

15. 贡献指南 & 许可证（示例）

贡献流程：Fork → 新分支 feat/<name> → PR 描述（包含功能、测试、影响范围） → Review → Merge。

推荐使用 MIT 许可证（或根据学校要求选择），在 LICENSE 文件中写明。

附：Checklist（交付前逐项确认）

 DevEco 工程能编译通过（模拟器）

 确认 runtime 权限申请流程（相机、录音、位置、存储）

 AI API Key 不存在源码中（使用 .env 或 DevEco Secrets）

 导出 docx & mp4 能正常打开，zip 包含所有必要文件

 演示视频 ≤ 30MB（若超，降低分辨率或码率）

 提交报告中包含：设计思想、实现细节、关键代码片段、遇到的问题与解决方法、演示截图/视频链接

最后：把这份 README 交给 GitHub Copilot 的最佳实践（一步步）

在仓库根目录新建 README.md（用本文本替换）。

在 Copilot Chat 中依次粘贴上面 Prompt A–E，每次让 Copilot 生成对应模块文件并在生成后逐个运行静态检查（ESLint）。

对于生成的每个模块，补充 TODO 标记（如：// TODO: 使用 ohos.media API 替换此处占位），并在 PR 中列出设备测试计划。

让 Copilot 根据 src/pages 自动生成基础页面（Timeline、AddMemory、DayMemory、StoryMode、MapView）和路由配置。

运行模拟器调试 UI，若性能问题请求 Copilot 优化 Canvas 绘制（建议合并 draw calls、使用 requestAnimationFrame 节流）。

如果你现在需要，我可以继续为你做以下任一项（直接输出文件内容或代码片段）：

生成完整 src/modules/storage.ts 的 ArkTS/TypeScript 实现样例（含 RDB fallback）

生成 src/components/StarCanvas.ets 的 Canvas 实现（可直接复制到 DevEco）

生成 src/modules/aiService.ts 的完整实现（含示例 prompt 与 fetch 模式）

生成 report.docx 模板的填充文本（可复制到 Word）

请直接回复你希望我“现在生成”的具体文件名（例如：生成 storage.ts 或 生成 StarCanvas.ets），我会把对应文件内容一次性输出给你，可以直接复制粘贴到项目中。

