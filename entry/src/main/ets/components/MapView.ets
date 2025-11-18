/**
 * 地图视图组件 - 显示所有记忆的位置
 */

import { MemoryItem } from '../common/types';
import Storage from '../modules/storage';

@Component
export struct MapView {
  @State memories: MemoryItem[] = [];
  @State selectedMemory: MemoryItem | null = null;
  @State centerLat: number = 39.9042; // 北京天安门
  @State centerLon: number = 116.4074;
  @State zoom: number = 1;

  aboutToAppear() {
    this.loadMemories();
  }

  async loadMemories() {
    const result = await Storage.listMemories();
    if (result.success && result.data) {
      this.memories = result.data.filter(m => m.location !== undefined);
    }
  }

  build() {
    Stack() {
      // 地图背景
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 180,
          colors: [
            ['#1a237e', 0],
            ['#283593', 0.3],
            ['#3949ab', 0.6],
            ['#5c6bc0', 1]
          ]
        })

      // 网格线模拟地图
      Column() {
        ForEach(Array.from({ length: 10 }), (rowItem: number, rowIndex: number) => {
          Row()
            .width('100%')
            .height(1)
            .backgroundColor('rgba(255, 255, 255, 0.1)')
            .margin({ top: rowIndex === 0 ? 0 : '10%' })
        }, (rowItem: number, rowIndex: number) => rowIndex.toString())
      }
      .width('100%')
      .height('100%')

      Row() {
        ForEach(Array.from({ length: 10 }), (colItem: number, colIndex: number) => {
          Column()
            .width(1)
            .height('100%')
            .backgroundColor('rgba(255, 255, 255, 0.1)')
            .margin({ left: colIndex === 0 ? 0 : '10%' })
        }, (colItem: number, colIndex: number) => colIndex.toString())
      }
      .width('100%')
      .height('100%')

      // 记忆标记点
      Column() {
        ForEach(this.memories, (memory: MemoryItem, index: number) => {
          if (memory.location) {
            Stack() {
              // 标记点外圈动画
              Column()
                .width(60)
                .height(60)
                .borderRadius(30)
                .backgroundColor('rgba(74, 144, 226, 0.2)')
                .border({ width: 2, color: 'rgba(74, 144, 226, 0.5)' })

              // 标记点
              Column() {
                Text('📍')
                  .fontSize(28)
              }
              .width(40)
              .height(40)
              .borderRadius(20)
              .backgroundColor('#4A90E2')
              .justifyContent(FlexAlign.Center)
              .shadow({
                radius: 15,
                color: 'rgba(74, 144, 226, 0.6)',
                offsetX: 0,
                offsetY: 4
              })
              .onClick(() => {
                this.selectedMemory = memory;
              })
            }
            .position({
              x: `${((memory.location!.longitude + 180) / 360) * 100}%`,
              y: `${((90 - memory.location!.latitude) / 180) * 100}%`
            })
            .translate({ x: -20, y: -20 })
          }
        }, (memory: MemoryItem) => memory.id)
      }
      .width('100%')
      .height('100%')

      // 顶部信息栏
      Column() {
        Row({ space: 15 }) {
          Text('🗺️')
            .fontSize(24)
          
          Column({ space: 5 }) {
            Text('时空地图')
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
            
            Text(`${this.memories.length} 个记忆点`)
              .fontSize(12)
              .fontColor('rgba(255, 255, 255, 0.7)')
          }
          .alignItems(HorizontalAlign.Start)

          Blank()

          // 缩放控制
          Column({ space: 5 }) {
            Button('+')
              .width(35)
              .height(35)
              .fontSize(20)
              .fontColor('#FFFFFF')
              .backgroundColor('rgba(74, 144, 226, 0.3)')
              .borderRadius(8)
              .onClick(() => {
                this.zoom = Math.min(this.zoom + 0.2, 3);
              })
            
            Button('−')
              .width(35)
              .height(35)
              .fontSize(20)
              .fontColor('#FFFFFF')
              .backgroundColor('rgba(74, 144, 226, 0.3)')
              .borderRadius(8)
              .onClick(() => {
                this.zoom = Math.max(this.zoom - 0.2, 0.5);
              })
          }
        }
        .width('100%')
        .padding(15)
        .linearGradient({
          angle: 180,
          colors: [
            ['rgba(10, 14, 39, 0.9)', 0],
            ['rgba(10, 14, 39, 0.7)', 1]
          ]
        })
        .backdropBlur(20)
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)

