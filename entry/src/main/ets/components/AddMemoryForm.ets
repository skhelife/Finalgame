/**
 * 简易添加记忆组件
 * 可以直接在 Index 页面中使用
 */

import { MemoryItem, Location } from '../common/types';
import { generateId } from '../common/utils';
import Storage from '../modules/storage';
import { AIGenerator } from '../common/AIGenerator';

@Component
export struct AddMemoryForm {
  @State text: string = '';
  @State mood: string = '';
  @State locationName: string = '';
  @State locationAddress: string = '';
  
  onSave?: () => void;
  onCancel?: () => void;

  // 可选的心情列表
  private moods: string[] = ['😊 开心', '😢 难过', '😌 平静', '😎 酷炫', '🤔 思考', '😴 困倦', '😡 生气', '🥳 兴奋'];

  async saveMemory() {
    // 创建位置对象(如果有输入)
    let location: Location | undefined = undefined;
    if (this.locationName || this.locationAddress) {
      location = {
        latitude: Math.random() * 180 - 90, // 随机生成经纬度作为示例
        longitude: Math.random() * 360 - 180,
        address: this.locationAddress || this.locationName
      };
    }

    // 使用AI生成摘要和金句
    let aiSummary: string | undefined = undefined;
    let keywords: string[] | undefined = undefined;
    let quote: string | undefined = undefined;

    if (this.text) {
      const aiResult = AIGenerator.generateSummary(this.text, this.mood);
      aiSummary = aiResult.summary;
      keywords = aiResult.keywords;
      quote = aiResult.quote;
    }

    const newMemory: MemoryItem = {
      id: generateId(),
      timestamp: Date.now(),
      photos: [],
      videos: [],
      audios: [],
      text: this.text,
      mood: this.mood || undefined,
      location: location,
      aiSummary: aiSummary,
      keywords: keywords,
      quote: quote
    };

    const result = await Storage.saveMemory(newMemory);
    if (result.success) {
      console.info('[AddMemoryForm] Memory saved:', newMemory.id);
      // 重置表单
      this.text = '';
      this.mood = '';
      this.locationName = '';
      this.locationAddress = '';
      
      if (this.onSave) {
        this.onSave();
      }
    }
  }

