/**
 * 单日记忆详情页
 * 显示某一天的所有记忆卡片
 */

import { MemoryItem } from '../common/types';
import Storage from '../modules/storage';
import AIService from '../modules/aiService';
import { formatDate, getDayStart, getDayEnd } from '../common/utils';
import RouterUtil from '../common/RouterUtil';

interface RouteParams extends Record<string, Object> {
  date: string;
  timestamp: number;
}

@Entry
@Component
struct DayMemory {
  @State date: string = '';
  @State timestamp: number = 0;
  @State memories: MemoryItem[] = [];
  @State isLoading: boolean = true;
  @State aiSummary: string = '';
  @State keywords: string[] = [];
  @State quote: string = '';
  @State isGeneratingAI: boolean = false;

  async aboutToAppear() {
    // 获取路由参数
    const params = RouterUtil.getParams<RouteParams>();
    if (params) {
      this.date = params.date || formatDate(Date.now(), 'YYYY-MM-DD');
      this.timestamp = params.timestamp || Date.now();
    }

    await this.loadMemories();
  }

  /**
   * 加载当天的记忆
   */
  async loadMemories() {
    this.isLoading = true;

    const startTime = getDayStart(this.timestamp);
    const endTime = getDayEnd(this.timestamp);

    const result = await Storage.listMemories(startTime, endTime);

    if (result.success && result.data) {
      this.memories = result.data;
      console.info('Loaded', this.memories.length, 'memories for', this.date);

      // 检查是否已有 AI 摘要
      if (this.memories.length > 0 && this.memories[0].aiSummary) {
        this.aiSummary = this.memories[0].aiSummary;
        this.keywords = this.memories[0].keywords || [];
        this.quote = this.memories[0].quote || '';
      }
    }

    this.isLoading = false;
  }

  /**
   * 生成 AI 摘要
   */
  async generateAISummary() {
    if (this.memories.length === 0) return;

    this.isGeneratingAI = true;

    const result = await AIService.generateDailySummary(this.memories);

    if (result.success && result.data) {
      this.aiSummary = result.data.summary;
      this.keywords = result.data.keywords;
      this.quote = result.data.quote;

      // 更新第一个记忆的 AI 摘要
      await Storage.updateAISummary(
        this.memories[0].id,
        this.aiSummary,
        this.keywords,
        this.quote
      );

      console.info('AI summary generated');
    }

    this.isGeneratingAI = false;
  }

