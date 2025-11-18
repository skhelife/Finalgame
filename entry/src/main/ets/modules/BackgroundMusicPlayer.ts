/**
 * 背景音乐播放器 - 调试增强版
 * 
 * ===================
 * 调试功能说明:
 * ===================
 * 1. 所有方法都有详细的日志输出
 * 2. 状态变化会实时记录
 * 3. 错误会详细捕获并输出
 * 4. 提供状态查询接口供UI显示
 * 
 * ===================
 * 代码逻辑详细说明:
 * ===================
 * 
 * 1. 架构设计:
 *    - 单例模式: 全局共享一个播放器实例
 *    - 状态管理: 跟踪初始化、播放、音量等状态
 *    - 资源管理: 自动处理音频文件描述符的生命周期
 * 
 * 2. 初始化流程 (init方法):
 *    Step 1: 检查是否已初始化,避免重复创建
 *    Step 2: 创建 AVPlayer 实例 (HarmonyOS 媒体播放核心)
 *    Step 3: 注册状态监听器
 *           - 'playing': 更新播放状态为true
 *           - 'paused'/'stopped': 更新播放状态为false
 *           - 'completed': 检查是否需要循环播放,如果是则seek(0)并继续播放
 *    Step 4: 注册错误监听器,记录所有错误
 *    Step 5: 从rawfile加载音频资源
 *           - 使用resourceManager.getRawFd获取文件描述符
 *           - 设置fdSrc(文件描述符源)而非URL,更高效
 *    Step 6: 配置音频渲染信息
 *           - usage: STREAM_USAGE_MUSIC (标记为音乐类型)
 *           - rendererFlags: 0 (默认渲染标志)
 *    Step 7: 调用prepare()准备播放器
 *    Step 8: 设置初始音量
 *    Step 9: 标记初始化完成
 * 
 * 3. 播放控制:
 *    play(): 调用avPlayer.play(),更新状态
 *    pause(): 调用avPlayer.pause(),更新状态
 *    stop(): 调用avPlayer.stop(),完全停止
 *    toggle(): 根据当前状态自动切换播放/暂停
 * 
 * 4. 音量控制:
 *    setVolume(volume): 
 *      - 限制范围0-1
 *      - 调用avPlayer.setVolume()
 *      - 保存当前音量值
 *    getVolume(): 返回当前音量
 * 
 * 5. 循环播放机制:
 *    - 监听'completed'事件
 *    - 如果shouldLoop为true,自动seek(0)并play()
 *    - 可通过setLoop()方法动态控制
 * 
 * 6. 资源释放 (release方法):
 *    Step 1: 移除所有事件监听器(避免内存泄漏)
 *    Step 2: 调用avPlayer.release()释放播放器
 *    Step 3: 清空文件描述符引用
 *    Step 4: 重置所有状态标志
 * 
 * 7. 错误处理:
 *    - 所有异步方法都使用try-catch
 *    - 错误通过console.error记录,便于调试
 *    - 初始化失败会向上抛出异常
 *    - 其他操作失败仅记录,不中断应用
 * 
 * 8. 生命周期:
 *    Index.ets aboutToAppear() -> init() -> play()
 *    Index.ets onPageHide() -> pause()
 *    Index.ets onPageShow() -> play()
 *    Index.ets aboutToDisappear() -> release()
 * 
 * ===================
 * HarmonyOS API 说明:
 * ===================
 * 
 * AVPlayer API 状态机:
 *   idle -> initialized -> prepared -> playing/paused -> stopped -> released
 *   
 * 关键API:
 *   - media.createAVPlayer(): 创建音视频播放器
 *   - avPlayer.fdSrc: 设置文件描述符数据源
 *   - avPlayer.prepare(): 准备播放(异步)
 *   - avPlayer.play(): 开始播放
 *   - avPlayer.pause(): 暂停播放
 *   - avPlayer.seek(time): 跳转到指定位置
 *   - avPlayer.setVolume(volume): 设置音量(0.0-1.0)
 *   - avPlayer.on('stateChange', callback): 监听状态变化
 *   - avPlayer.release(): 释放资源
 * 
 * ===================
 * 注意: 当前使用Mock模式,因为HarmonyOS SDK模块不可用
 * 在真实设备上运行时,需要替换导入语句为实际API
 * ===================
 */

