/**
 * 故事模式页面
 * 自动播放选定时间段的记忆，配合 AI 文案
 */

import { MemoryItem } from '../common/types';
import Storage from '../modules/storage';
import AIService from '../modules/aiService';
import MediaHandler from '../modules/mediaHandler';
import { formatDate } from '../common/utils';
import RouterUtil from '../common/RouterUtil';

@Entry
@Component
struct StoryMode {
  @State memories: MemoryItem[] = [];
  @State currentIndex: number = 0;
  @State isPlaying: boolean = false;
  @State isLoading: boolean = true;
  @State storyVideoPath: string = '';
  @State isGeneratingVideo: boolean = false;
  private playTimer: number = 0;

  async aboutToAppear() {
    await this.loadStoryMemories();
  }

  aboutToDisappear() {
    this.stopPlay();
  }

  /**
   * 加载故事记忆（最近一周）
   */
  async loadStoryMemories() {
    this.isLoading = true;

    const endTime = Date.now();
    const startTime = endTime - 7 * 24 * 60 * 60 * 1000; // 最近7天

    const result = await Storage.listMemories(startTime, endTime);

    if (result.success && result.data) {
      // 只选择有照片或视频的记忆
      this.memories = result.data.filter(m => 
        (m.photos && m.photos.length > 0) || 
        (m.videos && m.videos.length > 0)
      );
      console.info('Loaded', this.memories.length, 'story memories');
    }

    this.isLoading = false;
  }

  /**
   * 开始播放
   */
  startPlay() {
    if (this.memories.length === 0) return;

    this.isPlaying = true;
    this.currentIndex = 0;

    // 每5秒切换到下一个
    this.playTimer = setInterval(() => {
      if (this.currentIndex < this.memories.length - 1) {
        this.currentIndex++;
      } else {
        this.stopPlay();
      }
    }, 5000);
  }

  /**
   * 停止播放
   */
  stopPlay() {
    this.isPlaying = false;
    if (this.playTimer) {
      clearInterval(this.playTimer);
      this.playTimer = 0;
    }
  }

  /**
   * 上一个
   */
  previous() {
    if (this.currentIndex > 0) {
      this.currentIndex--;
    }
  }

  /**
   * 下一个
   */
  next() {
    if (this.currentIndex < this.memories.length - 1) {
      this.currentIndex++;
    }
  }

  /**
   * 生成故事视频
   */
  async generateStoryVideo() {
    if (this.memories.length === 0) return;

    this.isGeneratingVideo = true;

    // 收集所有媒体文件
    const mediaList: string[] = [];
    this.memories.forEach(memory => {
      if (memory.photos) mediaList.push(...memory.photos);
      if (memory.videos) mediaList.push(...memory.videos);
    });

    // 收集所有 AI 文案
    const subtitles: string[] = this.memories
      .map(m => m.aiSummary || m.text || '')
      .filter(text => text.length > 0);

    // 合并为视频
    const outputPath = `/data/videos/story_${Date.now()}.mp4`;
    const result = await MediaHandler.mergeToStoryVideo(mediaList, outputPath, subtitles);

    if (result.success && result.data) {
      this.storyVideoPath = result.data;
      console.info('Story video generated:', this.storyVideoPath);

      // 压缩视频
      const compressResult = await MediaHandler.compressVideo(this.storyVideoPath, 30);
      if (compressResult.success && compressResult.data) {
        this.storyVideoPath = compressResult.data;
      }
    }

    this.isGeneratingVideo = false;
  }