  /**
   * 删除记忆
   */
  async deleteMemory(id: string) {
    const result = await Storage.deleteMemory(id);
    
    if (result.success) {
      // 重新加载
      await this.loadMemories();
    }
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

        Text(this.date)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')

        Blank()

        Button()
          .width(40)
          .height(40)
          .backgroundColor(Color.Transparent)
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
        .width('100%')
        .justifyContent(FlexAlign.Center)
      } else if (this.memories.length === 0) {
        Column() {
          Text('这一天还没有记忆')
            .fontSize(16)
            .fontColor('rgba(255, 255, 255, 0.6)')
        }
        .layoutWeight(1)
        .width('100%')
        .justifyContent(FlexAlign.Center)
      } else {
        Scroll() {
          Column() {
            // AI 摘要卡片
            if (this.aiSummary) {
              Column() {
                Text('AI 日记摘要')
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#4A90E2')
                  .margin({ bottom: 10 })

                Text(this.aiSummary)
                  .fontSize(14)
                  .fontColor('#FFFFFF')
                  .lineHeight(22)
                  .margin({ bottom: 15 })

                if (this.keywords.length > 0) {
                  Row() {
                    ForEach(this.keywords, (keyword: string) => {
                      Text(`# ${keyword}`)
                        .fontSize(12)
                        .fontColor('#4A90E2')
                        .padding({ left: 10, right: 10, top: 5, bottom: 5 })
                        .backgroundColor('rgba(74, 144, 226, 0.1)')
                        .borderRadius(12)
                        .margin({ right: 8 })
                    })
                  }
                  .width('100%')
                  .margin({ bottom: 10 })
                }

                if (this.quote) {
                  Text(`"${this.quote}"`)
                    .fontSize(13)
                    .fontColor('rgba(255, 255, 255, 0.8)')
                    .fontStyle(FontStyle.Italic)
                }
              }
              .width('100%')
              .padding(20)
              .backgroundColor('rgba(74, 144, 226, 0.1)')
              .borderRadius(12)
              .margin({ bottom: 15 })
            } else {
              Button(this.isGeneratingAI ? '生成中...' : '🤖 生成 AI 日记摘要')
                .width('100%')
                .fontSize(14)
                .fontColor('#FFFFFF')
                .backgroundColor('#4A90E2')
                .borderRadius(20)
                .margin({ bottom: 15 })
                .enabled(!this.isGeneratingAI)
                .onClick(() => {
                  this.generateAISummary();
                })
            }

            // 记忆卡片列表
            ForEach(this.memories, (memory: MemoryItem, index: number) => {
              Column() {
                // 时间
                Text(formatDate(memory.timestamp, 'HH:mm'))
                  .fontSize(12)
                  .fontColor('rgba(255, 255, 255, 0.6)')
                  .alignSelf(ItemAlign.Start)
                  .margin({ bottom: 10 })

                // 照片网格
                if (memory.photos && memory.photos.length > 0) {
                  Grid() {
                    ForEach(memory.photos.slice(0, 4), (photo: string) => {
                      GridItem() {
                        Image(photo)
                          .width('100%')
                          .height('100%')
                          .objectFit(ImageFit.Cover)
                          .borderRadius(8)
                      }
                    })
                  }
                  .columnsTemplate(memory.photos.length === 1 ? '1fr' : '1fr 1fr')
                  .rowsGap(5)
                  .columnsGap(5)
                  .width('100%')
                  .height(memory.photos.length === 1 ? 200 : 150)
                  .margin({ bottom: 10 })
                }

                // 文本内容
                if (memory.text) {
                  Text(memory.text)
                    .fontSize(14)
                    .fontColor('#FFFFFF')
                    .lineHeight(22)
                    .margin({ bottom: 10 })
                }

                // 心情标签
                if (memory.mood) {
                  Row() {
                    Text(memory.mood)
                      .fontSize(12)
                      .fontColor('#4A90E2')
                      .padding({ left: 10, right: 10, top: 5, bottom: 5 })
                      .backgroundColor('rgba(74, 144, 226, 0.1)')
                      .borderRadius(12)
                  }
                  .margin({ bottom: 10 })
                }

                // 位置信息
                if (memory.location) {
                  Row() {
                    Text('📍')
                      .fontSize(14)
                      .margin({ right: 5 })

                    Text(memory.location.address || 
                      `${memory.location.latitude.toFixed(4)}, ${memory.location.longitude.toFixed(4)}`)
                      .fontSize(12)
                      .fontColor('rgba(255, 255, 255, 0.6)')
                  }
                  .margin({ bottom: 10 })
                }

                // 操作按钮
                Row() {
                  Button('编辑')
                    .fontSize(12)
                    .fontColor('#4A90E2')
                    .backgroundColor('rgba(74, 144, 226, 0.1)')
                    .borderRadius(15)
                    .padding({ left: 15, right: 15, top: 8, bottom: 8 })

                  Blank()

                  Button('删除')
                    .fontSize(12)
                    .fontColor('#E74C3C')
                    .backgroundColor('rgba(231, 76, 60, 0.1)')
                    .borderRadius(15)
                    .padding({ left: 15, right: 15, top: 8, bottom: 8 })
                    .onClick(() => {
                      this.deleteMemory(memory.id);
                    })
                }
                .width('100%')
              }
              .width('100%')
              .padding(15)
              .backgroundColor('rgba(255, 255, 255, 0.05)')
              .borderRadius(12)
              .margin({ bottom: 15 })
            })
          }
          .width('100%')
          .padding(20)
        }
        .layoutWeight(1)
        .scrollBar(BarState.Auto)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#0A0E27')
  }
}