  build() {
    Scroll() {
      Column({ space: 20 }) {
        // 标题
        Text('✨ 创建新记忆')
          .fontSize(26)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .width('100%')
          .margin({ bottom: 10 })

        // 心情选择
        Column({ space: 12 }) {
          Text('💭 选择心情')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
            .width('100%')

          Flex({ wrap: FlexWrap.Wrap }) {
            ForEach(this.moods, (moodOption: string) => {
              Button(moodOption)
                .fontSize(15)
                .fontColor('#FFFFFF')
                .linearGradient(this.mood === moodOption ? {
                  angle: 135,
                  colors: [
                    ['rgba(74, 144, 226, 0.8)', 0],
                    ['rgba(155, 89, 182, 0.8)', 1]
                  ]
                } : {
                  angle: 135,
                  colors: [
                    ['rgba(255, 255, 255, 0.1)', 0],
                    ['rgba(255, 255, 255, 0.05)', 1]
                  ]
                })
                .borderRadius(22)
                .padding({ left: 18, right: 18, top: 10, bottom: 10 })
                .margin({ right: 8, bottom: 10 })
                .border({ 
                  width: this.mood === moodOption ? 2 : 1, 
                  color: this.mood === moodOption ? 'rgba(74, 144, 226, 0.6)' : 'rgba(255, 255, 255, 0.2)' 
                })
                .shadow(this.mood === moodOption ? {
                  radius: 12,
                  color: 'rgba(74, 144, 226, 0.4)',
                  offsetX: 0,
                  offsetY: 4
                } : undefined)
                .onClick(() => {
                  this.mood = moodOption;
                })
            })
          }
          .width('100%')
        }
        .width('100%')
        .padding(18)
        .linearGradient({
          angle: 135,
          colors: [
            ['rgba(30, 39, 73, 0.4)', 0],
            ['rgba(20, 29, 63, 0.6)', 1]
          ]
        })
        .borderRadius(16)
        .backdropBlur(10)
        .border({ width: 1, color: 'rgba(74, 144, 226, 0.2)' })

        // 文本输入
        Column({ space: 12 }) {
          Text('📝 记录想法')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
            .width('100%')

          TextArea({ placeholder: '今天发生了什么有趣的事...' , text: this.text })
            .width('100%')
            .height(160)
            .fontSize(16)
            .backgroundColor('rgba(255, 255, 255, 0.08)')
            .fontColor('#FFFFFF')
            .placeholderColor('rgba(255, 255, 255, 0.4)')
            .borderRadius(12)
            .padding(15)
            .border({ width: 1, color: 'rgba(74, 144, 226, 0.2)' })
            .onChange((value: string) => {
              this.text = value;
            })
        }
        .width('100%')
        .padding(18)
        .linearGradient({
          angle: 135,
          colors: [
            ['rgba(30, 39, 73, 0.4)', 0],
            ['rgba(20, 29, 63, 0.6)', 1]
          ]
        })
        .borderRadius(16)
        .backdropBlur(10)
        .border({ width: 1, color: 'rgba(74, 144, 226, 0.2)' })

        // 位置输入区域
        Column({ space: 12 }) {
          Text('� 添加位置')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
            .width('100%')

          // 位置名称输入
          TextInput({ placeholder: '地点名称 (如: 北京天安门)', text: this.locationName })
            .width('100%')
            .height(50)
            .fontSize(16)
            .backgroundColor('rgba(255, 255, 255, 0.08)')
            .fontColor('#FFFFFF')
            .placeholderColor('rgba(255, 255, 255, 0.4)')
            .borderRadius(12)
            .padding({ left: 15, right: 15 })
            .border({ width: 1, color: 'rgba(78, 205, 196, 0.3)' })
            .onChange((value: string) => {
              this.locationName = value;
            })

          // 详细地址输入
          TextArea({ placeholder: '详细地址 (可选)\n如: 北京市东城区长安街...', text: this.locationAddress })
            .width('100%')
            .height(100)
            .fontSize(15)
            .backgroundColor('rgba(255, 255, 255, 0.08)')
            .fontColor('#FFFFFF')
            .placeholderColor('rgba(255, 255, 255, 0.4)')
            .borderRadius(12)
            .padding(15)
            .border({ width: 1, color: 'rgba(78, 205, 196, 0.3)' })
            .onChange((value: string) => {
              this.locationAddress = value;
            })

          // 显示已输入的位置
          if (this.locationName) {
            Row({ space: 10 }) {
              Text('📌')
                .fontSize(20)
              Text(this.locationName)
                .fontSize(14)
                .fontColor('#4ECDC4')
                .fontWeight(FontWeight.Medium)
              
              Blank()

              Button('清除')
                .fontSize(12)
                .fontColor('#E74C3C')
                .backgroundColor('rgba(231, 76, 60, 0.2)')
                .borderRadius(15)
                .height(30)
                .padding({ left: 12, right: 12 })
                .onClick(() => {
                  this.locationName = '';
                  this.locationAddress = '';
                })
            }
            .width('100%')
            .padding(12)
            .backgroundColor('rgba(78, 205, 196, 0.15)')
            .borderRadius(10)
            .margin({ top: 10 })
          }
        }
        .width('100%')
        .padding(18)
        .linearGradient({
          angle: 135,
          colors: [
            ['rgba(30, 39, 73, 0.4)', 0],
            ['rgba(20, 29, 63, 0.6)', 1]
          ]
        })
        .borderRadius(16)
        .backdropBlur(10)
        .border({ width: 1, color: 'rgba(78, 205, 196, 0.2)' })

        // 保存按钮
        Button('💾 保存记忆')
          .width('100%')
          .height(56)
          .fontSize(19)
          .fontColor('#FFFFFF')
          .fontWeight(FontWeight.Bold)
          .linearGradient({
            angle: 135,
            colors: [
              ['rgba(74, 144, 226, 0.9)', 0],
              ['rgba(155, 89, 182, 0.9)', 1]
            ]
          })
          .borderRadius(28)
          .shadow({
            radius: 20,
            color: 'rgba(74, 144, 226, 0.5)',
            offsetX: 0,
            offsetY: 8
          })
          .margin({ top: 20 })
          .onClick(() => {
            this.saveMemory();
          })

        // 取消按钮
        Button('取消')
          .width('100%')
          .height(50)
          .fontSize(17)
          .fontColor('rgba(255, 255, 255, 0.8)')
          .backgroundColor('rgba(255, 255, 255, 0.08)')
          .borderRadius(25)
          .border({ width: 1, color: 'rgba(255, 255, 255, 0.2)' })
          .margin({ top: 10, bottom: 40 })
          .onClick(() => {
            if (this.onCancel) {
              this.onCancel();
            }
          })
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