  build() {
    Column() {
      // 顶部导航栏
      Row() {
        Button('返回')
          .fontSize(16)
          .fontColor('#4A90E2')
          .backgroundColor(Color.Transparent)
          .onClick(() => {
            RouterUtil.back();
          })

        Blank()

        Text('故事模式')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')

        Blank()

        Button('导出')
          .fontSize(14)
          .fontColor('#4A90E2')
          .backgroundColor('rgba(74, 144, 226, 0.1)')
          .borderRadius(15)
          .padding({ left: 15, right: 15, top: 8, bottom: 8 })
          .onClick(() => {
            this.generateStoryVideo();
          })
      }
      .width('100%')
      .height(60)
      .padding({ left: 20, right: 20 })
      .backgroundColor('#0A0E27')

      if (this.isLoading) {
        Column() {
          LoadingProgress()
            .width(50)
            .height(50)
            .color('#4A90E2')
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else if (this.memories.length === 0) {
        Column() {
          Text('还没有可以播放的故事')
            .fontSize(16)
            .fontColor('rgba(255, 255, 255, 0.6)')
            .margin({ bottom: 20 })

          Button('添加记忆')
            .fontSize(14)
            .fontColor('#FFFFFF')
            .backgroundColor('#4A90E2')
            .borderRadius(20)
            .onClick(() => {
              RouterUtil.push('pages/AddMemory');
            })
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        Column() {
          // 当前记忆展示区
          Column() {
            // 图片/视频展示
            if (this.memories[this.currentIndex].photos && 
                this.memories[this.currentIndex].photos.length > 0) {
              Image(this.memories[this.currentIndex].photos[0])
                .width('100%')
                .height(400)
                .objectFit(ImageFit.Cover)
                .borderRadius(12)
            }

            // AI 文案字幕区
            Column() {
              if (this.memories[this.currentIndex].quote) {
                Text(`"${this.memories[this.currentIndex].quote}"`)
                  .fontSize(16)
                  .fontColor('#FFFFFF')
                  .fontStyle(FontStyle.Italic)
                  .textAlign(TextAlign.Center)
                  .margin({ bottom: 10 })
              }

              if (this.memories[this.currentIndex].aiSummary) {
                Text(this.memories[this.currentIndex].aiSummary)
                  .fontSize(14)
                  .fontColor('rgba(255, 255, 255, 0.9)')
                  .textAlign(TextAlign.Center)
                  .lineHeight(22)
                  .margin({ bottom: 10 })
              } else if (this.memories[this.currentIndex].text) {
                Text(this.memories[this.currentIndex].text)
                  .fontSize(14)
                  .fontColor('rgba(255, 255, 255, 0.9)')
                  .textAlign(TextAlign.Center)
                  .lineHeight(22)
                  .maxLines(3)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                  .margin({ bottom: 10 })
              }

              // 日期
              Text(formatDate(this.memories[this.currentIndex].timestamp, 'YYYY年MM月DD日 HH:mm'))
                .fontSize(12)
                .fontColor('rgba(255, 255, 255, 0.6)')
            }
            .width('100%')
            .padding(20)
            .backgroundColor('rgba(0, 0, 0, 0.5)')
            .borderRadius(12)
            .margin({ top: -80 })
          }
          .width('100%')
          .padding(20)

          // 进度指示器
          Row() {
            ForEach(this.memories.slice(0, 10), (memory: MemoryItem, index: number) => {
              Column()
                .width(index === this.currentIndex ? 30 : 6)
                .height(6)
                .backgroundColor(index === this.currentIndex ? '#4A90E2' : 'rgba(255, 255, 255, 0.3)')
                .borderRadius(3)
                .margin({ left: 3, right: 3 })
            })
          }
          .width('100%')
          .justifyContent(FlexAlign.Center)
          .margin({ top: 20, bottom: 20 })

          // 控制按钮
          Row() {
            Button('上一个')
              .fontSize(14)
              .fontColor('#FFFFFF')
              .backgroundColor('rgba(255, 255, 255, 0.1)')
              .borderRadius(20)
              .layoutWeight(1)
              .margin({ right: 5 })
              .enabled(this.currentIndex > 0)
              .onClick(() => {
                this.previous();
              })

            Button(this.isPlaying ? '暂停' : '播放')
              .fontSize(14)
              .fontColor('#FFFFFF')
              .backgroundColor('#4A90E2')
              .borderRadius(20)
              .layoutWeight(1)
              .margin({ left: 5, right: 5 })
              .onClick(() => {
                if (this.isPlaying) {
                  this.stopPlay();
                } else {
                  this.startPlay();
                }
              })

            Button('下一个')
              .fontSize(14)
              .fontColor('#FFFFFF')
              .backgroundColor('rgba(255, 255, 255, 0.1)')
              .borderRadius(20)
              .layoutWeight(1)
              .margin({ left: 5 })
              .enabled(this.currentIndex < this.memories.length - 1)
              .onClick(() => {
                this.next();
              })
          }
          .width('100%')
          .padding({ left: 20, right: 20 })

          // 导出视频按钮
          if (this.storyVideoPath) {
            Column() {
              Text('故事视频已生成')
                .fontSize(14)
                .fontColor('#4A90E2')
                .margin({ bottom: 10 })

              Text(this.storyVideoPath)
                .fontSize(12)
                .fontColor('rgba(255, 255, 255, 0.6)')
            }
            .width('100%')
            .padding(20)
            .margin({ top: 20 })
          } else if (this.isGeneratingVideo) {
            Column() {
              LoadingProgress()
                .width(40)
                .height(40)
                .color('#4A90E2')
                .margin({ bottom: 10 })

              Text('正在生成故事视频...')
                .fontSize(14)
                .fontColor('rgba(255, 255, 255, 0.6)')
            }
            .width('100%')
            .padding(20)
            .margin({ top: 20 })
          }
        }
        .layoutWeight(1)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#0A0E27')
  }
}
