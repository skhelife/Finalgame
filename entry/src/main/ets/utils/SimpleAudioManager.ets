import media from '@ohos.multimedia.media';
import { BusinessError } from '@ohos.base';
import { common } from '@kit.AbilityKit';
import resourceManager from '@ohos.resourceManager';

/**
 * 调试信息接口
 */
interface DebugInfo {
  isPlaying: boolean;
  isPaused: boolean;
  isInitialized: boolean;
  currentVolume: number;
  lastSuccessFile: string;
  playerState: string;
}

/**
 * 简化的音频管理器 - 专注于背景音乐播放
 * 从 MyApplication 项目移植,使用真实的 HarmonyOS API
 */
export class SimpleAudioManager {
  private static instance: SimpleAudioManager;
  private player?: media.AVPlayer;
  private isPlaying: boolean = false;
  private isInitialized: boolean = false;
  private isPaused: boolean = false;
  private currentVolume: number = 0.5;
  private lastSuccessFile: string = '';
  private context?: common.UIAbilityContext;

  private constructor() {}

  static getInstance(): SimpleAudioManager {
    if (!SimpleAudioManager.instance) {
      SimpleAudioManager.instance = new SimpleAudioManager();
    }
    return SimpleAudioManager.instance;
  }

  /**
   * 设置上下文
   */
  setContext(context: common.UIAbilityContext): void {
    this.context = context;
    console.log('[SimpleAudioManager] ✅ Context 已设置');
  }

  /**
   * 初始化并播放背景音乐
   * @param fileName 音频文件名,默认为 'bg_music.mp3'
   */
  async playBackgroundMusic(fileName: string = 'bg_music.mp3'): Promise<boolean> {
    console.log('[SimpleAudioManager] 🎵 === 开始播放背景音乐 ===');
    
    try {
      if (this.isPlaying) {
        console.log('[SimpleAudioManager] ✅ 背景音乐已在播放');
        return true;
      }

      // 创建播放器
      if (!this.player) {
        console.log('[SimpleAudioManager] 🔍 创建音频播放器...');
        this.player = await media.createAVPlayer();
        
        // 注册状态监听
        this.player.on('stateChange', (state: media.AVPlayerState) => {
          console.log(`[SimpleAudioManager] 🎵 播放器状态: ${state}`);
          switch (state) {
            case 'playing':
              this.isPlaying = true;
              this.isPaused = false;
              break;
            case 'paused':
              this.isPlaying = false;
              this.isPaused = true;
              break;
            case 'stopped':
            case 'completed':
              this.isPlaying = false;
              this.isPaused = false;
              break;
            case 'error':
              console.error('[SimpleAudioManager] ❌ 播放器进入错误状态');
              this.isPlaying = false;
              break;
          }
        });

        // 注册错误监听
        this.player.on('error', (error: BusinessError) => {
          console.error('[SimpleAudioManager] ❌ 播放器错误:', error);
          this.isPlaying = false;
        });
      }

      // 获取资源管理器
      if (!this.context) {
        console.error('[SimpleAudioManager] ❌ Context 未设置');
        return false;
      }

      const resourceMgr = this.context.resourceManager;

      // 尝试加载音频文件
      let rawFd: resourceManager.RawFileDescriptor | undefined = undefined;
      
      try {
        console.log(`[SimpleAudioManager] 📂 尝试加载音频文件: ${fileName}`);
        rawFd = await resourceMgr.getRawFd(fileName);
        console.log(`[SimpleAudioManager] ✅ 成功获取音频文件: ${fileName}`);
      } catch (error) {
        console.error(`[SimpleAudioManager] ❌ 获取音频文件失败: ${fileName}`, error);
        return false;
      }

      // 重置播放器状态
      if (this.player.state !== 'idle') {
        console.log('[SimpleAudioManager] 🔄 重置播放器...');
        await this.player.reset();
      }

      // 设置音频源
      console.log('[SimpleAudioManager] 📝 设置音频源...');
      this.player.fdSrc = {
        fd: rawFd.fd,
        offset: rawFd.offset,
        length: rawFd.length
      };

      // 等待初始化
      await this.waitForState('initialized');
      console.log('[SimpleAudioManager] ✅ 播放器已初始化');

      // 准备播放
      console.log('[SimpleAudioManager] 🎬 准备播放...');
      await this.player.prepare();
      await this.waitForState('prepared');
      console.log('[SimpleAudioManager] ✅ 播放器准备完成');

      // 设置循环播放和音量
      this.player.loop = true;
      this.player.setVolume(this.currentVolume);
      console.log(`[SimpleAudioManager] 🔁 循环播放已启用, 音量: ${(this.currentVolume * 100).toFixed(0)}%`);

      // 开始播放
      await this.player.play();
      this.lastSuccessFile = fileName;
      this.isInitialized = true;
      
      console.log('[SimpleAudioManager] 🎉 背景音乐播放成功！');
      return true;

    } catch (error) {
      console.error('[SimpleAudioManager] ❌ 背景音乐播放失败:', error);
      return false;
    }
  }