      // 底部列表
      Column() {
        Column({ space: 0 }) {
          // 拖动手柄
          Row()
            .width(50)
            .height(5)
            .backgroundColor('rgba(255, 255, 255, 0.3)')
            .borderRadius(3)
            .margin({ top: 10, bottom: 15 })

          if (this.memories.length === 0) {
            Column({ space: 20 }) {
              Text('🌍')
                .fontSize(60)
                .opacity(0.5)
              
              Text('暂无位置记忆')
                .fontSize(16)
                .fontColor('rgba(255, 255, 255, 0.6)')
              
              Text('创建记忆时添加位置即可在此显示')
                .fontSize(13)
                .fontColor('rgba(255, 255, 255, 0.4)')
            }
            .width('100%')
            .padding(40)
          } else {
            Scroll() {
              Column({ space: 12 }) {
                ForEach(this.memories, (memory: MemoryItem) => {
                  Column({ space: 10 }) {
                    Row({ space: 12 }) {
                      Text('📍')
                        .fontSize(24)
                      
                      Column({ space: 5 }) {
                        Text(memory.location?.address || '未知位置')
                          .fontSize(16)
                          .fontWeight(FontWeight.Bold)
                          .fontColor('#FFFFFF')
                          .maxLines(1)
                          .textOverflow({ overflow: TextOverflow.Ellipsis })
                        
                        Text(new Date(memory.timestamp).toLocaleString('zh-CN'))
                          .fontSize(12)
                          .fontColor('rgba(255, 255, 255, 0.6)')
                      }
                      .layoutWeight(1)
                      .alignItems(HorizontalAlign.Start)

                      if (memory.mood) {
                        Text(memory.mood.split(' ')[0])
                          .fontSize(20)
                      }
                    }
                    .width('100%')

                    if (memory.text) {
                      Text(memory.text)
                        .fontSize(14)
                        .fontColor('rgba(255, 255, 255, 0.8)')
                        .maxLines(2)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                        .lineHeight(20)
                    }
                  }
                  .width('100%')
                  .padding(15)
                  .linearGradient({
                    angle: 135,
                    colors: [
                      ['rgba(74, 144, 226, 0.2)', 0],
                      ['rgba(155, 89, 182, 0.2)', 1]
                    ]
                  })
                  .borderRadius(12)
                  .border({ width: 1, color: 'rgba(74, 144, 226, 0.3)' })
                  .onClick(() => {
                    this.selectedMemory = memory;
                  })
                }, (memory: MemoryItem) => memory.id)
              }
              .width('100%')
              .padding({ left: 15, right: 15, bottom: 20 })
            }
            .width('100%')
            .height(300)
            .scrollBar(BarState.Auto)
          }
        }
        .width('100%')
        .padding({ top: 5 })
        .linearGradient({
          angle: 0,
          colors: [
            ['rgba(10, 14, 39, 0.95)', 0],
            ['rgba(20, 24, 49, 0.95)', 1]
          ]
        })
        .borderRadius({ topLeft: 25, topRight: 25 })
        .backdropBlur(20)
      }
      .width('100%')
      .alignItems(HorizontalAlign.Center)
      .position({ x: 0, y: '60%' })

      // 选中记忆详情弹窗
      if (this.selectedMemory) {
        Column() {
          Column({ space: 15 }) {
            Row() {
              Text('记忆详情')
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor('#FFFFFF')
              
              Blank()

              Button('×')
                .width(30)
                .height(30)
                .fontSize(20)
                .fontColor('#FFFFFF')
                .backgroundColor('rgba(255, 255, 255, 0.1)')
                .borderRadius(15)
                .onClick(() => {
                  this.selectedMemory = null;
                })
            }
            .width('100%')

            Column({ space: 12 }) {
              Row({ space: 10 }) {
                Text('📍')
                  .fontSize(28)
                
                Text(this.selectedMemory.location?.address || '未知位置')
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#4ECDC4')
              }

              if (this.selectedMemory.mood) {
                Row({ space: 8 }) {
                  Text('心情:')
                    .fontSize(14)
                    .fontColor('rgba(255, 255, 255, 0.7)')
                  Text(this.selectedMemory.mood)
                    .fontSize(15)
                    .fontColor('#FFFFFF')
                }
              }

              Text(new Date(this.selectedMemory.timestamp).toLocaleString('zh-CN'))
                .fontSize(13)
                .fontColor('rgba(255, 255, 255, 0.6)')

              if (this.selectedMemory.text) {
                Column({ space: 8 }) {
                  Text('记录内容:')
                    .fontSize(14)
                    .fontColor('rgba(255, 255, 255, 0.7)')
                    .width('100%')
                  
                  Text(this.selectedMemory.text)
                    .fontSize(15)
                    .fontColor('#FFFFFF')
                    .lineHeight(22)
                }
                .width('100%')
                .padding(12)
                .backgroundColor('rgba(255, 255, 255, 0.05)')
                .borderRadius(8)
              }
            }
            .width('100%')
          }
          .width('85%')
          .padding(20)
          .linearGradient({
            angle: 135,
            colors: [
              ['rgba(30, 39, 73, 0.95)', 0],
              ['rgba(20, 29, 63, 0.95)', 1]
            ]
          })
          .borderRadius(16)
          .border({ width: 1, color: 'rgba(74, 144, 226, 0.3)' })
          .shadow({
            radius: 30,
            color: 'rgba(0, 0, 0, 0.5)',
            offsetX: 0,
            offsetY: 10
          })
          .backdropBlur(20)
        }
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0, 0, 0, 0.6)')
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          this.selectedMemory = null;
        })
      }
    }
    .width('100%')
    .height('100%')
  }
}
