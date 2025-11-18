/**
 * ChronoTrace 主页
 * 时空数字记忆应用 - 星环时间线主界面
 */

import { StarTimelineCanvas } from '../components/StarTimelineCanvas';
import { MemoryCard } from '../components/MemoryCard';
import { StatisticsView } from '../components/StatisticsView';
import { AddMemoryForm } from '../components/AddMemoryForm';
import { SplashScreen } from '../components/SplashScreen';
import { MapView } from '../components/MapView';
import { TimeCapsuleView } from '../components/TimeCapsuleView';
import { AchievementView } from '../components/AchievementView';
import { SimpleMusicControl } from '../components/SimpleMusicControl';
import { simpleAudioManager } from '../utils/SimpleAudioManager';
import Storage from '../modules/storage';
import TestDataGenerator from '../common/TestDataGenerator';
import { MemoryItem } from '../common/types';
import RouterUtil from '../common/RouterUtil';
import { common } from '@kit.AbilityKit';

@Entry
@Component
struct Index {
  @State currentTab: number = 0;
  @State showAddMenu: boolean = false;
  @State isInitialized: boolean = false;
  @State currentView: string = 'timeline'; // 'timeline' | 'list'
  @State memories: MemoryItem[] = [];
  @State showAddMemoryPage: boolean = false;
  @State showMapPage: boolean = false;
  @State showStoryPage: boolean = false;
  @State showSplash: boolean = true; // 显示启动页
  
  // 故事回放状态
  @State isStoryPlaying: boolean = false;
  @State currentStoryIndex: number = 0;
  @State storyMemories: MemoryItem[] = [];
  
  // 使用 aboutToAppear 中获取的 context
  private context: common.UIAbilityContext | null = null;
  private storyTimer: number = -1; // 故事播放定时器

  async aboutToAppear() {
    // 获取 context (使用推荐的方式)
    this.context = this.getUIContext().getHostContext() as common.UIAbilityContext;
    console.info('[Index] ========== 页面初始化开始 ==========');
    console.info('[Index] 时间:', new Date().toLocaleTimeString());
    
    // 初始化存储
    console.info('[Index] 步骤1: 初始化存储...');
    await Storage.init();
    console.info('[Index] ✅ 存储初始化完成');

    // 初始化背景音乐 (使用真实 API)
    console.info('[Index] 步骤2: 初始化背景音乐 (SimpleAudioManager)...');
    try {
      // 设置 Context
      if (this.context) {
        simpleAudioManager.setContext(this.context);
        console.info('[Index] ✅ SimpleAudioManager Context 已设置');
        
        // 自动播放背景音乐
        console.info('[Index] 调用 simpleAudioManager.playBackgroundMusic()...');
        const success = await simpleAudioManager.playBackgroundMusic('bg_music.mp3');
        
        if (success) {
          console.info('[Index] 🎉 背景音乐播放成功!');
        } else {
          console.warn('[Index] ⚠️ 背景音乐播放失败,但应用继续运行');
        }
      } else {
        console.error('[Index] ❌ Context 未初始化');
      }
    } catch (error) {
      console.error('[Index] ❌ 背景音乐初始化失败:', error);
    }
    
    // 生成测试数据（仅在首次运行时）
    console.info('[Index] 步骤3: 检查测试数据...');
    const stats = Storage.getStatistics();
    if (stats.total === 0) {
      console.info('[Index] 生成测试数据...');
      await TestDataGenerator.initTestData(20);
      console.info('[Index] ✅ 测试数据生成完成');
    } else {
      console.info('[Index] 已有', stats.total, '条数据,跳过生成');
    }
    
    // 加载记忆数据
    console.info('[Index] 步骤4: 加载记忆数据...');
    this.loadMemories();
    console.info('[Index] ========== 页面初始化完成 ==========');
    
    this.isInitialized = true;
    console.info('[Index] App initialized');
  }

  /**
   * 加载记忆数据
   */
  async loadMemories() {
    const result = await Storage.listMemories();
    if (result.success && result.data) {
      this.memories = result.data.sort((a: MemoryItem, b: MemoryItem) => b.timestamp - a.timestamp);
    }
  }

  /**
   * 删除记忆
   */
  async handleDeleteMemory(id: string) {
    const result = await Storage.deleteMemory(id);
    if (result.success) {
      this.loadMemories(); // 重新加载
    }
  }

