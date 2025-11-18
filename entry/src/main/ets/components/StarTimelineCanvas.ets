/**
 * 星环时间线组件
 * 使用 Canvas 绘制星轨，展示记忆时间线
 */

import { MemoryItem } from '../common/types';
import TimelineRenderer, { ParticleData } from '../modules/timelineRenderer';
import Storage from '../modules/storage';

@Component
export struct StarTimelineCanvas {
  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private context: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  private renderer: TimelineRenderer = new TimelineRenderer();
  
  @State canvasWidth: number = 360;
  @State canvasHeight: number = 360;
  @State memories: MemoryItem[] = [];
  @State isLoading: boolean = true;

  async aboutToAppear() {
    await this.loadMemories();
  }

  aboutToDisappear() {
    this.renderer.stopAnimation();
  }

  /**
   * 加载记忆数据
   */
  async loadMemories() {
    this.isLoading = true;
    const result = await Storage.listMemories();
    
    if (result.success && result.data) {
      this.memories = result.data;
      
      // 准备渲染数据
      this.renderer.updateConfig({
        centerX: this.canvasWidth / 2,
        centerY: this.canvasHeight / 2,
        radius: Math.min(this.canvasWidth, this.canvasHeight) * 0.35
      });
      
      this.renderer.prepareParticles(this.memories);
      this.renderer.render(this.context, this.canvasWidth, this.canvasHeight);
      
      // 启动动画
      this.renderer.startAnimation(this.context, this.canvasWidth, this.canvasHeight);
    }
    
    this.isLoading = false;
  }

  /**
   * 处理点击事件
   */
  handleCanvasTap(event: ClickEvent) {
    const particle = this.renderer.hitTest(event.x, event.y);
    
    if (particle) {
      console.info('Tapped particle:', particle.date);
      // TODO: 导航到当天的记忆详情页
      // 使用最新的 HarmonyOS 路由 API
    }
  }

  build() {
    Column() {
      if (this.isLoading) {
        LoadingProgress()
          .width(50)
          .height(50)
          .color('#4A90E2')
      } else {
        Canvas(this.context)
          .width(this.canvasWidth)
          .height(this.canvasHeight)
          .backgroundColor('#0A0E27')
          .onReady(() => {
            this.renderer.render(this.context, this.canvasWidth, this.canvasHeight);
          })
          .onClick((event: ClickEvent) => {
            this.handleCanvasTap(event);
          })
      }
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }
}