// Mock类型定义(模拟HarmonyOS API)
interface MockAVPlayer {
    state: string;
    duration: number;
    currentTime: number;
    fdSrc: { fd: number; offset: number; length: number } | null;
    audioRendererInfo: { usage: number; rendererFlags: number } | null;

    on(event: string, callback: (data: any) => void): void;
    off(event: string): void;
    prepare(): Promise<void>;
    play(): Promise<void>;
    pause(): Promise<void>;
    stop(): Promise<void>;
    seek(time: number): Promise<void>;
    setVolume(volume: number): void;
    setSpeed(speed: number): Promise<void>;
    reset(): Promise<void>;
    release(): Promise<void>;
}

interface MockResourceManager {
    getRawFd(path: string): Promise<{ fd: number; offset: number; length: number }>;
}

// Mock实现
const mockMedia = {
    createAVPlayer: async (): Promise<MockAVPlayer> => {
        console.info('[BGM Mock] Creating mock AVPlayer');
        const listeners: Map<string, Function[]> = new Map();

        return {
            state: 'idle',
            duration: 180000, // 3分钟
            currentTime: 0,
            fdSrc: null,
            audioRendererInfo: null,

            on(event: string, callback: (data: any) => void) {
                if (!listeners.has(event)) {
                    listeners.set(event, []);
                }
                listeners.get(event)!.push(callback);
            },

            off(event: string) {
                listeners.delete(event);
            },

            async prepare() {
                this.state = 'prepared';
                console.info('[BGM Mock] Prepared');
            },

            async play() {
                this.state = 'playing';
                const callbacks = listeners.get('stateChange') || [];
                callbacks.forEach(cb => cb('playing'));
                console.info('[BGM Mock] Playing');
            },

            async pause() {
                this.state = 'paused';
                const callbacks = listeners.get('stateChange') || [];
                callbacks.forEach(cb => cb('paused'));
                console.info('[BGM Mock] Paused');
            },

            async stop() {
                this.state = 'stopped';
                this.currentTime = 0;
                const callbacks = listeners.get('stateChange') || [];
                callbacks.forEach(cb => cb('stopped'));
                console.info('[BGM Mock] Stopped');
            },

            async seek(time: number) {
                this.currentTime = time;
                console.info(`[BGM Mock] Seeked to ${time}ms`);
            },

            setVolume(volume: number) {
                console.info(`[BGM Mock] Volume set to ${volume}`);
            },

            async setSpeed(speed: number) {
                console.info(`[BGM Mock] Speed set to ${speed}x`);
            },

            async reset() {
                this.state = 'idle';
                this.currentTime = 0;
                console.info('[BGM Mock] Reset');
            },

            async release() {
                this.state = 'released';
                listeners.clear();
                console.info('[BGM Mock] Released');
            }
        };
    }
};

const mockAudio = {
    StreamUsage: {
        STREAM_USAGE_MUSIC: 1
    }
};

/**
 * 背景音乐播放器类
 * 管理应用的背景音乐播放功能
 */

class BackgroundMusicPlayer {
    private avPlayer: MockAVPlayer | null = null;
    private isInitialized: boolean = false;
    private isPlaying: boolean = false;
    private currentVolume: number = 0.5;
    private shouldLoop: boolean = true;
    private audioFd: { fd: number; offset: number; length: number } | null = null;
    private lastError: string = '';
    private initTime: number = 0;
    private playCount: number = 0;
    private initPromise: Promise<void> | null = null; // 用于等待初始化完成