  /**
   * 点击记忆卡片
   */
  handleMemoryTap(memory: MemoryItem) {
    console.info('[Index] Memory tapped:', memory.id);
    // TODO: 导航到详情页
  }

  /**
   * 导航到添加记忆页面
   */
  navigateToAddMemory() {
    console.info('[Index] Navigate to AddMemory');
    this.showAddMemoryPage = true;
  }

  /**
   * 导航到地图视图
   */
  navigateToMapView() {
    console.info('[Index] Navigate to MapView');
    this.showMapPage = true;
  }

  /**
   * 导航到故事模式
   */
  navigateToStoryMode() {
    console.info('[Index] Navigate to StoryMode');
    this.showStoryPage = true;
    // 准备故事记忆数据 - 按时间排序
    this.storyMemories = [...this.memories].sort((a, b) => 
      a.timestamp - b.timestamp
    );
  }

  /**
   * 开始故事回放
   */
  startStoryPlayback() {
    if (this.storyMemories.length === 0) {
      console.warn('[StoryMode] No memories to play');
      return;
    }
    
    console.info('[StoryMode] Starting playback with', this.storyMemories.length, 'memories');
    this.isStoryPlaying = true;
    this.currentStoryIndex = 0;
    
    // 每3秒切换到下一个记忆
    this.storyTimer = setInterval(() => {
      if (this.currentStoryIndex < this.storyMemories.length - 1) {
        this.currentStoryIndex++;
        console.info('[StoryMode] Playing memory', this.currentStoryIndex + 1, '/', this.storyMemories.length);
      } else {
        // 播放完成
        this.stopStoryPlayback();
        console.info('[StoryMode] Playback completed');
      }
    }, 3000);
  }

  /**
   * 停止故事回放
   */
  stopStoryPlayback() {
    this.isStoryPlaying = false;
    if (this.storyTimer !== -1) {
      clearInterval(this.storyTimer);
      this.storyTimer = -1;
    }
    this.currentStoryIndex = 0;
  }

  /**
   * 关闭子页面并刷新数据
   */
  closeSubPage() {
    this.showAddMemoryPage = false;
    this.showMapPage = false;
    this.showStoryPage = false;
    
    // 停止故事播放
    if (this.isStoryPlaying) {
      this.stopStoryPlayback();
    }
    
    // 刷新数据
    this.loadMemories();
  }

  /**
   * 页面隐藏时暂停音乐
   */
  async onPageHide() {
    console.info('[Index] ========== 页面隐藏 ==========');
    await simpleAudioManager.pauseBackgroundMusic();
    console.info('[Index] ✅ 音乐已暂停');
  }

  /**
   * 页面显示时恢复音乐
   */
  async onPageShow() {
    console.info('[Index] ========== 页面显示 ==========');
    await simpleAudioManager.resumeBackgroundMusic();
    console.info('[Index] ✅ 音乐已恢复');
  }

  /**
   * 页面销毁时释放资源
   */
  async aboutToDisappear() {
    console.info('[Index] ========== 页面销毁 ==========');
    await simpleAudioManager.release();
    console.info('[Index] ✅ 音乐播放器已释放');
  }

