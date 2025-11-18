/**
 * 背景音乐控制组件
 * 提供浮动的音乐播放/暂停和音量控制按钮
 */

import BackgroundMusicPlayer from '../modules/BackgroundMusicPlayer';

@Component
export struct MusicControl {
  @State isPlaying: boolean = false;
  @State currentVolume: number = 50; // 0-100
  @State showVolumeSlider: boolean = false;

  build() {
    Stack({ alignContent: Alignment.BottomEnd }) {
      // 音量滑块
      if (this.showVolumeSlider) {
        Column({ space: 10 }) {
          // 音量值显示
          Text(`${this.currentVolume}%`)
            .fontSize(14)
            .fontColor('#FFFFFF')
            .fontWeight(FontWeight.Bold)

          // 音量滑块
          Slider({
            value: this.currentVolume,
            min: 0,
            max: 100,
            step: 1,
            style: SliderStyle.InSet,
            direction: Axis.Vertical
          })
            .width(40)
            .height(200)
            .blockColor('#4A90E2')
            .trackColor('rgba(255, 255, 255, 0.2)')
            .selectedColor('#4A90E2')
            .showSteps(false)
            .trackThickness(8)
            .onChange((value: number) => {
              this.currentVolume = Math.round(value);
              BackgroundMusicPlayer.setVolume(value / 100);
            })

          // 关闭按钮
          Button('×')
            .width(30)
            .height(30)
            .fontSize(20)
            .fontColor('#FFFFFF')
            .backgroundColor('rgba(255, 255, 255, 0.2)')
            .borderRadius(15)
            .onClick(() => {
              this.showVolumeSlider = false;
            })
        }
        .width(180)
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
        .margin({ right: 80, bottom: 20 })
        .backdropBlur(20)
      }

      // 控制按钮组
      Column({ space: 12 }) {
        // 音量控制按钮
        Button() {
          Text('🔊')
            .fontSize(24)
        }
        .width(56)
        .height(56)
        .backgroundColor('rgba(74, 144, 226, 0.9)')
        .borderRadius(28)
        .shadow({
          radius: 15,
          color: 'rgba(74, 144, 226, 0.4)',
          offsetX: 0,
          offsetY: 4
        })
        .onClick(() => {
          this.showVolumeSlider = !this.showVolumeSlider;
        })

        // 播放/暂停按钮
        Button() {
          Text(this.isPlaying ? '⏸️' : '▶️')
            .fontSize(24)
        }
        .width(56)
        .height(56)
        .backgroundColor('rgba(74, 144, 226, 0.9)')
        .borderRadius(28)
        .shadow({
          radius: 15,
          color: 'rgba(74, 144, 226, 0.4)',
          offsetX: 0,
          offsetY: 4
        })
        .onClick(async () => {
          await BackgroundMusicPlayer.toggle();
          this.isPlaying = BackgroundMusicPlayer.getPlayingState();
        })
      }
      .margin({ right: 15, bottom: 160 })
    }
    .width('100%')
    .height('100%')
  }

  aboutToAppear() {
    // 初始化时获取当前状态
    this.isPlaying = BackgroundMusicPlayer.getPlayingState();
    this.currentVolume = Math.round(BackgroundMusicPlayer.getVolume() * 100);
  }
}