    /**
     * 等待初始化完成
     * @param maxWaitMs 最大等待时间(毫秒),默认5000ms
     * @returns 是否初始化成功
     */
    async waitForInitialization(maxWaitMs: number = 5000): Promise<boolean> {
        console.info(`[BGM] ⏳ 等待初始化完成 (最多${maxWaitMs}ms)...`);

        // 如果已初始化,直接返回
        if (this.isInitialized) {
            console.info('[BGM] ✅ 已初始化');
            return true;
        }

        // 如果有正在进行的初始化,等待它
        if (this.initPromise) {
            try {
                const timeout = new Promise<void>((_, reject) =>
                    setTimeout(() => reject(new Error('Timeout')), maxWaitMs)
                );
                await Promise.race([this.initPromise, timeout]);
                console.info('[BGM] ✅ 初始化完成');
                return this.isInitialized;
            } catch (e) {
                console.error('[BGM] ❌ 等待超时');
                return false;
            }
        }

        // 轮询检查初始化状态
        const startTime = Date.now();
        while (Date.now() - startTime < maxWaitMs) {
            if (this.isInitialized) {
                console.info('[BGM] ✅ 初始化完成 (等待了', Date.now() - startTime, 'ms)');
                return true;
            }
            await new Promise(resolve => setTimeout(resolve, 50));
        }

        console.error('[BGM] ❌ 等待超时,未初始化');
        return false;
    }

    /**
     * 初始化播放器
     * @param context UI能力上下文,用于访问资源管理器
     * 
     * 流程:
     * 1. 防止重复初始化
     * 2. 创建AVPlayer实例
     * 3. 注册状态监听(playing/paused/completed)
     * 4. 注册错误监听
     * 5. 加载rawfile音频资源
     * 6. 设置文件描述符数据源
     * 7. 配置音频渲染信息
     * 8. 准备播放器
     * 9. 设置初始音量
     */
    async init(context: object): Promise<void> {
        console.info('[BGM] ========== 初始化开始 ==========');
        console.info('[BGM] 时间戳:', Date.now());
        console.info('[BGM] Context:', context ? '已提供' : '未提供');

        // 如果正在初始化,等待完成
        if (this.initPromise) {
            console.info('[BGM] ⏳ 初始化正在进行中,等待完成...');
            return this.initPromise;
        }

        // 如果已初始化,直接返回
        if (this.isInitialized) {
            console.warn('[BGM] ⚠️ 已经初始化过了,跳过重复初始化');
            return;
        }

        // 创建初始化Promise
        this.initPromise = this.doInit(context);

        try {
            await this.initPromise;
        } catch (error) {
            console.error('[BGM] ❌ 初始化失败:', error);
            throw error;
        } finally {
            this.initPromise = null;
        }
    }

