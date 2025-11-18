/**
 * 3D时光胶囊 - 创新展示组件
 * 创新点: 将记忆以3D胶囊形式展示,可旋转查看
 */

import { MemoryItem } from '../common/types';
import Storage from '../modules/storage';
import { AIGenerator } from '../common/AIGenerator';

@Component
export struct TimeCapsuleView {
  @State memories: MemoryItem[] = [];
  @State rotationAngle: number = 0;
  @State selectedIndex: number = 0;
  @State autoRotate: boolean = true;
  private rotateTimer: number = -1;

  aboutToAppear() {
    this.loadMemories();
    this.startAutoRotate();
  }

  aboutToDisappear() {
    if (this.rotateTimer >= 0) {
      clearInterval(this.rotateTimer);
    }
  }

  async loadMemories() {
    const result = await Storage.listMemories();
    if (result.success && result.data) {
      this.memories = result.data;
    }
  }

  startAutoRotate() {
    this.rotateTimer = setInterval(() => {
      if (this.autoRotate) {
        this.rotationAngle = (this.rotationAngle + 1) % 360;
      }
    }, 50);
  }

  build() {
    Stack() {
      // 背景
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 135,
          colors: [
            ['#0A0E27', 0],
            ['#1a1f3a', 0.5],
            ['#2d1b4e', 1]
          ]
        })

