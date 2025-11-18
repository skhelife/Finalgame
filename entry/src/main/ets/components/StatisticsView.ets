/**
 * 统计页面
 * 展示记忆统计信息和数据分析
 */

import Storage from '../modules/storage';
import { groupMemoriesByDay } from '../common/utils';
import { MemoryItem } from '../common/types';

@Component
export struct StatisticsView {
  @State totalMemories: number = 0;
  @State totalPhotos: number = 0;
  @State totalVideos: number = 0;
  @State totalAudios: number = 0;
  @State daysWithMemories: number = 0;
  @State moodStats: Map<string, number> = new Map();

  aboutToAppear() {
    this.loadStatistics();
  }

  async loadStatistics() {
    const stats = Storage.getStatistics();
    this.totalMemories = stats.total;
    
    // 计算总媒体数量
    const result = await Storage.listMemories();
    if (result.success && result.data) {
      // 统计照片、视频、录音总数
      let photoCount = 0;
      let videoCount = 0;
      let audioCount = 0;
      
      result.data.forEach((memory: MemoryItem) => {
        photoCount += memory.photos?.length || 0;
        videoCount += memory.videos?.length || 0;
        audioCount += memory.audios?.length || 0;
      });
      
      this.totalPhotos = photoCount;
      this.totalVideos = videoCount;
      this.totalAudios = audioCount;
      
      // 计算有记忆的天数
      const grouped = groupMemoriesByDay(result.data);
      this.daysWithMemories = grouped.size;

      // 统计心情分布
      const moodMap = new Map<string, number>();
      result.data.forEach((memory: MemoryItem) => {
        if (memory.mood) {
          moodMap.set(memory.mood, (moodMap.get(memory.mood) || 0) + 1);
        }
      });
      this.moodStats = moodMap;
    }
  }