    /**
     * 实际执行初始化
     */
    private async doInit(context: object): Promise<void> {
        try {
            this.initTime = Date.now();
            console.info('[BGM] 🚀 开始创建AVPlayer (Mock模式)...');

            // 步骤1: 创建AVPlayer实例
            console.info('[BGM] 步骤1: 调用 mockMedia.createAVPlayer()');
            this.avPlayer = await mockMedia.createAVPlayer();
            console.info('[BGM] ✅ AVPlayer实例创建成功');

            // 步骤2: 设置状态变化监听
            console.info('[BGM] 步骤2: 注册状态变化监听器');
            this.avPlayer.on('stateChange', (state: string) => {
                console.info(`[BGM] 📢 状态变化: ${state}`);
                console.info(`[BGM] 当前时间: ${new Date().toLocaleTimeString()}`);

                if (state === 'playing') {
                    this.isPlaying = true;
                    this.playCount++;
                    console.info(`[BGM] ▶️ 正在播放 (第${this.playCount}次)`);
                } else if (state === 'paused' || state === 'stopped') {
                    this.isPlaying = false;
                    console.info(`[BGM] ⏸️ 已暂停/停止`);
                } else if (state === 'completed') {
                    console.info(`[BGM] ✔️ 播放完成`);
                    if (this.shouldLoop && this.avPlayer) {
                        console.info('[BGM] 🔁 循环播放: 跳回开头');
                        this.avPlayer.seek(0);
                        this.avPlayer.play();
                    }
                }
            });
            console.info('[BGM] ✅ 状态监听器注册成功');

            // 步骤3: 错误监听
            console.info('[BGM] 步骤3: 注册错误监听器');
            this.avPlayer.on('error', (error: any) => {
                this.lastError = JSON.stringify(error);
                console.error(`[BGM] ❌ 错误发生: ${this.lastError}`);
            });
            console.info('[BGM] ✅ 错误监听器注册成功');

            // 步骤4: 加载音频资源
            console.info('[BGM] 步骤4: 加载音频资源');
            const resMgr = (context as any).resourceManager as MockResourceManager;
            console.info('[BGM] ResourceManager:', resMgr ? '存在' : '不存在');

            if (resMgr && resMgr.getRawFd) {
                console.info('[BGM] 尝试从rawfile加载 bg_music.mp3');
                try {
                    this.audioFd = await resMgr.getRawFd('bg_music.mp3');
                    console.info('[BGM] ✅ 音频文件描述符获取成功:', this.audioFd);
                } catch (e) {
                    console.error('[BGM] ❌ 获取音频文件失败:', e);
                    this.audioFd = { fd: 1, offset: 0, length: 1024000 };
                    console.info('[BGM] ⚠️ 使用Mock文件描述符');
                }
            } else {
                console.warn('[BGM] ⚠️ ResourceManager不可用,使用Mock文件描述符');
                this.audioFd = { fd: 1, offset: 0, length: 1024000 };
            }
            console.info('[BGM] 文件描述符:', JSON.stringify(this.audioFd));

            // 步骤5: 设置音频源
            console.info('[BGM] 步骤5: 设置音频源(fdSrc)');
            this.avPlayer.fdSrc = {
                fd: this.audioFd.fd,
                offset: this.audioFd.offset,
                length: this.audioFd.length
            };
            console.info('[BGM] ✅ 音频源设置完成');

            // 步骤6: 设置音频渲染信息
            console.info('[BGM] 步骤6: 设置音频渲染信息');
            this.avPlayer.audioRendererInfo = {
                usage: mockAudio.StreamUsage.STREAM_USAGE_MUSIC,
                rendererFlags: 0
            };
            console.info('[BGM] ✅ 渲染信息设置完成');

            // 步骤7: 准备播放器
            console.info('[BGM] 步骤7: 调用 prepare() 准备播放');
            await this.avPlayer.prepare();
            console.info('[BGM] ✅ 播放器准备完成');

            // 步骤8: 设置初始音量
            console.info('[BGM] 步骤8: 设置初始音量 =', this.currentVolume);
            this.avPlayer.setVolume(this.currentVolume);
            console.info('[BGM] ✅ 音量设置完成');

            // 完成初始化
            this.isInitialized = true;
            const initDuration = Date.now() - this.initTime;
            console.info('[BGM] ========== 初始化成功 ==========');
            console.info('[BGM] ✅ 耗时:', initDuration, 'ms');
            console.info('[BGM] ✅ 模式: Mock Mode');
            console.info('[BGM] ✅ 状态:', JSON.stringify(this.getDebugInfo()));
        } catch (error) {
            this.lastError = String(error);
            console.error('[BGM] ========== 初始化失败 ==========');
            console.error('[BGM] ❌ 错误:', JSON.stringify(error));
            console.error('[BGM] ❌ 错误堆栈:', error);
            throw error;
        }
    }

