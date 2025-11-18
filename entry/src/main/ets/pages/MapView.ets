/**
 * 地图视图页面
 * 显示记忆的地理分布
 */

import { MemoryItem } from '../common/types';
import Storage from '../modules/storage';
import RouterUtil from '../common/RouterUtil';

@Entry
@Component
struct MapView {
  @State memories: MemoryItem[] = [];
  @State isLoading: boolean = true;
  @State selectedMemory: MemoryItem | null = null;
  @State centerLat: number = 39.9042;
  @State centerLng: number = 116.4074;
  @State zoomLevel: number = 12;

  async aboutToAppear() {
    await this.loadMemoriesWithLocation();
  }

  /**
   * 加载有位置信息的记忆
   */
  async loadMemoriesWithLocation() {
    this.isLoading = true;

    const result = await Storage.listMemories();

    if (result.success && result.data) {
      // 只保留有位置信息的记忆
      this.memories = result.data.filter(m => m.location !== undefined);
      console.info('Loaded', this.memories.length, 'memories with location');

      // 如果有记忆，设置中心点为第一个记忆的位置
      if (this.memories.length > 0 && this.memories[0].location) {
        this.centerLat = this.memories[0].location.latitude;
        this.centerLng = this.memories[0].location.longitude;
      }
    }

    this.isLoading = false;
  }

  /**
   * 选择记忆
   */
  selectMemory(memory: MemoryItem) {
    this.selectedMemory = memory;
    
    if (memory.location) {
      this.centerLat = memory.location.latitude;
      this.centerLng = memory.location.longitude;
      this.zoomLevel = 15;
    }
  }

  /**
   * 查看记忆详情
   */
  viewMemoryDetail(memory: MemoryItem) {
    RouterUtil.push('pages/DayMemory', {
      date: new Date(memory.timestamp).toISOString().split('T')[0],
      timestamp: memory.timestamp
    });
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

        Text('地图视图')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')

        Blank()

        Text(`${this.memories.length} 个`)
          .fontSize(14)
          .fontColor('rgba(255, 255, 255, 0.6)')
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
          Text('还没有带位置信息的记忆')
            .fontSize(16)
            .fontColor('rgba(255, 255, 255, 0.6)')
            .margin({ bottom: 20 })

          Text('在添加记忆时点击"位置"按钮')
            .fontSize(14)
            .fontColor('rgba(255, 255, 255, 0.4)')
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        Column() {
          // 地图区域（占位，TODO: 集成 HarmonyOS Map Kit）
          Stack({ alignContent: Alignment.Center }) {
            // TODO: 使用 Map 组件
            // import map from '@ohos.map';
            // Map({ center: [this.centerLng, this.centerLat], zoom: this.zoomLevel })

            Column() {
              Text('🗺️')
                .fontSize(48)
                .margin({ bottom: 10 })

              Text('地图视图')
                .fontSize(16)
                .fontColor('rgba(255, 255, 255, 0.8)')
                .margin({ bottom: 5 })

              Text(`中心: ${this.centerLat.toFixed(4)}, ${this.centerLng.toFixed(4)}`)
                .fontSize(12)
                .fontColor('rgba(255, 255, 255, 0.5)')
                .margin({ bottom: 5 })

              Text(`缩放: ${this.zoomLevel}`)
                .fontSize(12)
                .fontColor('rgba(255, 255, 255, 0.5)')
                .margin({ bottom: 10 })

              Text('TODO: 集成 HarmonyOS Map Kit')
                .fontSize(10)
                .fontColor('rgba(255, 255, 255, 0.4)')
            }
            .justifyContent(FlexAlign.Center)
          }
          .width('100%')
          .height(400)
          .backgroundColor('rgba(255, 255, 255, 0.05)')
          .borderRadius(12)
          .margin({ bottom: 10 })

          // 记忆列表（可滚动）
          Text('记忆列表')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 10 })

          Scroll() {
            Column() {
              ForEach(this.memories, (memory: MemoryItem) => {
                Row() {
                  // 缩略图
                  if (memory.photos && memory.photos.length > 0) {
                    Image(memory.photos[0])
                      .width(60)
                      .height(60)
                      .objectFit(ImageFit.Cover)
                      .borderRadius(8)
                      .margin({ right: 15 })
                  } else {
                    Column() {
                      Text('📍')
                        .fontSize(24)
                    }
                    .width(60)
                    .height(60)
                    .justifyContent(FlexAlign.Center)
                    .backgroundColor('rgba(255, 255, 255, 0.05)')
                    .borderRadius(8)
                    .margin({ right: 15 })
                  }

                  // 信息
                  Column() {
                    Text(memory.text || '无标题')
                      .fontSize(14)
                      .fontColor('#FFFFFF')
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                      .alignSelf(ItemAlign.Start)
                      .margin({ bottom: 5 })

                    if (memory.location?.address) {
                      Text(memory.location.address)
                        .fontSize(12)
                        .fontColor('rgba(255, 255, 255, 0.6)')
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                        .alignSelf(ItemAlign.Start)
                        .margin({ bottom: 3 })
                    }

                    if (memory.location) {
                      Text(`${memory.location.latitude.toFixed(4)}, ${memory.location.longitude.toFixed(4)}`)
                        .fontSize(11)
                        .fontColor('rgba(255, 255, 255, 0.4)')
                        .alignSelf(ItemAlign.Start)
                    }
                  }
                  .layoutWeight(1)
                  .alignItems(HorizontalAlign.Start)

                  // 操作按钮
                  Column() {
                    Button('查看')
                      .fontSize(12)
                      .fontColor('#4A90E2')
                      .backgroundColor('rgba(74, 144, 226, 0.1)')
                      .borderRadius(15)
                      .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                      .onClick(() => {
                        this.viewMemoryDetail(memory);
                      })
                  }
                }
                .width('100%')
                .padding(12)
                .backgroundColor(
                  this.selectedMemory?.id === memory.id ? 
                  'rgba(74, 144, 226, 0.2)' : 
                  'rgba(255, 255, 255, 0.05)'
                )
                .borderRadius(8)
                .margin({ bottom: 10 })
                .onClick(() => {
                  this.selectMemory(memory);
                })
              })
            }
            .width('100%')
          }
          .layoutWeight(1)
          .scrollBar(BarState.Auto)
        }
        .width('100%')
        .layoutWeight(1)
        .padding(20)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#0A0E27')
  }
}