  build() {
    Scroll() {
      Column({ space: 20 }) {
        // 标题
        Text('📊 数据统计')
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .width('100%')
          .margin({ bottom: 5 })

        // 总记忆数 - 大卡片
        Column() {
          Text(this.totalMemories.toString())
            .fontSize(56)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
            .textShadow({ radius: 10, color: 'rgba(74, 144, 226, 0.6)' })
          Text('总记忆数')
            .fontSize(16)
            .fontColor('rgba(255, 255, 255, 0.8)')
            .margin({ top: 8 })
        }
        .width('100%')
        .padding(30)
        .linearGradient({
          angle: 135,
          colors: [
            ['rgba(74, 144, 226, 0.4)', 0],
            ['rgba(155, 89, 182, 0.4)', 1]
          ]
        })
        .borderRadius(20)
        .backdropBlur(10)
        .border({ width: 1, color: 'rgba(74, 144, 226, 0.3)' })
        .shadow({
          radius: 25,
          color: 'rgba(74, 144, 226, 0.3)',
          offsetX: 0,
          offsetY: 8
        })

        // 媒体统计网格
        Grid() {
          GridItem() {
            Column() {
              Text('📷')
                .fontSize(36)
                .margin({ bottom: 12 })
              Text(this.totalPhotos.toString())
                .fontSize(28)
                .fontWeight(FontWeight.Bold)
                .fontColor('#FFFFFF')
              Text('照片')
                .fontSize(13)
                .fontColor('rgba(255, 255, 255, 0.7)')
                .margin({ top: 8 })
            }
            .width('100%')
            .height('100%')
            .padding(18)
            .linearGradient({
              angle: 135,
              colors: [
                ['rgba(255, 107, 107, 0.3)', 0],
                ['rgba(255, 159, 64, 0.3)', 1]
              ]
            })
            .borderRadius(16)
            .backdropBlur(10)
            .border({ width: 1, color: 'rgba(255, 107, 107, 0.3)' })
            .shadow({
              radius: 15,
              color: 'rgba(255, 107, 107, 0.2)',
              offsetX: 0,
              offsetY: 4
            })
            .justifyContent(FlexAlign.Center)
          }

          GridItem() {
            Column() {
              Text('🎬')
                .fontSize(36)
                .margin({ bottom: 12 })
              Text(this.totalVideos.toString())
                .fontSize(28)
                .fontWeight(FontWeight.Bold)
                .fontColor('#FFFFFF')
              Text('视频')
                .fontSize(13)
                .fontColor('rgba(255, 255, 255, 0.7)')
                .margin({ top: 8 })
            }
            .width('100%')
            .height('100%')
            .padding(18)
            .linearGradient({
              angle: 135,
              colors: [
                ['rgba(78, 205, 196, 0.3)', 0],
                ['rgba(74, 144, 226, 0.3)', 1]
              ]
            })
            .borderRadius(16)
            .backdropBlur(10)
            .border({ width: 1, color: 'rgba(78, 205, 196, 0.3)' })
            .shadow({
              radius: 15,
              color: 'rgba(78, 205, 196, 0.2)',
              offsetX: 0,
              offsetY: 4
            })
            .justifyContent(FlexAlign.Center)
          }

          GridItem() {
            Column() {
              Text('🎤')
                .fontSize(36)
                .margin({ bottom: 12 })
              Text(this.totalAudios.toString())
                .fontSize(28)
                .fontWeight(FontWeight.Bold)
                .fontColor('#FFFFFF')
              Text('录音')
                .fontSize(13)
                .fontColor('rgba(255, 255, 255, 0.7)')
                .margin({ top: 8 })
            }
            .width('100%')
            .height('100%')
            .padding(18)
            .linearGradient({
              angle: 135,
              colors: [
                ['rgba(155, 89, 182, 0.3)', 0],
                ['rgba(233, 30, 99, 0.3)', 1]
              ]
            })
            .borderRadius(16)
            .backdropBlur(10)
            .border({ width: 1, color: 'rgba(155, 89, 182, 0.3)' })
            .shadow({
              radius: 15,
              color: 'rgba(155, 89, 182, 0.2)',
              offsetX: 0,
              offsetY: 4
            })
            .justifyContent(FlexAlign.Center)
          }

          GridItem() {
            Column() {
              Text('📅')
                .fontSize(36)
                .margin({ bottom: 12 })
              Text(this.daysWithMemories.toString())
                .fontSize(28)
                .fontWeight(FontWeight.Bold)
                .fontColor('#FFFFFF')
              Text('记录天数')
                .fontSize(13)
                .fontColor('rgba(255, 255, 255, 0.7)')
                .margin({ top: 8 })
            }
            .width('100%')
            .height('100%')
            .padding(18)
            .linearGradient({
              angle: 135,
              colors: [
                ['rgba(255, 206, 84, 0.3)', 0],
                ['rgba(255, 159, 64, 0.3)', 1]
              ]
            })
            .borderRadius(16)
            .backdropBlur(10)
            .border({ width: 1, color: 'rgba(255, 206, 84, 0.3)' })
            .shadow({
              radius: 15,
              color: 'rgba(255, 206, 84, 0.2)',
              offsetX: 0,
              offsetY: 4
            })
            .justifyContent(FlexAlign.Center)
          }
        }
        .columnsTemplate('1fr 1fr')
        .rowsTemplate('1fr 1fr')
        .columnsGap(15)
        .rowsGap(15)
        .width('100%')
        .height(320)

        // 心情统计
        if (this.moodStats.size > 0) {
          Column({ space: 15 }) {
            Text('💭 心情分布')
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
              .width('100%')

            ForEach(Array.from(this.moodStats.entries()), (entry: [string, number]) => {
              Row() {
                Text(entry[0])
                  .fontSize(16)
                  .fontColor('#FFFFFF')
                  .width(90)

                Column() {
                  Row()
                    .width(`${(entry[1] / this.totalMemories) * 100}%`)
                    .height('100%')
                    .linearGradient({
                      angle: 90,
                      colors: [
                        ['rgba(74, 144, 226, 0.8)', 0],
                        ['rgba(155, 89, 182, 0.8)', 1]
                      ]
                    })
                    .borderRadius(8)
                    .shadow({
                      radius: 8,
                      color: 'rgba(74, 144, 226, 0.4)',
                      offsetX: 0,
                      offsetY: 2
                    })
                }
                .layoutWeight(1)
                .height(28)
                .backgroundColor('rgba(255, 255, 255, 0.08)')
                .borderRadius(8)
                .margin({ left: 12, right: 12 })

                Text(entry[1].toString())
                  .fontSize(16)
                  .fontColor('#4A90E2')
                  .fontWeight(FontWeight.Medium)
                  .width(50)
                  .textAlign(TextAlign.End)
              }
              .width('100%')
            })
          }
          .width('100%')
          .padding(20)
          .linearGradient({
            angle: 135,
            colors: [
              ['rgba(30, 39, 73, 0.6)', 0],
              ['rgba(20, 29, 63, 0.8)', 1]
            ]
          })
          .borderRadius(16)
          .backdropBlur(10)
          .border({ width: 1, color: 'rgba(74, 144, 226, 0.2)' })
          .shadow({
            radius: 20,
            color: 'rgba(0, 0, 0, 0.3)',
            offsetX: 0,
            offsetY: 4
          })
        }

        // 底部间距
        Column()
          .height(20)
      }
      .width('100%')
      .padding(20)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#0A0E27')
    .scrollBar(BarState.Auto)
  }
}