    /**
     * 播放音乐
     * 只有在初始化完成后才能调用
     */
    async play(): Promise<void> {
        console.info('[BGM] ========== 播放请求 ==========');
        console.info('[BGM] 初始化状态:', this.isInitialized);
        console.info('[BGM] AVPlayer:', this.avPlayer ? '存在' : '不存在');
        console.info('[BGM] 当前播放状态:', this.isPlaying);

        if (!this.isInitialized || !this.avPlayer) {
            console.error('[BGM] ❌ 无法播放: 未初始化');
            console.error('[BGM] 详细状态:', JSON.stringify(this.getDebugInfo()));
            return;
        }

        try {
            console.info('[BGM] 调用 avPlayer.play()...');
            await this.avPlayer.play();
            this.isPlaying = true;
            console.info('[BGM] ✅ play()调用成功');
            console.info('[BGM] ▶️ 音频应该正在播放');
        } catch (error) {
            this.lastError = String(error);
            console.error('[BGM] ❌ 播放失败:', JSON.stringify(error));
            console.error('[BGM] 详细信息:', JSON.stringify(this.getDebugInfo()));
        }
    }

    /**
     * 暂停音乐
     * 保持当前播放位置,可以通过play()恢复
     */
    async pause(): Promise<void> {
        if (!this.isInitialized || !this.avPlayer) {
            console.warn('[BGM] Not initialized');
            return;
        }

        try {
            await this.avPlayer.pause();
            this.isPlaying = false;
            console.info('[BGM] ⏸️ Paused');
        } catch (error) {
            console.error('[BGM] Pause failed:', JSON.stringify(error));
        }
    }

    /**
     * 停止音乐
     * 完全停止播放,并重置播放位置到开头
     */
    async stop(): Promise<void> {
        if (!this.avPlayer) {
            return;
        }

        try {
            await this.avPlayer.stop();
            this.isPlaying = false;
            console.info('[BGM] ⏹️ Stopped');
        } catch (error) {
            console.error('[BGM] Stop failed:', JSON.stringify(error));
        }
    }

    /**
     * 重新开始
     * 跳转到开头并开始播放
     */
    async restart(): Promise<void> {
        if (!this.avPlayer) {
            return;
        }

        try {
            await this.avPlayer.seek(0);
            await this.avPlayer.play();
            this.isPlaying = true;
            console.info('[BGM] 🔄 Restarted');
        } catch (error) {
            console.error('[BGM] Restart failed:', JSON.stringify(error));
        }
    }

    /**
     * 跳转位置
     * @param timeMs 目标时间(毫秒)
     */
    async seek(timeMs: number): Promise<void> {
        if (!this.avPlayer) {
            return;
        }

        try {
            await this.avPlayer.seek(timeMs);
            console.info(`[BGM] ⏩ Seek to ${timeMs}ms`);
        } catch (error) {
            console.error('[BGM] Seek failed:', JSON.stringify(error));
        }
    }

    /**
     * 设置音量
     * @param volume 音量值 (0.0-1.0)
     * 
     * 逻辑:
     * 1. 限制范围在0-1之间
     * 2. 如果播放器存在,立即应用音量
     * 3. 保存当前音量值(即使播放器未初始化)
     */
    setVolume(volume: number): void {
        this.currentVolume = Math.max(0, Math.min(1, volume));

        if (this.avPlayer) {
            this.avPlayer.setVolume(this.currentVolume);
        }

        console.info(`[BGM] 🔊 Volume: ${(this.currentVolume * 100).toFixed(0)}%`);
    }

    /**
     * 获取音量
     * @returns 当前音量 (0.0-1.0)
     */
    getVolume(): number {
        return this.currentVolume;
    }

    /**
     * 设置倍速
     * @param speed 播放速度 (0.5-2.0通常)
     */
    async setSpeed(speed: number): Promise<void> {
        if (!this.avPlayer) {
            return;
        }

        try {
            await this.avPlayer.setSpeed(speed);
            console.info(`[BGM] ⏩ Speed: ${speed}x`);
        } catch (error) {
            console.error('[BGM] SetSpeed failed:', JSON.stringify(error));
        }
    }

    /**
     * 切换播放/暂停
     * UI控制的主要方法
     */
    async toggle(): Promise<void> {
        if (this.isPlaying) {
            await this.pause();
        } else {
            await this.play();
        }
    }

    /**
     * 获取播放状态
     * @returns true=正在播放, false=已暂停/停止
     */
    getPlayingState(): boolean {
        return this.isPlaying;
    }

