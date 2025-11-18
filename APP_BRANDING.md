# 应用品牌配置说明

## 📱 应用基本信息

### 应用名称
- **中文名**: 星环记忆
- **英文名**: Star Ring Memory
- **包名**: com.Gobang.myapplication
- **版本**: 1.0.0 (versionCode: 1000000)

## 🎨 图标配置

### 图标来源
- **原始文件**: `D:\ProgramFiles\HarmonyOS\FInalgame\image.png`
- **图标格式**: PNG

### 图标部署位置
1. **AppScope 全局图标**:
   - 路径: `AppScope/resources/base/media/app_icon.png`
   - 用途: 应用全局图标资源

2. **Entry 模块图标**:
   - 路径: `entry/src/main/resources/base/media/app_icon.png`
   - 用途: 主模块图标资源

### 图标引用配置
- **app.json5**: `"icon": "$media:app_icon"`
- **module.json5**: 
  - `"icon": "$media:app_icon"` (应用图标)
  - `"startWindowIcon": "$media:app_icon"` (启动窗口图标)

## 📝 配置文件修改清单

### 1. AppScope/app.json5
```json
{
  "app": {
    "bundleName": "com.Gobang.myapplication",
    "vendor": "example",
    "versionCode": 1000000,
    "versionName": "1.0.0",
    "icon": "$media:app_icon",        // 修改: layered_image → app_icon
    "label": "$string:app_name"
  }
}
```

### 2. AppScope/resources/base/element/string.json
```json
{
  "string": [
    {
      "name": "app_name",
      "value": "星环记忆"              // 修改: 时空印记 · ChronoTrace → 星环记忆
    }
  ]
}
```

### 3. entry/src/main/module.json5
```json
"abilities": [
  {
    "name": "EntryAbility",
    "icon": "$media:app_icon",        // 修改: layered_image → app_icon
    "label": "$string:EntryAbility_label",
    "startWindowIcon": "$media:app_icon",  // 修改: startIcon → app_icon
    ...
  }
]
```

### 4. entry/src/main/resources/base/element/string.json
```json
{
  "string": [
    {
      "name": "module_desc",
      "value": "星环记忆 - 时空记忆管理应用"
    },
    {
      "name": "EntryAbility_desc",
      "value": "星环记忆主程序"
    },
    {
      "name": "EntryAbility_label",
      "value": "星环记忆"
    }
  ]
}
```

## 🔄 从分层图标到单一图标的迁移

### 原配置 (Layered Image)
- 使用 `layered_image.json` 配置
- 包含 `background.png` 和 `foreground.png` 两层图标
- 适用于自适应图标系统

### 新配置 (Single Image)
- 使用单一 PNG 图标文件 `app_icon.png`
- 简化图标管理
- 直接显示自定义设计

## ✅ 修改验证清单

- [x] 应用名称改为"星环记忆"
- [x] 全局图标配置 (AppScope)
- [x] 模块图标配置 (Entry)
- [x] 启动窗口图标配置
- [x] 字符串资源更新
- [x] 图标文件复制到位
- [x] 配置文件语法验证通过

## 🚀 生效方式

### 重新编译应用
```powershell
# 清理构建缓存
hvigorw clean

# 重新构建应用
hvigorw assembleHap
```

### 预期效果
1. **桌面图标**: 显示为 `image.png` 的图标
2. **应用名称**: 在桌面和任务管理器中显示"星环记忆"
3. **启动画面**: 使用自定义图标
4. **应用信息**: 描述为"星环记忆 - 时空记忆管理应用"

## 📐 图标设计建议

### 推荐尺寸
- **标准图标**: 512x512 px
- **启动图标**: 256x256 px
- **最小尺寸**: 192x192 px

### 设计要点
- 使用清晰的符号或标志
- 保持简洁,避免过多细节
- 确保在小尺寸下可识别
- 使用品牌主色调 (#4A90E2 蓝色)

## 🎯 品牌一致性

### 应用内品牌元素
- **顶部标题**: "✦ 时空印记" + "ChronoTrace"
- **启动页**: SplashScreen 组件
- **主题色**: 
  - 主色: #4A90E2 (蓝色)
  - 辅色: #8A5EE2 (紫色)
  - 背景: #0A0E27 (深蓝)

### 建议调整
考虑将应用内标题也统一为"星环记忆",保持品牌一致性:
```typescript
// Index.ets 顶部标题栏
Text('星环记忆')
  .fontSize(20)
  .fontWeight(FontWeight.Bold)

Text('Star Ring Memory')
  .fontSize(10)
  .fontColor('rgba(255, 255, 255, 0.5)')
```

## 📊 版本历史

| 版本 | 日期 | 应用名称 | 图标 |
|------|------|----------|------|
| 1.0.0 | 2025-01-18 | 星环记忆 | app_icon.png (自定义) |
| 0.x.x | 之前 | 时空印记 · ChronoTrace | layered_image (分层) |

---
**配置完成时间**: 2025年11月18日  
**状态**: ✅ 已完成并验证
