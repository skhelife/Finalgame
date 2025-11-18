/**
 * 炫酷启动页 - Splash Screen
 * 带有动画效果的启动界面
 */

@Component
export struct SplashScreen {
  @State logoOpacity: number = 0;
  @State logoScale: number = 0.5;
  @State particleOpacity: number = 0;
  @State rotation: number = 0;
  
  onFinish?: () => void;
  
  aboutToAppear() {
    // 渐入动画 - 使用 setTimeout 模拟动画
    setTimeout(() => {
      this.logoOpacity = 1;
      this.logoScale = 1;
    }, 100);

    // 粒子效果延迟出现
    setTimeout(() => {
      this.particleOpacity = 1;
    }, 500);

    // 旋转动画
    this.startRotation();

    // 3秒后自动关闭
    setTimeout(() => {
      this.exitAnimation();
    }, 3000);
  }

  startRotation() {
    // 使用定时器创建持续旋转效果
    const rotateInterval = setInterval(() => {
      this.rotation = (this.rotation + 1) % 360;
    }, 50);

    // 3秒后清除定时器
    setTimeout(() => {
      clearInterval(rotateInterval);
    }, 3000);
  }

  exitAnimation() {
    setTimeout(() => {
      this.logoOpacity = 0;
      this.logoScale = 1.2;
    }, 100);

    setTimeout(() => {
      if (this.onFinish) {
        this.onFinish();
      }
    }, 500);
  }

  build() {
    Stack() {
      // 背景渐变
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

      // 旋转光环背景
      Column()
        .width(400)
        .height(400)
        .borderRadius(200)
        .border({
          width: 2,
          color: 'rgba(74, 144, 226, 0.3)'
        })
        .rotate({ angle: this.rotation })
        .opacity(this.particleOpacity)

      Column()
        .width(320)
        .height(320)
        .borderRadius(160)
        .border({
          width: 1,
          color: 'rgba(138, 94, 226, 0.2)'
        })
        .rotate({ angle: -this.rotation / 2 })
        .opacity(this.particleOpacity)

      // 粒子效果
      Column() {
        ForEach([0, 45, 90, 135, 180, 225, 270, 315], (angle: number) => {
          Column()
            .width(8)
            .height(8)
            .borderRadius(4)
            .backgroundColor('#4A90E2')
            .opacity(0.6)
            .position({
              x: '50%',
              y: '50%'
            })
            .translate({
              x: Math.cos(angle * Math.PI / 180) * 150 - 4,
              y: Math.sin(angle * Math.PI / 180) * 150 - 4
            })
            .shadow({
              radius: 10,
              color: '#4A90E2',
              offsetX: 0,
              offsetY: 0
            })
        })
      }
      .width('100%')
      .height('100%')
      .opacity(this.particleOpacity)
      .rotate({ angle: this.rotation })

      // 主标题内容
      Column({ space: 30 }) {
        // Logo 图标区域
        Column() {
          // 星形图标
          Text('✦')
            .fontSize(80)
            .fontColor('#4A90E2')
            .fontWeight(FontWeight.Lighter)
            .textShadow({
              radius: 20,
              color: '#4A90E2',
              offsetX: 0,
              offsetY: 0
            })

          // 副图标
          Row({ space: 15 }) {
            Text('◆')
              .fontSize(20)
              .fontColor('#8A5EE2')
              .opacity(0.8)
            
            Text('◇')
              .fontSize(16)
              .fontColor('#4A90E2')
              .opacity(0.6)
            
            Text('◆')
              .fontSize(20)
              .fontColor('#8A5EE2')
              .opacity(0.8)
          }
          .margin({ top: 10 })
        }

        // 应用名称
        Column({ space: 8 }) {
          Text('时空印记')
            .fontSize(48)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
            .letterSpacing(5)
            .textShadow({
              radius: 10,
              color: 'rgba(74, 144, 226, 0.5)',
              offsetX: 0,
              offsetY: 2
            })

          Text('ChronoTrace')
            .fontSize(20)
            .fontColor('rgba(255, 255, 255, 0.7)')
            .fontWeight(FontWeight.Medium)
            .letterSpacing(3)
            .fontStyle(FontStyle.Italic)
        }

        // Slogan
        Text('记录时光 · 穿越记忆 · 铭刻永恒')
          .fontSize(14)
          .fontColor('rgba(138, 94, 226, 0.8)')
          .letterSpacing(2)
          .margin({ top: 20 })

        // 加载指示器
        Row({ space: 8 }) {
          ForEach([0, 1, 2], (index: number) => {
            Column()
              .width(8)
              .height(8)
              .borderRadius(4)
              .backgroundColor('#4A90E2')
              .opacity(0.8)
          })
        }
        .margin({ top: 40 })

        // 版本信息
        Text('v1.0.0 Beta')
          .fontSize(11)
          .fontColor('rgba(255, 255, 255, 0.4)')
          .margin({ top: 10 })
      }
      .justifyContent(FlexAlign.Center)
      .opacity(this.logoOpacity)
      .scale({ x: this.logoScale, y: this.logoScale })

      // 底部装饰
      Column() {
        Text('Powered by HarmonyOS')
          .fontSize(12)
          .fontColor('rgba(255, 255, 255, 0.3)')
          .letterSpacing(1)
      }
      .width('100%')
      .position({ x: 0, y: '85%' })
      .opacity(this.particleOpacity)
    }
    .width('100%')
    .height('100%')
  }
}