      Column({ space: 20 }) {
        // 标题
        Column({ space: 10 }) {
          Text('🎁 时光胶囊')
            .fontSize(32)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
            .textShadow({
              radius: 10,
              color: 'rgba(74, 144, 226, 0.6)',
              offsetX: 0,
              offsetY: 2
            })

          Text('旋转查看你的珍贵记忆')
            .fontSize(14)
            .fontColor('rgba(255, 255, 255, 0.6)')
        }
        .margin({ top: 40, bottom: 20 })

        // 3D胶囊展示区域
        Stack() {
          // 背景光晕
          Column()
            .width(350)
            .height(350)
            .borderRadius(175)
            .linearGradient({
              angle: this.rotationAngle,
              colors: [
                ['rgba(74, 144, 226, 0.3)', 0],
                ['rgba(155, 89, 182, 0.3)', 0.5],
                ['rgba(74, 144, 226, 0.3)', 1]
              ]
            })
            .blur(30)

          // 胶囊容器
          Column() {
            if (this.memories.length === 0) {
              Column({ space: 15 }) {
                Text('📦')
                  .fontSize(80)
                  .opacity(0.5)
                
                Text('还没有时光胶囊')
                  .fontSize(18)
                  .fontColor('rgba(255, 255, 255, 0.6)')
                
                Text('创建记忆后会自动生成')
                  .fontSize(14)
                  .fontColor('rgba(255, 255, 255, 0.4)')
              }
            } else {
              // 圆形排列的胶囊
              Stack() {
                ForEach(this.memories.slice(0, 8), (memory: MemoryItem, index: number) => {
                  Column() {
                    // 胶囊
                    Column({ space: 8 }) {
                      Text(memory.mood?.split(' ')[0] || '💭')
                        .fontSize(32)
                      
                      Text(new Date(memory.timestamp).toLocaleDateString('zh-CN', { month: 'short', day: 'numeric' }))
                        .fontSize(11)
                        .fontColor('#FFFFFF')
                    }
                    .width(70)
                    .height(90)
                    .linearGradient({
                      angle: 135,
                      colors: [
                        ['rgba(74, 144, 226, 0.6)', 0],
                        ['rgba(155, 89, 182, 0.6)', 1]
                      ]
                    })
                    .borderRadius(35)
                    .border({ width: 2, color: this.selectedIndex === index ? '#FFD700' : 'rgba(255, 255, 255, 0.3)' })
                    .justifyContent(FlexAlign.Center)
                    .shadow({
                      radius: 20,
                      color: this.selectedIndex === index ? 'rgba(255, 215, 0, 0.5)' : 'rgba(74, 144, 226, 0.4)',
                      offsetX: 0,
                      offsetY: 5
                    })
                    .scale({ 
                      x: this.selectedIndex === index ? 1.2 : 1.0,
                      y: this.selectedIndex === index ? 1.2 : 1.0
                    })
                    .onClick(() => {
                      this.selectedIndex = index;
                      this.autoRotate = false;
                    })
                  }
                  .position({
                    x: '50%',
                    y: '50%'
                  })
                  .translate({
                    x: Math.cos((index * 45 + this.rotationAngle) * Math.PI / 180) * 120 - 35,
                    y: Math.sin((index * 45 + this.rotationAngle) * Math.PI / 180) * 120 - 45
                  })
                })
              }
              .width(300)
              .height(300)
            }
          }
          .width(300)
          .height(300)
          .justifyContent(FlexAlign.Center)
        }
        .width('100%')
        .height(350)

        // 控制按钮
        Row({ space: 15 }) {
          Button(this.autoRotate ? '⏸ 暂停' : '▶️ 旋转')
            .fontSize(14)
            .fontColor('#FFFFFF')
            .backgroundColor('rgba(74, 144, 226, 0.3)')
            .borderRadius(20)
            .padding({ left: 20, right: 20, top: 10, bottom: 10 })
            .onClick(() => {
              this.autoRotate = !this.autoRotate;
            })

          Button('⬅️')
            .fontSize(16)
            .fontColor('#FFFFFF')
            .backgroundColor('rgba(74, 144, 226, 0.3)')
            .borderRadius(20)
            .width(45)
            .height(45)
            .onClick(() => {
              this.selectedIndex = (this.selectedIndex - 1 + this.memories.length) % this.memories.length;
              this.autoRotate = false;
            })

          Button('➡️')
            .fontSize(16)
            .fontColor('#FFFFFF')
            .backgroundColor('rgba(74, 144, 226, 0.3)')
            .borderRadius(20)
            .width(45)
            .height(45)
            .onClick(() => {
              this.selectedIndex = (this.selectedIndex + 1) % this.memories.length;
              this.autoRotate = false;
            })
        }

        // 选中记忆详情
        if (this.memories.length > 0 && this.memories[this.selectedIndex]) {
          Column({ space: 15 }) {
            // 时间标题
            Text(AIGenerator.generateTimelineTitle(new Date(this.memories[this.selectedIndex].timestamp)))
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFD700')
              .textAlign(TextAlign.Center)

            // 记忆内容
            if (this.memories[this.selectedIndex].text) {
              Text(this.memories[this.selectedIndex].text)
                .fontSize(15)
                .fontColor('rgba(255, 255, 255, 0.9)')
                .maxLines(3)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .lineHeight(22)
                .textAlign(TextAlign.Center)
            }

            // AI生成的金句
            if (this.memories[this.selectedIndex].quote) {
              Column({ space: 8 }) {
                Row() {
                  Text('✨')
                    .fontSize(16)
                  Text(' 时光金句')
                    .fontSize(13)
                    .fontColor('rgba(255, 215, 0, 0.8)')
                }
                
                Text(this.memories[this.selectedIndex].quote || '')
                  .fontSize(16)
                  .fontColor('#FFD700')
                  .fontStyle(FontStyle.Italic)
                  .textAlign(TextAlign.Center)
                  .lineHeight(24)
              }
              .width('100%')
              .padding(15)
              .linearGradient({
                angle: 135,
                colors: [
                  ['rgba(255, 215, 0, 0.1)', 0],
                  ['rgba(255, 215, 0, 0.05)', 1]
                ]
              })
              .borderRadius(12)
              .border({ width: 1, color: 'rgba(255, 215, 0, 0.3)' })
            }
          }
          .width('85%')
          .padding(20)
          .linearGradient({
            angle: 135,
            colors: [
              ['rgba(30, 39, 73, 0.8)', 0],
              ['rgba(20, 29, 63, 0.8)', 1]
            ]
          })
          .borderRadius(16)
          .border({ width: 1, color: 'rgba(74, 144, 226, 0.3)' })
          .shadow({
            radius: 20,
            color: 'rgba(0, 0, 0, 0.3)',
            offsetX: 0,
            offsetY: 5
          })
        }
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
  }
}
