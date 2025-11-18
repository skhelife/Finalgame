# 背景音乐功能使用说明

## 功能概述

为ChronoTrace应用添加了背景音乐播放功能,包含:
- 🎵 自动播放背景音乐
- ⏸️ 播放/暂停控制
- 🔊 音量调节(0-100%)
- 🎛️ 浮动控制面板

## 文件结构

```
entry/src/main/
├── ets/
│   ├── modules/
│   │   └── BackgroundMusicPlayer.ts  # 背景音乐播放器管理类
│   ├── components/
│   │   └── MusicControl.ets          # 音乐控制UI组件
│   └── pages/
│       └── Index.ets                 # 主页面(已集成音乐功能)
└── resources/
    └── rawfile/
        └── bg_music.mp3              # 背景音乐文件
```

## 核心模块说明

### 1. BackgroundMusicPlayer.ts (背景音乐播放器)

**功能**: 单例模式管理全局背景音乐

**主要API**:
```typescript
// 初始化播放器
await BackgroundMusicPlayer.init(context);

// 播放音乐
await BackgroundMusicPlayer.play();

// 暂停音乐  
await BackgroundMusicPlayer.pause();

// 切换播放/暂停
await BackgroundMusicPlayer.toggle();

// 设置音量 (0.0-1.0)
BackgroundMusicPlayer.setVolume(0.5);

// 获取当前音量
const volume = BackgroundMusicPlayer.getVolume();

// 获取播放状态
const isPlaying = BackgroundMusicPlayer.getPlayingState();

// 释放资源
await BackgroundMusicPlayer.release();
```

**当前实现**: 简化版(mock模式),仅记录状态,不播放实际音频

**TODO**: 需要在真实HarmonyOS环境中替换为以下API:
```typescript
import media from '@ohos.multimedia.media';
import audio from '@ohos.multimedia.audio';
import resourceManager from '@ohos.resourceManager';

// 创建播放器
const avPlayer = await media.createAVPlayer();

// 设置音频资源
const resMgr = context.resourceManager;
const fd = await resMgr.getRawFd('bg_music.mp3');
avPlayer.fdSrc = { fd: fd.fd, offset: fd.offset, length: fd.length };

// 准备并播放
await avPlayer.prepare();
await avPlayer.play();
```

### 2. MusicControl.ets (音乐控制组件)

**功能**: 浮动在右下角的音乐控制面板

**UI组件**:
- 🔊 音量按钮: 点击显示/隐藏音量滑块
- ▶️/⏸️ 播放按钮: 切换播放状态
- 音量滑块: 垂直方向,范围0-100

**样式特点**:
- 悬浮在右下角
- 青蓝色渐变背景
- 带阴影和模糊效果
- 音量滑块可展开/收起

### 3. Index.ets (主页面集成)

**生命周期管理**:

```typescript
// 页面加载时初始化并播放
aboutToAppear() {
  await BackgroundMusicPlayer.init(getContext(this));
  await BackgroundMusicPlayer.play();
}

// 页面隐藏时暂停
onPageHide() {
  BackgroundMusicPlayer.pause();
}

// 页面显示时恢复
onPageShow() {
  BackgroundMusicPlayer.play();
}

// 页面销毁时释放资源
aboutToDisappear() {
  BackgroundMusicPlayer.release();
}
```

## 使用流程

### 1. 准备音频文件
将`bg_music.mp3`放入 `entry/src/main/resources/rawfile/` 目录

### 2. 自动播放
应用启动后,背景音乐会自动初始化并播放

### 3. 用户操作
- 点击右下角 ▶️/⏸️ 按钮: 播放/暂停音乐
- 点击 🔊 按钮: 显示音量滑块
- 拖动滑块: 调节音量(0-100%)
- 点击 × 按钮: 关闭音量滑块

### 4. 自动管理
- 切换到其他应用: 自动暂停
- 返回应用: 自动恢复播放
- 关闭应用: 自动释放资源

## 配置选项

### 修改默认音量
在`BackgroundMusicPlayer.ts`中修改:
```typescript
private currentVolume: number = 0.5; // 改为 0-1 之间的值
```

### 更换背景音乐
1. 替换 `entry/src/main/resources/rawfile/bg_music.mp3`
2. 或修改代码中的文件名引用

### 调整控制面板位置
在`MusicControl.ets`中修改:
```typescript
.margin({ right: 15, bottom: 80 }) // 修改right和bottom值
```

## 后续优化建议

### 1. 实现真实音频播放
需要配置HarmonyOS SDK和相关权限:

**添加权限** (在`module.json5`):
```json
{
  "requestPermissions": [
    {
      "name": "ohos.permission.INTERNET"
    }
  ]
}
```

**替换为真实API**:
- 使用 `@ohos.multimedia.media` 模块
- 使用 `@ohos.resourceManager` 访问rawfile资源
- 添加状态监听处理播放完成/错误事件

### 2. 添加功能
- ⏭️ 切换音轨功能(多首背景音乐)
- 🔁 循环模式选择(单曲/列表/随机)
- ⏩ 快进/快退
- 📊 播放进度条
- 💾 记住用户音量设置

### 3. 性能优化
- 使用预加载减少延迟
- 实现音频淡入淡出效果
- 添加缓存机制

### 4. 用户体验
- 添加音乐可视化效果
- 显示当前播放的音乐名称
- 添加音乐封面/专辑图
- 支持用户自定义背景音乐

## 注意事项

⚠️ **当前实现**:
- 这是一个**模拟实现**,实际不播放音频
- 仅提供完整的UI和状态管理逻辑
- 需要在真实HarmonyOS设备上测试时替换为真实API

⚠️ **真实环境要求**:
- HarmonyOS SDK 正确配置
- 相关权限声明
- 音频文件格式支持(mp3/aac/wav等)
- 设备音频硬件支持

## 故障排除

### 问题1: 音乐不播放
- 检查 `bg_music.mp3` 是否在正确路径
- 查看控制台日志: `[BGM]` 标签
- 确认 BackgroundMusicPlayer 已初始化

### 问题2: 音量调节无效
- 当前为mock模式,仅记录状态
- 需要替换为真实AVPlayer API

### 问题3: UI组件不显示
- 检查 `this.showSplash` 状态
- MusicControl仅在启动页隐藏后显示
- 查看 Index.ets 中的条件渲染逻辑

## 参考文档

- [HarmonyOS AVPlayer API](https://developer.harmonyos.com/cn/docs/documentation/doc-references-V3/js-apis-media-0000001427902672-V3)
- [音频播放开发指导](https://developer.harmonyos.com/cn/docs/documentation/doc-guides-V3/audio-playback-0000001427902588-V3)
- [资源管理](https://developer.harmonyos.com/cn/docs/documentation/doc-references-V3/js-apis-resource-manager-0000001478181649-V3)

---

**创建日期**: 2025-11-18  
**版本**: 1.0 (Mock Implementation)  
**下一步**: 集成真实HarmonyOS媒体API
