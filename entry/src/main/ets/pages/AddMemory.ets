/**
 * 添加记忆页面
 * 支持拍照、录音、文本、位置等多模态输入
 */

import { MemoryItem, Location } from '../common/types';
import Storage from '../modules/storage';
import MediaHandler from '../modules/mediaHandler';
import AIService from '../modules/aiService';

@Entry
@Component
struct AddMemory {
  @State photos: string[] = [];
  @State videos: string[] = [];
  @State audios: string[] = [];
  @State text: string = '';
  @State mood: string = '';
  @State location: Location | null = null;
  @State isRecording: boolean = false;
  @State isSaving: boolean = false;
  @State showMoodPicker: boolean = false;

  private moods: string[] = ['开心', '平静', '感动', '兴奋', '思考', '放松', '充实', '期待'];

  /**
   * 拍照
   */
  async takePhoto() {
    const result = await MediaHandler.takePhoto();
    if (result.success && result.data) {
      this.photos.push(result.data);
      console.info('Photo added:', result.data);
    }
  }

  /**
   * 从相册选择
   */
  async pickPhotos() {
    const result = await MediaHandler.pickFromGallery(9 - this.photos.length);
    if (result.success && result.data) {
      this.photos.push(...result.data);
      console.info('Photos added:', result.data.length);
    }
  }

  /**
   * 录音
   */
  async recordAudio() {
    if (this.isRecording) {
      // 停止录音
      this.isRecording = false;
      const result = await MediaHandler.recordAudio(60);
      if (result.success && result.data) {
        this.audios.push(result.data);
        console.info('Audio recorded:', result.data);
      }
    } else {
      // 开始录音
      this.isRecording = true;
    }
  }

  /**
   * 录制视频
   */
  async recordVideo() {
    const result = await MediaHandler.recordVideo(60);
    if (result.success && result.data) {
      this.videos.push(result.data);
      console.info('Video recorded:', result.data);
    }
  }

  /**
   * 获取当前位置
   */
  async getCurrentLocation() {
    // TODO: 使用 HarmonyOS 位置 API
    // import geoLocationManager from '@ohos.geoLocationManager';
    
    // 模拟位置数据
    this.location = {
      latitude: 39.9042,
      longitude: 116.4074
    };
    console.info('Location obtained:', this.location);
  }

  /**
   * 保存记忆
   */
  async saveMemory() {
    if (this.photos.length === 0 && this.videos.length === 0 && 
        this.audios.length === 0 && !this.text) {
      console.warn('No content to save');
      return;
    }

    this.isSaving = true;

    const memory: MemoryItem = {
      id: '',
      timestamp: Date.now(),
      photos: this.photos,
      videos: this.videos,
      audios: this.audios,
      text: this.text,
      mood: this.mood || undefined,
      location: this.location || undefined
    };

    const result = await Storage.saveMemory(memory);
    
    if (result.success) {
      console.info('Memory saved successfully');
      // TODO: 返回主页 - 使用最新的 HarmonyOS 路由 API
    } else {
      console.error('Failed to save memory:', result.error);
    }

    this.isSaving = false;
  }

  /**
   * 生成 AI 摘要
   */
  async generateAISummary() {
    const memory: MemoryItem = {
      id: '',
      timestamp: Date.now(),
      photos: this.photos,
      videos: this.videos,
      audios: this.audios,
      text: this.text,
      mood: this.mood || undefined,
      location: this.location || undefined
    };

    const result = await AIService.generateDailySummary([memory]);
    
    if (result.success && result.data) {
      console.info('AI Summary:', result.data.summary);
      // 可以显示 AI 生成的摘要供用户参考
    }
  }