  build() {
    Stack() {
      // 启动页（最上层）
      if (this.showSplash) {
        SplashScreen({
          onFinish: () => {
            this.showSplash = false;
          }
        })
      }

      // 主页面
      Column() {
        // 顶部标题栏
        Row() {
          // Logo + 标题
          Row({ space: 10 }) {
            Text('✦')
              .fontSize(28)
              .fontColor('#4A90E2')
              .fontWeight(FontWeight.Lighter)
            
            Column({ space: 2 }) {
              Text('星环记忆')
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor('#FFFFFF')
                .letterSpacing(2)
              
              Text('Star Ring Memory')
                .fontSize(10)
                .fontColor('rgba(255, 255, 255, 0.5)')
                .fontStyle(FontStyle.Italic)
            }
            .alignItems(HorizontalAlign.Start)
          }
        
        Blank()
        
        // 右侧功能按钮组
        Row({ space: 8 }) {
          // 地图按钮
          Button() {
            Text('🗺️')
              .fontSize(20)
          }
          .width(44)
          .height(44)
          .backgroundColor('rgba(74, 144, 226, 0.15)')
          .borderRadius(22)
          .border({
            width: 1,
            color: 'rgba(74, 144, 226, 0.3)'
          })
          .shadow({
            radius: 8,
            color: 'rgba(74, 144, 226, 0.2)',
            offsetX: 0,
            offsetY: 2
          })
          .onClick(() => {
            this.navigateToMapView();
          })
          
          // 故事模式按钮
          Button() {
            Text('🎬')
              .fontSize(20)
          }
          .width(44)
          .height(44)
          .backgroundColor('rgba(138, 94, 226, 0.15)')
          .borderRadius(22)
          .border({
            width: 1,
            color: 'rgba(138, 94, 226, 0.3)'
          })
          .shadow({
            radius: 8,
            color: 'rgba(138, 94, 226, 0.2)',
            offsetX: 0,
            offsetY: 2
          })
          .onClick(() => {
            this.navigateToStoryMode();
          })
        }
      }
      .width('100%')
      .height(60)
      .padding({ left: 20, right: 20 })
      .backgroundColor('#0A0E27')

        // 视图切换按钮（仅在"记忆列表"tab显示）
        if (this.currentTab === 0) {
        Row() {
          Button('星环视图')
            .fontSize(14)
            .fontColor('#FFFFFF')
            .backgroundColor(this.currentView === 'timeline' ? '#4A90E2' : 'rgba(255, 255, 255, 0.1)')
            .borderRadius(20)
            .layoutWeight(1)
            .onClick(() => {
              this.currentView = 'timeline';
            })
          
          Button('列表视图')
            .fontSize(14)
            .fontColor('#FFFFFF')
            .backgroundColor(this.currentView === 'list' ? '#4A90E2' : 'rgba(255, 255, 255, 0.1)')
            .borderRadius(20)
            .layoutWeight(1)
            .margin({ left: 10 })
            .onClick(() => {
              this.currentView = 'list';
            })
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 10, bottom: 10 })
        .backgroundColor('#0A0E27')
      }

        // 主内容区域 - 根据 currentTab 显示不同内容
        if (this.currentTab === 0) {
        // Tab 0: 记忆列表
        if (this.currentView === 'timeline') {
          // 星环时间线画布
          Column() {
            StarTimelineCanvas()
          }
          .layoutWeight(1)
          .width('100%')
          .backgroundColor('#0A0E27')

          // 底部提示文本
          Column() {
            Text('点击星点查看记忆')
              .fontSize(14)
              .fontColor('rgba(255, 255, 255, 0.6)')
              .margin({ bottom: 10 })
            
            Text('长按可缩放时间轴')
              .fontSize(12)
              .fontColor('rgba(255, 255, 255, 0.4)')
          }
          .width('100%')
          .padding({ top: 10, bottom: 10 })
          .backgroundColor('#0A0E27')
        } else {
          // 列表视图
          List({ space: 10 }) {
            ForEach(this.memories, (memory: MemoryItem) => {
              ListItem() {
                MemoryCard({
                  memory: memory,
                  onTap: (mem: MemoryItem) => {
                    this.handleMemoryTap(mem);
                  },
                  onDelete: (id: string) => {
                    this.handleDeleteMemory(id);
                  }
                })
              }
            })
          }
          .layoutWeight(1)
          .width('100%')
          .padding({ left: 15, right: 15, top: 10, bottom: 10 })
          .backgroundColor('#0A0E27')
          .scrollBar(BarState.Auto)
        }
        } else if (this.currentTab === 1) {
        // Tab 1: 统计页面
        StatisticsView()
          .layoutWeight(1)
          .width('100%')
        } else if (this.currentTab === 2) {
        // Tab 2: 时光胶囊
        TimeCapsuleView()
          .layoutWeight(1)
          .width('100%')
        } else {
        // Tab 3: 成就系统
        AchievementView()
          .layoutWeight(1)
          .width('100%')
        }

        // 底部Tab栏 - 现代化设计
        Column() {
        // 顶部分隔线
        Row()
          .width('100%')
          .height(1)
          .linearGradient({
            angle: 90,
            colors: [
              ['rgba(74, 144, 226, 0)', 0],
              ['rgba(74, 144, 226, 0.3)', 0.5],
              ['rgba(74, 144, 226, 0)', 1]
            ]
          })

        Row({ space: 8 }) {
          // 记忆列表 Tab
          Column({ space: 6 }) {
            Text('📚')
              .fontSize(22)
              .opacity(this.currentTab === 0 ? 1 : 0.5)
            
            Text('记忆')
              .fontSize(12)
              .fontColor(this.currentTab === 0 ? '#4A90E2' : 'rgba(255, 255, 255, 0.6)')
              .fontWeight(this.currentTab === 0 ? FontWeight.Bold : FontWeight.Normal)
            
            // 激活指示器
            if (this.currentTab === 0) {
              Row()
                .width(20)
                .height(3)
                .backgroundColor('#4A90E2')
                .borderRadius(2)
            }
          }
          .layoutWeight(1)
          .padding({ top: 8, bottom: 8 })
          .borderRadius(12)
          .backgroundColor(this.currentTab === 0 ? 'rgba(74, 144, 226, 0.1)' : 'transparent')
          .onClick(() => {
            this.currentTab = 0;
          })

          // 统计 Tab
          Column({ space: 6 }) {
            Text('📊')
              .fontSize(22)
              .opacity(this.currentTab === 1 ? 1 : 0.5)
            
            Text('统计')
              .fontSize(12)
              .fontColor(this.currentTab === 1 ? '#4A90E2' : 'rgba(255, 255, 255, 0.6)')
              .fontWeight(this.currentTab === 1 ? FontWeight.Bold : FontWeight.Normal)
            
            if (this.currentTab === 1) {
              Row()
                .width(20)
                .height(3)
                .backgroundColor('#4A90E2')
                .borderRadius(2)
            }
          }
          .layoutWeight(1)
          .padding({ top: 8, bottom: 8 })
          .borderRadius(12)
          .backgroundColor(this.currentTab === 1 ? 'rgba(74, 144, 226, 0.1)' : 'transparent')
          .onClick(() => {
            this.currentTab = 1;
          })

          // 时光胶囊 Tab
          Column({ space: 6 }) {
            Text('🎁')
              .fontSize(22)
              .opacity(this.currentTab === 2 ? 1 : 0.5)
            
            Text('胶囊')
              .fontSize(12)
              .fontColor(this.currentTab === 2 ? '#4A90E2' : 'rgba(255, 255, 255, 0.6)')
              .fontWeight(this.currentTab === 2 ? FontWeight.Bold : FontWeight.Normal)
            
            if (this.currentTab === 2) {
              Row()
                .width(20)
                .height(3)
                .backgroundColor('#4A90E2')
                .borderRadius(2)
            }
          }
          .layoutWeight(1)
          .padding({ top: 8, bottom: 8 })
          .borderRadius(12)
          .backgroundColor(this.currentTab === 2 ? 'rgba(74, 144, 226, 0.1)' : 'transparent')
          .onClick(() => {
            this.currentTab = 2;
          })

          // 成就 Tab
          Column({ space: 6 }) {
            Text('🏆')
              .fontSize(22)
              .opacity(this.currentTab === 3 ? 1 : 0.5)
            
            Text('成就')
              .fontSize(12)
              .fontColor(this.currentTab === 3 ? '#4A90E2' : 'rgba(255, 255, 255, 0.6)')
              .fontWeight(this.currentTab === 3 ? FontWeight.Bold : FontWeight.Normal)
            
            if (this.currentTab === 3) {
              Row()
                .width(20)
                .height(3)
                .backgroundColor('#4A90E2')
                .borderRadius(2)
            }
          }
          .layoutWeight(1)
          .padding({ top: 8, bottom: 8 })
          .borderRadius(12)
          .backgroundColor(this.currentTab === 3 ? 'rgba(74, 144, 226, 0.1)' : 'transparent')
          .onClick(() => {
            this.currentTab = 3;
          })
        }
        .width('100%')
        .padding({ left: 15, right: 15, top: 5, bottom: 5 })
      }
      .width('100%')
      .padding({ top: 5, bottom: 10 })
      .backgroundColor('rgba(10, 14, 39, 0.95)')
      .backdropBlur(20)
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#0A0E27')

      // 悬浮添加按钮 - 炫酷升级版
      Stack({ alignContent: Alignment.BottomEnd }) {
        // 外圈光晕
        Column()
          .width(76)
          .height(76)
          .borderRadius(38)
          .backgroundColor('rgba(74, 144, 226, 0.1)')
          .margin({ right: 12, bottom: 148 })

        // 主按钮
        Button() {
          Column() {
            Text('✦')
              .fontSize(24)
              .fontColor('#FFFFFF')
              .margin({ bottom: 2 })
            
            Text('+')
              .fontSize(20)
              .fontColor('#FFFFFF')
              .fontWeight(FontWeight.Bold)
              .margin({ top: -8 })
          }
        }
        .width(64)
        .height(64)
        .backgroundColor('#4A90E2')
        .borderRadius(32)
        .border({
          width: 2,
          color: 'rgba(255, 255, 255, 0.2)'
        })
        .margin({ right: 18, bottom: 154 })
        .shadow({ 
          radius: 24, 
          color: 'rgba(74, 144, 226, 0.6)',
          offsetX: 0,
          offsetY: 4
        })
        .onClick(() => {
          this.navigateToAddMemory();
        })
      }
      .width('100%')
      .height(0)

      // 添加记忆页面 (叠加层)
      if (this.showAddMemoryPage) {
        Column() {
          // 顶部栏
          Row() {
            Button('< 返回')
              .fontSize(16)
              .fontColor('#FFFFFF')
              .backgroundColor('transparent')
              .onClick(() => {
                this.closeSubPage();
              })

            Blank()

            Text('添加记忆')
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')

            Blank()
            Text('     ') // 占位
          }
          .width('100%')
          .height(60)
          .padding({ left: 20, right: 20 })
          .backgroundColor('#0A0E27')

          // 使用 AddMemoryForm 组件
          AddMemoryForm({
            onSave: () => {
              this.closeSubPage();
            },
            onCancel: () => {
              this.closeSubPage();
            }
          })
        }
        .width('100%')
        .height('100%')
        .backgroundColor('#0A0E27')
        .transition(TransitionEffect.OPACITY.animation({ duration: 300 }))
      }

      // 地图页面 (叠加层)
      if (this.showMapPage) {
        Column() {
          Row() {
            Button('< 返回')
              .fontSize(16)
              .fontColor('#FFFFFF')
              .backgroundColor('transparent')
              .onClick(() => {
                this.closeSubPage();
              })

            Blank()

            Text('     ')
          }
          .width('100%')
          .height(60)
          .padding({ left: 20, right: 20 })
          .backgroundColor('rgba(10, 14, 39, 0.95)')
          .backdropBlur(20)

          // 使用 MapView 组件
          MapView()
        }
        .width('100%')
        .height('100%')
        .backgroundColor('#0A0E27')
        .transition(TransitionEffect.OPACITY.animation({ duration: 300 }))
      }

      // 故事模式页面 (叠加层)
      if (this.showStoryPage) {
        Column() {
          Row() {
            Button('< 返回')
              .fontSize(16)
              .fontColor('#FFFFFF')
              .backgroundColor('transparent')
              .onClick(() => {
                this.closeSubPage();
              })

            Blank()

            Text('🎬 故事模式')
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')

            Blank()
            Text('     ')
          }
          .width('100%')
          .height(60)
          .padding({ left: 20, right: 20 })
          .backgroundColor('#0A0E27')

          Column() {
            if (!this.isStoryPlaying) {
              // 未播放状态 - 显示启动界面
              Column() {
                Text('🎬')
                  .fontSize(100)
                  .margin({ bottom: 20 })
                Text('故事回放')
                  .fontSize(28)
                  .fontColor('#FFFFFF')
                  .fontWeight(FontWeight.Bold)
                  .margin({ bottom: 15 })
                Text('自动播放选定时间段的记忆')
                  .fontSize(16)
                  .fontColor('rgba(255, 255, 255, 0.7)')
                  .margin({ bottom: 10 })
                Text('让时光倒流,重温美好瞬间')
                  .fontSize(14)
                  .fontColor('rgba(155, 89, 182, 0.8)')
                  .margin({ bottom: 20 })
                
                Text(`共有 ${this.storyMemories.length} 个记忆可播放`)
                  .fontSize(14)
                  .fontColor('rgba(255, 255, 255, 0.6)')
                  .margin({ bottom: 30 })
              
                Button('▶️ 开始播放')
                  .fontSize(18)
                  .fontColor('#FFFFFF')
                  .fontWeight(FontWeight.Bold)
                  .linearGradient({
                    angle: 135,
                    colors: [
                      ['rgba(255, 107, 107, 0.8)', 0],
                      ['rgba(255, 159, 64, 0.8)', 1]
                    ]
                  })
                  .borderRadius(28)
                  .padding({ left: 50, right: 50, top: 16, bottom: 16 })
                  .shadow({
                    radius: 20,
                    color: 'rgba(255, 107, 107, 0.4)',
                    offsetX: 0,
                    offsetY: 8
                  })
                  .enabled(this.storyMemories.length > 0)
                  .opacity(this.storyMemories.length > 0 ? 1 : 0.5)
                  .onClick(() => {
                    this.startStoryPlayback();
                  })
              }
              .width('85%')
              .padding(40)
              .linearGradient({
                angle: 135,
                colors: [
                  ['rgba(155, 89, 182, 0.3)', 0],
                  ['rgba(233, 30, 99, 0.3)', 1]
                ]
              })
              .borderRadius(20)
              .backdropBlur(10)
              .border({ width: 1, color: 'rgba(155, 89, 182, 0.3)' })
              .shadow({
                radius: 25,
                color: 'rgba(155, 89, 182, 0.2)',
                offsetX: 0,
                offsetY: 8
              })
            } else {
              // 播放状态 - 显示当前记忆卡片
              Column() {
                // 播放进度指示
                Row() {
                  Text(`正在播放: ${this.currentStoryIndex + 1} / ${this.storyMemories.length}`)
                    .fontSize(14)
                    .fontColor('rgba(255, 255, 255, 0.7)')
                  
                  Progress({
                    value: this.currentStoryIndex + 1,
                    total: this.storyMemories.length,
                    type: ProgressType.Linear
                  })
                    .width(150)
                    .height(4)
                    .color('#4A90E2')
                    .backgroundColor('rgba(255, 255, 255, 0.2)')
                    .margin({ left: 15 })
                }
                .width('90%')
                .justifyContent(FlexAlign.Center)
                .margin({ bottom: 20 })
                
                // 当前记忆卡片
                if (this.storyMemories[this.currentStoryIndex]) {
                  MemoryCard({
                    memory: this.storyMemories[this.currentStoryIndex],
                    onTap: (memory: MemoryItem) => {},
                    onDelete: (id: string) => {}
                  })
                    .width('90%')
                    .margin({ bottom: 20 })
                }
                
                // 控制按钮
                Row({ space: 20 }) {
                  Button('⏮️ 上一个')
                    .fontSize(14)
                    .fontColor('#FFFFFF')
                    .backgroundColor('rgba(74, 144, 226, 0.6)')
                    .borderRadius(20)
                    .padding({ left: 20, right: 20, top: 10, bottom: 10 })
                    .enabled(this.currentStoryIndex > 0)
                    .opacity(this.currentStoryIndex > 0 ? 1 : 0.4)
                    .onClick(() => {
                      if (this.currentStoryIndex > 0) {
                        this.currentStoryIndex--;
                      }
                    })
                  
                  Button('⏹️ 停止')
                    .fontSize(14)
                    .fontColor('#FFFFFF')
                    .backgroundColor('rgba(231, 76, 60, 0.8)')
                    .borderRadius(20)
                    .padding({ left: 25, right: 25, top: 10, bottom: 10 })
                    .onClick(() => {
                      this.stopStoryPlayback();
                    })
                  
                  Button('⏭️ 下一个')
                    .fontSize(14)
                    .fontColor('#FFFFFF')
                    .backgroundColor('rgba(74, 144, 226, 0.6)')
                    .borderRadius(20)
                    .padding({ left: 20, right: 20, top: 10, bottom: 10 })
                    .enabled(this.currentStoryIndex < this.storyMemories.length - 1)
                    .opacity(this.currentStoryIndex < this.storyMemories.length - 1 ? 1 : 0.4)
                    .onClick(() => {
                      if (this.currentStoryIndex < this.storyMemories.length - 1) {
                        this.currentStoryIndex++;
                      }
                    })
                }
                .justifyContent(FlexAlign.Center)
              }
              .width('100%')
              .padding(20)
            }
          }
          .layoutWeight(1)
          .width('100%')
          .justifyContent(FlexAlign.Center)
          .backgroundColor('#0A0E27')
        }
        .width('100%')
        .height('100%')
        .backgroundColor('#0A0E27')
        .transition(TransitionEffect.OPACITY.animation({ duration: 300 }))
      }

      // 音乐控制组件(浮动在右下角) - 使用真实 API
      if (!this.showSplash) {
        SimpleMusicControl()
      }
    }
    .width('100%')
    .height('100%')
  }
}