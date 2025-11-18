/**
 * 音乐播放器调试面板
 * 用于实时显示播放器状态和日志
 */

import { simpleAudioManager } from '../utils/SimpleAudioManager';

@Component
export struct MusicDebugPanel {
  @State debugInfo: string = '';
  @State isExpanded: boolean = false;
  private timer: number = -1;

  aboutToAppear() {
    // 每秒更新一次状态
    this.updateDebugInfo();
    this.timer = setInterval(() => {
      this.updateDebugInfo();
    }, 1000);
  }

  aboutToDisappear() {
    if (this.timer !== -1) {
      clearInterval(this.timer);
    }
  }

  updateDebugInfo() {
    try {
      const info = simpleAudioManager.getDebugInfo();
      this.debugInfo = JSON.stringify(info, null, 2);
    } catch (e) {
      this.debugInfo = `获取状态失败: ${e}`;
    }
  }

  build() {
    Stack({ alignContent: Alignment.TopEnd }) {
      if (this.isExpanded) {
        // 展开的调试面板
        Column({ space: 10 }) {
          // 标题栏
          Row() {
            Text('🎵 音乐播放器调试')
              .fontSize(16)
              .fontColor('#FFFFFF')
              .fontWeight(FontWeight.Bold)
              .layoutWeight(1)

            Button('×')
              .width(30)
              .height(30)
              .fontSize(20)
              .fontColor('#FFFFFF')
              .backgroundColor('rgba(255, 255, 255, 0.2)')
              .borderRadius(15)
              .onClick(() => {
                this.isExpanded = false;
              })
          }
          .width('100%')

          // 状态信息
          Scroll() {
            Text(this.debugInfo)
              .fontSize(12)
              .fontColor('#00FF00')
              .fontFamily('monospace')
              .width('100%')
          }
          .width('100%')
          .height(300)
          .backgroundColor('rgba(0, 0, 0, 0.8)')
          .padding(10)
          .borderRadius(8)

          // 控制按钮
          Row({ space: 10 }) {
            Button('播放')
              .fontSize(12)
              .onClick(async () => {
                await simpleAudioManager.playBackgroundMusic();
                this.updateDebugInfo();
              })
              .layoutWeight(1)

            Button('暂停')
              .fontSize(12)
              .onClick(async () => {
                await simpleAudioManager.pauseBackgroundMusic();
                this.updateDebugInfo();
              })
              .layoutWeight(1)

            Button('刷新')
              .fontSize(12)
              .onClick(() => {
                this.updateDebugInfo();
              })
              .layoutWeight(1)
          }
          .width('100%')
        }
        .width('90%')
        .padding(15)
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
          radius: 20,
          color: 'rgba(0, 0, 0, 0.3)',
          offsetX: 0,
          offsetY: 5
        })
        .margin({ right: 20, top: 20 })
      } else {
        // 折叠的按钮
        Button('🐛')
          .width(50)
          .height(50)
          .fontSize(24)
          .backgroundColor('rgba(255, 165, 0, 0.8)')
          .borderRadius(25)
          .margin({ right: 15, top: 15 })
          .onClick(() => {
            this.isExpanded = true;
            this.updateDebugInfo();
          })
      }
    }
    .width('100%')
    .height('100%')
  }
}