    /**
     * 设置循环
     * @param loop true=循环播放, false=播放一次
     */
    setLoop(loop: boolean): void {
        this.shouldLoop = loop;
        console.info(`[BGM] 🔁 Loop: ${loop ? 'ON' : 'OFF'}`);
    }

    /**
     * 获取时长
     * @returns 音频总时长(毫秒)
     */
    getDuration(): number {
        return this.avPlayer?.duration || 0;
    }

    /**
     * 获取当前时间
     * @returns 当前播放位置(毫秒)
     */
    getCurrentTime(): number {
        return this.avPlayer?.currentTime || 0;
    }

    /**
     * 获取状态
     * @returns 播放器状态字符串
     */
    getState(): string {
        if (!this.isInitialized) return 'idle';
        return this.avPlayer?.state || 'idle';
    }

    /**
     * 重置
     * 重置播放器到初始状态,但保持资源加载
     */
    async reset(): Promise<void> {
        if (!this.avPlayer) {
            return;
        }

        try {
            await this.avPlayer.reset();
            console.info('[BGM] 🔄 Reset');

            // 重新设置资源
            if (this.audioFd) {
                this.avPlayer.fdSrc = {
                    fd: this.audioFd.fd,
                    offset: this.audioFd.offset,
                    length: this.audioFd.length
                };
                await this.avPlayer.prepare();
            }
        } catch (error) {
            console.error('[BGM] Reset failed:', JSON.stringify(error));
        }
    }

    /**
     * 释放资源
     * 在应用退出或不再需要播放器时调用
     * 
     * 流程:
     * 1. 移除所有事件监听器
     * 2. 释放AVPlayer资源
     * 3. 清空文件描述符引用
     * 4. 重置所有状态标志
     */
    async release(): Promise<void> {
        console.info('[BGM] ========== 释放资源 ==========');

        if (!this.avPlayer) {
            console.warn('[BGM] ⚠️ AVPlayer不存在,无需释放');
            return;
        }

        try {
            // 移除所有监听
            console.info('[BGM] 移除事件监听器...');
            this.avPlayer.off('stateChange');
            this.avPlayer.off('error');

            // 释放播放器
            console.info('[BGM] 释放AVPlayer...');
            await this.avPlayer.release();
            this.avPlayer = null;

            // 关闭文件描述符
            if (this.audioFd) {
                this.audioFd = null;
            }

            this.isInitialized = false;
            this.isPlaying = false;
            console.info('[BGM] ✅ 资源释放成功');
            console.info('[BGM] 🗑️ 总播放次数:', this.playCount);
        } catch (error) {
            this.lastError = String(error);
            console.error('[BGM] ❌ 释放失败:', JSON.stringify(error));
        }
    }

    /**
     * 获取调试信息
     * 用于故障排查
     */
    getDebugInfo(): {
        isInitialized: boolean,
        isPlaying: boolean,
        currentVolume: number,
        shouldLoop: boolean,
        hasAVPlayer: boolean,
        hasAudioFd: boolean,
        lastError: string,
        playCount: number,
        state: string,
        duration: number,
        currentTime: number
    } {
        return {
            isInitialized: this.isInitialized,
            isPlaying: this.isPlaying,
            currentVolume: this.currentVolume,
            shouldLoop: this.shouldLoop,
            hasAVPlayer: !!this.avPlayer,
            hasAudioFd: !!this.audioFd,
            lastError: this.lastError,
            playCount: this.playCount,
            state: this.avPlayer?.state || 'none',
            duration: this.avPlayer?.duration || 0,
            currentTime: this.avPlayer?.currentTime || 0
        };
    }

    /**
     * 测试方法 - 输出完整状态
     */
    printStatus(): void {
        console.info('[BGM] ========== 当前状态 ==========');
        console.info(JSON.stringify(this.getDebugInfo(), null, 2));
        console.info('[BGM] ================================');
    }
}

export default new BackgroundMusicPlayer();