  build() {
    Column() {
      // 顶部导航栏
      Row() {
        Button('取消')
          .fontSize(16)
          .fontColor('#4A90E2')
          .backgroundColor(Color.Transparent)
          .onClick(() => {
            console.info('Cancel add memory');
            // TODO: 返回 - 使用最新的 HarmonyOS 路由 API
          })
        
        Blank()
        
        Text('新建记忆')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
        
        Blank()
        
        Button(this.isSaving ? '保存中...' : '保存')
          .fontSize(16)
          .fontColor('#4A90E2')
          .backgroundColor(Color.Transparent)
          .enabled(!this.isSaving)
          .onClick(() => {
            this.saveMemory();
          })
      }
      .width('100%')
      .height(60)
      .padding({ left: 20, right: 20 })
      .backgroundColor('#0A0E27')

      Scroll() {
        Column() {
          // 照片区域
          Column() {
            Text('照片/视频')
              .fontSize(16)
              .fontColor('#FFFFFF')
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 10 })
            
            Grid() {
              ForEach(this.photos, (photo: string, index: number) => {
                GridItem() {
                  Stack({ alignContent: Alignment.TopEnd }) {
                    Image(photo)
                      .width('100%')
                      .height('100%')
                      .objectFit(ImageFit.Cover)
                      .borderRadius(8)
                    
                    Button('×')
                      .width(24)
                      .height(24)
                      .fontSize(18)
                      .fontColor('#FFFFFF')
                      .backgroundColor('rgba(0, 0, 0, 0.6)')
                      .borderRadius(12)
                      .margin(5)
                      .onClick(() => {
                        this.photos.splice(index, 1);
                      })
                  }
                  .width('100%')
                  .height('100%')
                }
                .width(100)
                .height(100)
              })
              
              // 添加照片按钮
              if (this.photos.length < 9) {
                GridItem() {
                  Column() {
                    Text('+')
                      .fontSize(32)
                      .fontColor('rgba(255, 255, 255, 0.6)')
                  }
                  .width('100%')
                  .height('100%')
                  .justifyContent(FlexAlign.Center)
                  .backgroundColor('rgba(255, 255, 255, 0.1)')
                  .borderRadius(8)
                  .onClick(() => {
                    this.takePhoto();
                  })
                }
                .width(100)
                .height(100)
              }
            }
            .columnsTemplate('1fr 1fr 1fr')
            .rowsGap(10)
            .columnsGap(10)
            .width('100%')
          }
          .width('100%')
          .padding(20)
          .margin({ bottom: 10 })

          // 文本输入区域
          Column() {
            Text('记录')
              .fontSize(16)
              .fontColor('#FFFFFF')
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 10 })
            
            TextArea({ placeholder: '写下你的故事...' })
              .width('100%')
              .height(120)
              .fontSize(14)
              .fontColor('#FFFFFF')
              .backgroundColor('rgba(255, 255, 255, 0.1)')
              .borderRadius(8)
              .placeholderColor('rgba(255, 255, 255, 0.4)')
              .onChange((value: string) => {
                this.text = value;
              })
          }
          .width('100%')
          .padding(20)
          .margin({ bottom: 10 })

          // 情绪选择
          Column() {
            Text('心情')
              .fontSize(16)
              .fontColor('#FFFFFF')
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 10 })
            
            Grid() {
              ForEach(this.moods, (moodItem: string) => {
                GridItem() {
                  Text(moodItem)
                    .fontSize(14)
                    .fontColor(this.mood === moodItem ? '#FFFFFF' : 'rgba(255, 255, 255, 0.6)')
                    .padding(10)
                    .backgroundColor(this.mood === moodItem ? '#4A90E2' : 'rgba(255, 255, 255, 0.1)')
                    .borderRadius(20)
                    .onClick(() => {
                      this.mood = moodItem;
                    })
                }
              })
            }
            .columnsTemplate('1fr 1fr 1fr 1fr')
            .rowsGap(10)
            .columnsGap(10)
            .width('100%')
          }
          .width('100%')
          .padding(20)
          .margin({ bottom: 10 })

          // 功能按钮
          Column() {
            Row() {
              Button('📷 拍照')
                .fontSize(14)
                .fontColor('#FFFFFF')
                .backgroundColor('rgba(255, 255, 255, 0.1)')
                .borderRadius(20)
                .layoutWeight(1)
                .margin({ right: 5 })
                .onClick(() => {
                  this.takePhoto();
                })
              
              Button(this.isRecording ? '⏹ 停止' : '🎤 录音')
                .fontSize(14)
                .fontColor('#FFFFFF')
                .backgroundColor(this.isRecording ? '#E74C3C' : 'rgba(255, 255, 255, 0.1)')
                .borderRadius(20)
                .layoutWeight(1)
                .margin({ left: 5, right: 5 })
                .onClick(() => {
                  this.recordAudio();
                })
              
              Button('📹 视频')
                .fontSize(14)
                .fontColor('#FFFFFF')
                .backgroundColor('rgba(255, 255, 255, 0.1)')
                .borderRadius(20)
                .layoutWeight(1)
                .margin({ left: 5 })
                .onClick(() => {
                  this.recordVideo();
                })
            }
            .width('100%')
            .margin({ bottom: 10 })
            
            Row() {
              Button('📍 位置')
                .fontSize(14)
                .fontColor('#FFFFFF')
                .backgroundColor(this.location ? '#4A90E2' : 'rgba(255, 255, 255, 0.1)')
                .borderRadius(20)
                .layoutWeight(1)
                .margin({ right: 5 })
                .onClick(() => {
                  this.getCurrentLocation();
                })
              
              Button('🤖 AI 摘要')
                .fontSize(14)
                .fontColor('#FFFFFF')
                .backgroundColor('rgba(255, 255, 255, 0.1)')
                .borderRadius(20)
                .layoutWeight(1)
                .margin({ left: 5 })
                .onClick(() => {
                  this.generateAISummary();
                })
            }
            .width('100%')
          }
          .width('100%')
          .padding(20)
        }
        .width('100%')
      }
      .layoutWeight(1)
      .scrollBar(BarState.Auto)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#0A0E27')
  }
}
