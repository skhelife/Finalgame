/**
 * 简化的音乐控制组件
 * 从 MyApplication 项目移植
 */

import { simpleAudioManager } from '../utils/SimpleAudioManager';

@Component
export struct SimpleMusicControl {
  @State isPlaying: boolean = false;
  @State volume: number = 50;
  @State isExpanded: boolean = false;

  aboutToAppear() {
    console.log('[SimpleMusicControl] 组件启动');
  }

  async toggleMusic() {
    try {
      await simpleAudioManager.togglePlayback();
      this.isPlaying = simpleAudioManager.getPlayingState();
      console.log('[SimpleMusicControl] 音乐状态切换:', this.isPlaying ? '播放' : '暂停');
    } catch (error) {
      console.error('[SimpleMusicControl] 切换失败:', error);
    }
  }

  onVolumeChange(value: number) {
    this.volume = value;
    const volumeRatio = value / 100;
    simpleAudioManager.setVolume(volumeRatio);
  }

  build() {
    if (this.isExpanded) {
      // 展开的控制面板
      Column({ space: 12 }) {
        // 标题栏
        Row() {
          Text('🎵 音乐控制')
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

        // 播放控制按钮
        Row({ space: 10 }) {
          Button(this.isPlaying ? '⏸️' : '▶️')
            .width(50)
            .height(50)
            .fontSize(24)
            .backgroundColor(this.isPlaying ? '#FFD700' : '#27AE60')
            .borderRadius(25)
            .onClick(() => {
              this.toggleMusic();
            })

          Button('⏹️')
            .width(50)
            .height(50)
            .fontSize(24)
            .backgroundColor('#E74C3C')
            .borderRadius(25)
            .onClick(async () => {
              await simpleAudioManager.stopBackgroundMusic();
              this.isPlaying = false;
            })
        }
        .justifyContent(FlexAlign.Center)

        // 音量控制
        Column({ space: 8 }) {
          Row() {
            Text('🔊')
              .fontSize(16)
            Text(` ${this.volume}%`)
              .fontSize(14)
              .fontColor('#FFFFFF')
          }

          Slider({
            value: this.volume,
            min: 0,
            max: 100,
            step: 1
          })
            .width('100%')
            .trackColor('rgba(255, 255, 255, 0.2)')
            .selectedColor('#4A90E2')
            .blockColor('#FFFFFF')
            .onChange((value: number) => {
              this.onVolumeChange(value);
            })
        }
        .width('100%')
      }
      .width('85%')
      .padding(20)
      .backgroundColor('rgba(10, 14, 39, 0.95)')
      .borderRadius(16)
      .border({
        width: 1,
        color: 'rgba(74, 144, 226, 0.3)'
      })
      .shadow({
        radius: 20,
        color: 'rgba(0, 0, 0, 0.3)',
        offsetX: 0,
        offsetY: 5
      })
      .position({ x: '50%', y: '50%' })
      .translate({ x: '-50%', y: '-50%' })
    } else {
      // 折叠的音乐按钮
      Button() {
        Text(this.isPlaying ? '🎵' : '🎶')
          .fontSize(24)
      }
      .width(60)
      .height(60)
      .backgroundColor(this.isPlaying ? '#4A90E2' : 'rgba(74, 144, 226, 0.6)')
      .borderRadius(30)
      .position({ x: '100%', y: '100%' })
      .translate({ x: '-80vp', y: '-180vp' })
      .shadow({
        radius: 15,
        color: 'rgba(74, 144, 226, 0.4)',
        offsetX: 0,
        offsetY: 4
      })
      .onClick(() => {
        this.isExpanded = true;
      })
    }
  }
}
