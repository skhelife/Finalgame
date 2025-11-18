/**
 * 记忆卡片组件
 * 用于展示单个记忆项
 */

import { MemoryItem } from '../common/types';
import { formatDate } from '../common/utils';

@Component
export struct MemoryCard {
  @Prop memory: MemoryItem;
  onTap?: (memory: MemoryItem) => void;
  onDelete?: (id: string) => void;
  @State cardScale: number = 1.0;
  @State cardOpacity: number = 1.0;

  build() {
    Column() {
      // 时间标题
      Row() {
        Text(formatDate(this.memory.timestamp, 'MM月DD日 HH:mm'))
          .fontSize(14)
          .fontColor('#FFFFFF')
          .fontWeight(FontWeight.Bold)
        
        Blank()
        
        if (this.memory.mood) {
          Text(this.memory.mood)
            .fontSize(16)
            .padding({ left: 12, right: 12, top: 5, bottom: 5 })
            .linearGradient({
              angle: 135,
              colors: [
                ['rgba(74, 144, 226, 0.2)', 0],
                ['rgba(155, 89, 182, 0.2)', 1]
              ]
            })
            .borderRadius(15)
            .border({ width: 1, color: 'rgba(74, 144, 226, 0.3)' })
        }
      }
      .width('100%')
      .margin({ bottom: 12 })

      // 照片网格（最多显示4张）
      if (this.memory.photos && this.memory.photos.length > 0) {
        Grid() {
          ForEach(this.memory.photos.slice(0, 4), (photo: string, index: number) => {
            GridItem() {
              Column() {
                Text('📷')
                  .fontSize(40)
              }
              .width('100%')
              .height('100%')
              .justifyContent(FlexAlign.Center)
              .linearGradient({
                angle: 135,
                colors: [
                  ['rgba(74, 144, 226, 0.15)', 0],
                  ['rgba(155, 89, 182, 0.15)', 1]
                ]
              })
              .borderRadius(12)
              .shadow({
                radius: 10,
                color: 'rgba(74, 144, 226, 0.2)',
                offsetX: 0,
                offsetY: 2
              })
            }
          })
        }
        .columnsTemplate(this.memory.photos.length === 1 ? '1fr' : '1fr 1fr')
        .rowsGap(8)
        .columnsGap(8)
        .width('100%')
        .height(this.memory.photos.length === 1 ? 160 : 130)
        .margin({ bottom: 12 })
      }

      // 文本内容
      if (this.memory.text) {
        Text(this.memory.text)
          .fontSize(14)
          .fontColor('#FFFFFF')
          .lineHeight(22)
          .maxLines(3)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .margin({ bottom: 10 })
      }

      // AI 摘要
      if (this.memory.aiSummary) {
        Column() {
          Row() {
            Text('🤖 AI 摘要')
              .fontSize(12)
              .fontColor('#8E44AD')
              .fontWeight(FontWeight.Medium)
              .margin({ bottom: 6 })
          }
          .width('100%')

          Text(this.memory.aiSummary)
            .fontSize(13)
            .fontColor('rgba(255, 255, 255, 0.9)')
            .lineHeight(20)
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .width('100%')
        .padding(12)
        .linearGradient({
          angle: 135,
          colors: [
            ['rgba(142, 68, 173, 0.1)', 0],
            ['rgba(74, 144, 226, 0.1)', 1]
          ]
        })
        .borderRadius(10)
        .border({ width: 1, color: 'rgba(142, 68, 173, 0.2)' })
        .margin({ bottom: 12 })
      }

      // 底部信息栏
      Row() {
        // 媒体统计
        if (this.memory.photos && this.memory.photos.length > 0) {
          Text(`📷 ${this.memory.photos.length}`)
            .fontSize(12)
            .fontColor('rgba(255, 255, 255, 0.6)')
            .margin({ right: 10 })
        }
        if (this.memory.videos && this.memory.videos.length > 0) {
          Text(`🎬 ${this.memory.videos.length}`)
            .fontSize(12)
            .fontColor('rgba(255, 255, 255, 0.6)')
            .margin({ right: 10 })
        }
        if (this.memory.audios && this.memory.audios.length > 0) {
          Text(`🎤 ${this.memory.audios.length}`)
            .fontSize(12)
            .fontColor('rgba(255, 255, 255, 0.6)')
            .margin({ right: 10 })
        }
        if (this.memory.location) {
          Text('📍')
            .fontSize(12)
            .fontColor('rgba(255, 255, 255, 0.6)')
            .margin({ right: 10 })
        }

        Blank()

        if (this.onDelete) {
          Button('🗑️')
            .fontSize(14)
            .fontColor('#E74C3C')
            .backgroundColor('rgba(231, 76, 60, 0.15)')
            .borderRadius(15)
            .padding({ left: 12, right: 12, top: 6, bottom: 6 })
            .border({ width: 1, color: 'rgba(231, 76, 60, 0.3)' })
            .onClick(() => {
              if (this.onDelete) {
                this.onDelete(this.memory.id);
              }
            })
        }
      }
      .width('100%')
    }
    .width('100%')
    .padding(18)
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
    .scale({ x: this.cardScale, y: this.cardScale })
    .opacity(this.cardOpacity)
    .animation({
      duration: 200,
      curve: Curve.EaseInOut
    })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        this.cardScale = 0.98;
        this.cardOpacity = 0.9;
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        this.cardScale = 1.0;
        this.cardOpacity = 1.0;
      }
    })
    .onClick(() => {
      if (this.onTap) {
        this.onTap(this.memory);
      }
    })
  }
}