  /**
   * 暂停背景音乐
   */
  async pauseBackgroundMusic(): Promise<void> {
    if (this.player && this.isPlaying) {
      try {
        await this.player.pause();
        this.isPlaying = false;
        this.isPaused = true;
        console.log('[SimpleAudioManager] ⏸️ 背景音乐已暂停');
      } catch (error) {
        console.error('[SimpleAudioManager] ❌ 暂停背景音乐失败:', error);
      }
    }
  }

  /**
   * 恢复背景音乐
   */
  async resumeBackgroundMusic(): Promise<void> {
    if (this.player && !this.isPlaying && this.isPaused) {
      try {
        await this.player.play();
        this.isPlaying = true;
        this.isPaused = false;
        console.log('[SimpleAudioManager] ▶️ 背景音乐已恢复');
      } catch (error) {
        console.error('[SimpleAudioManager] ❌ 恢复背景音乐失败:', error);
      }
    }
  }

  /**
   * 停止背景音乐
   */
  async stopBackgroundMusic(): Promise<void> {
    if (this.player) {
      try {
        await this.player.stop();
        await this.player.reset();
        this.isPlaying = false;
        this.isPaused = false;
        this.isInitialized = false;
        console.log('[SimpleAudioManager] ⏹️ 背景音乐已停止');
      } catch (error) {
        console.error('[SimpleAudioManager] ❌ 停止背景音乐失败:', error);
      }
    }
  }

  /**
   * 设置音量 (0.0 - 1.0)
   */
  setVolume(volume: number): void {
    this.currentVolume = Math.max(0, Math.min(1, volume));
    if (this.player) {
      this.player.setVolume(this.currentVolume);
      console.log(`[SimpleAudioManager] 🔊 音量设置为: ${(this.currentVolume * 100).toFixed(0)}%`);
    }
  }

  /**
   * 获取音量
   */
  getVolume(): number {
    return this.currentVolume;
  }

  /**
   * 获取播放状态
   */
  getPlayingState(): boolean {
    return this.isPlaying;
  }

  /**
   * 获取暂停状态
   */
  getPausedState(): boolean {
    return this.isPaused;
  }

  /**
   * 切换播放/暂停
   */
  async togglePlayback(): Promise<boolean> {
    try {
      if (this.isPlaying) {
        await this.pauseBackgroundMusic();
        return true;
      } else if (this.isPaused) {
        await this.resumeBackgroundMusic();
        return true;
      } else {
        return await this.playBackgroundMusic();
      }
    } catch (error) {
      console.error('[SimpleAudioManager] ❌ 切换播放状态失败:', error);
      return false;
    }
  }

  /**
   * 获取调试信息
   */
  getDebugInfo(): DebugInfo {
    const debugInfo: DebugInfo = {
      isPlaying: this.isPlaying,
      isPaused: this.isPaused,
      isInitialized: this.isInitialized,
      currentVolume: this.currentVolume,
      lastSuccessFile: this.lastSuccessFile,
      playerState: this.player?.state || 'none'
    };
    return debugInfo;
  }

  /**
   * 等待播放器状态变化
   */
  private waitForState(targetState: media.AVPlayerState): Promise<void> {
    return new Promise<void>((resolve, reject) => {
      if (!this.player) {
        reject(new Error('播放器未初始化'));
        return;
      }

      // 如果已经是目标状态,直接返回
      if (this.player.state === targetState) {
        resolve();
        return;
      }

      const timeout = setTimeout(() => {
        reject(new Error(`等待状态 ${targetState} 超时`));
      }, 5000);

      const stateChangeHandler = (state: media.AVPlayerState) => {
        if (state === targetState) {
          clearTimeout(timeout);
          this.player?.off('stateChange', stateChangeHandler);
          resolve();
        } else if (state === 'error') {
          clearTimeout(timeout);
          this.player?.off('stateChange', stateChangeHandler);
          reject(new Error('播放器进入错误状态'));
        }
      };

      this.player.on('stateChange', stateChangeHandler);
    });
  }

  /**
   * 释放资源
   */
  async release(): Promise<void> {
    if (this.player) {
      try {
        await this.player.release();
        this.player = undefined;
        this.isPlaying = false;
        this.isPaused = false;
        this.isInitialized = false;
        console.log('[SimpleAudioManager] 🗑️ 音频播放器已释放');
      } catch (error) {
        console.error('[SimpleAudioManager] ❌ 释放播放器失败:', error);
      }
    }
  }
}

// 导出单例实例
export const simpleAudioManager = SimpleAudioManager.getInstance();
