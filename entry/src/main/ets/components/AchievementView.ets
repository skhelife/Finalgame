/**
 * 成就系统 - 游戏化记忆体验
 * 创新点: 根据记忆数量、持续天数等解锁成就徽章
 */

import Storage from '../modules/storage';
import { AIGenerator } from '../common/AIGenerator';

interface Achievement {
  id: string;
  icon: string;
  title: string;
  description: string;
  progress: number;
  total: number;
  unlocked: boolean;
  color: string;
}

@Component
export struct AchievementView {
  @State achievements: Achievement[] = [];
  @State totalMemories: number = 0;
  @State consecutiveDays: number = 0;
  @State badgeIcon: string = '🌱';
  @State badgeTitle: string = '记忆初心者';
  @State badgeDescription: string = '开始记录生活的点滴';

  aboutToAppear() {
    this.loadAchievements();
  }

  async loadAchievements() {
    const stats = Storage.getStatistics();
    this.totalMemories = stats.total;

    // 更新徽章信息
    const badge = AIGenerator.generateMemoryBadge(this.totalMemories);
    this.badgeIcon = badge.icon;
    this.badgeTitle = badge.title;
    this.badgeDescription = badge.description;

    // 计算连续记录天数(简化版)
    const result = await Storage.listMemories();
    if (result.success && result.data) {
      const dates = result.data
        .map(m => new Date(m.timestamp).toDateString())
        .filter((v, i, a) => a.indexOf(v) === i);
      this.consecutiveDays = dates.length;
    }

    // 定义成就列表
    this.achievements = [
      {
        id: 'first_memory',
        icon: '🌱',
        title: '记忆萌芽',
        description: '创建第一个记忆',
        progress: Math.min(this.totalMemories, 1),
        total: 1,
        unlocked: this.totalMemories >= 1,
        color: '#4CAF50'
      },
      {
        id: 'memory_collector',
        icon: '📚',
        title: '收藏家',
        description: '创建10个记忆',
        progress: Math.min(this.totalMemories, 10),
        total: 10,
        unlocked: this.totalMemories >= 10,
        color: '#2196F3'
      },
      {
        id: 'memory_master',
        icon: '👑',
        title: '记忆大师',
        description: '创建50个记忆',
        progress: Math.min(this.totalMemories, 50),
        total: 50,
        unlocked: this.totalMemories >= 50,
        color: '#FFD700'
      },
      {
        id: 'weekly_warrior',
        icon: '🔥',
        title: '坚持一周',
        description: '连续记录7天',
        progress: Math.min(this.consecutiveDays, 7),
        total: 7,
        unlocked: this.consecutiveDays >= 7,
        color: '#FF5722'
      },
      {
        id: 'monthly_legend',
        icon: '⭐',
        title: '月度传奇',
        description: '连续记录30天',
        progress: Math.min(this.consecutiveDays, 30),
        total: 30,
        unlocked: this.consecutiveDays >= 30,
        color: '#9C27B0'
      },
      {
        id: 'location_explorer',
        icon: '🗺️',
        title: '地点探索者',
        description: '记录5个不同位置',
        progress: Math.min(result.data?.filter(m => m.location).length || 0, 5),
        total: 5,
        unlocked: (result.data?.filter(m => m.location).length || 0) >= 5,
        color: '#00BCD4'
      }
    ];
  }

  build() {
    Scroll() {
      Column({ space: 20 }) {
        // 标题和徽章
        Column({ space: 15 }) {
          Text('🏆 成就系统')
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')

          // 当前徽章
          Column({ space: 12 }) {
            Text(this.badgeIcon)
              .fontSize(60)
            
            Text(this.badgeTitle)
              .fontSize(22)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFD700')
            
            Text(this.badgeDescription)
              .fontSize(14)
              .fontColor('rgba(255, 255, 255, 0.7)')
              .textAlign(TextAlign.Center)
            
            Text(`${this.totalMemories} 个记忆`)
              .fontSize(16)
              .fontColor('#4A90E2')
              .margin({ top: 5 })
          }
          .width('100%')
          .padding(25)
          .linearGradient({
            angle: 135,
            colors: [
              ['rgba(255, 215, 0, 0.3)', 0],
              ['rgba(255, 165, 0, 0.3)', 1]
            ]
          })
          .borderRadius(20)
          .border({ width: 2, color: 'rgba(255, 215, 0, 0.5)' })
          .shadow({
            radius: 25,
            color: 'rgba(255, 215, 0, 0.3)',
            offsetX: 0,
            offsetY: 8
          })
        }

        // 成就列表
        Column({ space: 15 }) {
          Text('成就列表')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
            .width('100%')

          ForEach(this.achievements, (achievement: Achievement) => {
            Column({ space: 12 }) {
              Row({ space: 15 }) {
                // 图标
                Column() {
                  Text(achievement.icon)
                    .fontSize(36)
                }
                .width(60)
                .height(60)
                .borderRadius(30)
                .backgroundColor(achievement.unlocked ? achievement.color + '40' : 'rgba(255, 255, 255, 0.1)')
                .border({ width: 2, color: achievement.unlocked ? achievement.color : 'rgba(255, 255, 255, 0.2)' })
                .justifyContent(FlexAlign.Center)
                .opacity(achievement.unlocked ? 1 : 0.5)

                // 信息
                Column({ space: 6 }) {
                  Text(achievement.title)
                    .fontSize(17)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(achievement.unlocked ? '#FFFFFF' : 'rgba(255, 255, 255, 0.5)')
                  
                  Text(achievement.description)
                    .fontSize(13)
                    .fontColor(achievement.unlocked ? 'rgba(255, 255, 255, 0.7)' : 'rgba(255, 255, 255, 0.4)')
                  
                  // 进度条
                  Row() {
                    Column()
                      .layoutWeight(1)
                      .height(6)
                      .backgroundColor('rgba(255, 255, 255, 0.1)')
                      .borderRadius(3)
                    
                    Column()
                      .width(`${(achievement.progress / achievement.total) * 100}%`)
                      .height(6)
                      .linearGradient({
                        angle: 90,
                        colors: achievement.unlocked ? [
                          [achievement.color, 0],
                          [achievement.color + 'CC', 1]
                        ] : [
                          ['rgba(255, 255, 255, 0.3)', 0],
                          ['rgba(255, 255, 255, 0.2)', 1]
                        ]
                      })
                      .borderRadius(3)
                      .position({ x: 0, y: 0 })
                  }
                  .width('100%')
                  .height(6)

                  Text(`${achievement.progress}/${achievement.total}`)
                    .fontSize(12)
                    .fontColor(achievement.unlocked ? achievement.color : 'rgba(255, 255, 255, 0.4)')
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)

                // 解锁状态
                if (achievement.unlocked) {
                  Text('✓')
                    .fontSize(24)
                    .fontColor(achievement.color)
                    .fontWeight(FontWeight.Bold)
                } else {
                  Text('🔒')
                    .fontSize(20)
                    .opacity(0.3)
                }
              }
              .width('100%')
              .padding(15)
            }
            .width('100%')
            .linearGradient({
              angle: 135,
              colors: achievement.unlocked ? [
                [achievement.color + '20', 0],
                [achievement.color + '10', 1]
              ] : [
                ['rgba(255, 255, 255, 0.05)', 0],
                ['rgba(255, 255, 255, 0.02)', 1]
              ]
            })
            .borderRadius(16)
            .border({ 
              width: 1, 
              color: achievement.unlocked ? achievement.color + '40' : 'rgba(255, 255, 255, 0.1)' 
            })
          })
        }

        // 底部间距
        Column()
          .height(20)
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
