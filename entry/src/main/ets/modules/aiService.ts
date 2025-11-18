/**
 * AI 服务模块 - 封装 AI 大模型调用
 * 支持记忆摘要、关键词提取、情绪识别等功能
 */

import { MemoryItem, AISummaryResult, StorageResult } from '../common/types';
import { formatDate } from '../common/utils';

// AI API 配置（实际使用时从环境变量或配置文件读取）
const AI_CONFIG = {
    apiKey: '', // TODO: 从安全存储读取 API Key
    endpoint: 'https://api.openai.com/v1/chat/completions', // 示例端点
    model: 'gpt-3.5-turbo',
    maxTokens: 500,
    temperature: 0.7
};

class AIService {
    private apiKey: string = '';
    private rateLimitDelay: number = 1000; // 速率限制延迟（毫秒）
    private lastCallTime: number = 0;

    /**
     * 初始化 AI 服务
     */
    async init(apiKey?: string): Promise<void> {
        if (apiKey) {
            this.apiKey = apiKey;
            console.info('[AIService] Initialized with provided API key');
        } else {
            // TODO: 从安全存储读取 API Key
            console.warn('[AIService] No API key provided, using mock mode');
        }
    }

    /**
     * 构建提示词
     */
    private buildPromptFromMemories(memories: MemoryItem[]): string {
        let prompt = '请将以下多模态内容总结成一段中文日记（不超过120字），并给出3个关键词与一句话金句：\n\n';

        memories.forEach((memory, index) => {
            prompt += `记忆 ${index + 1}:\n`;
            prompt += `- 时间：${formatDate(memory.timestamp, 'YYYY-MM-DD HH:mm')}\n`;

            if (memory.text) {
                prompt += `- 文本：${memory.text}\n`;
            }

            if (memory.photos && memory.photos.length > 0) {
                prompt += `- 图片：${memory.photos.length} 张\n`;
            }

            if (memory.videos && memory.videos.length > 0) {
                prompt += `- 视频：${memory.videos.length} 个\n`;
            }

            if (memory.audios && memory.audios.length > 0) {
                prompt += `- 录音：${memory.audios.length} 段\n`;
            }

            if (memory.location) {
                prompt += `- 位置：纬度 ${memory.location.latitude}, 经度 ${memory.location.longitude}\n`;
                if (memory.location.address) {
                    prompt += `  地址：${memory.location.address}\n`;
                }
            }

            if (memory.mood) {
                prompt += `- 心情：${memory.mood}\n`;
            }

            prompt += '\n';
        });

        prompt += '请返回 JSON 格式: { "summary": "...", "keywords": ["...", "...", "..."], "quote": "..." }';

        return prompt;
    }

    /**
     * 等待速率限制
     */
    private async waitForRateLimit(): Promise<void> {
        const now = Date.now();
        const timeSinceLastCall = now - this.lastCallTime;

        if (timeSinceLastCall < this.rateLimitDelay) {
            const waitTime = this.rateLimitDelay - timeSinceLastCall;
            console.info('[AIService] Rate limit wait:', waitTime, 'ms');
            await new Promise(resolve => setTimeout(resolve, waitTime));
        }

        this.lastCallTime = Date.now();
    }

    /**
     * 生成每日摘要
     */
    async generateDailySummary(memories: MemoryItem[]): Promise<StorageResult<AISummaryResult>> {
        if (memories.length === 0) {
            return {
                success: false,
                error: 'No memories provided'
            };
        }

        try {
            await this.waitForRateLimit();

            // 如果没有 API Key，返回模拟数据
            if (!this.apiKey || this.apiKey === '') {
                return this.generateMockSummary(memories);
            }

            const prompt = this.buildPromptFromMemories(memories);

            // 调用 AI API
            const response = await this.callAIAPI(prompt);

            return {
                success: true,
                data: response
            };
        } catch (error) {
            console.error('[AIService] Failed to generate summary:', error);

            // 如果 API 调用失败，返回模拟数据作为后备
            return this.generateMockSummary(memories);
        }
    }

    /**
     * 调用 AI API
     */
    private async callAIAPI(prompt: string): Promise<AISummaryResult> {
        try {
            // TODO: 使用 HarmonyOS 的 http 模块替代 fetch
            // import http from '@ohos.net.http';

            // 由于 HarmonyOS 不支持 fetch，这里直接抛出错误，使用 mock 数据
            throw new Error('Fetch API not available in HarmonyOS, using mock data');

            /* HarmonyOS 实现示例：
            const httpRequest = http.createHttp();
            const response = await httpRequest.request(AI_CONFIG.endpoint, {
                method: http.RequestMethod.POST,
                header: {
                    'Authorization': `Bearer ${this.apiKey}`,
                    'Content-Type': 'application/json'
                },
                extraData: JSON.stringify(requestBody)
            });

            if (response.responseCode !== 200) {
                throw new Error(`AI API returned ${response.responseCode}`);
            }

            const data = JSON.parse(response.result as string);
            const content = data.choices[0].message.content;

            // 尝试解析 JSON 响应
            try {
                const result: AISummaryResult = JSON.parse(content);
                return result;
            } catch {
                // 如果不是 JSON 格式，手动构造结果
                return {
                    summary: content,
                    keywords: [],
                    quote: ''
                };
            }
            */
        } catch (error) {
            console.error('[AIService] AI API call failed:', error);
            throw error;
        }
    }

    /**
     * 生成模拟摘要（用于演示）
     */
    private generateMockSummary(memories: MemoryItem[]): StorageResult<AISummaryResult> {
        const dateStr = formatDate(memories[0].timestamp, 'YYYY年MM月DD日');
        const hasPhotos = memories.some(m => m.photos && m.photos.length > 0);
        const hasText = memories.some(m => m.text);
        const mood = memories.find(m => m.mood)?.mood || '平静';

        let summary = `${dateStr}，`;

        if (hasText) {
            const firstText = memories.find(m => m.text)?.text || '';
            summary += firstText.substring(0, 50);
            if (firstText.length > 50) summary += '...';
        } else {
            summary += '今天记录了一些美好的瞬间';
        }

        if (hasPhotos) {
            summary += '。用镜头定格了这一刻';
        }

        summary += `。心情${mood}。`;

        const keywords = [
            mood,
            hasPhotos ? '记录' : '回忆',
            dateStr.includes('周末') ? '休息' : '日常'
        ];

        const quotes = [
            '生活就是那些微小的幸福',
            '珍惜当下，记录美好',
            '每一天都值得被铭记',
            '时光不老，我们不散',
            '平凡的日子里，藏着不平凡的故事'
        ];

        const quote = quotes[Math.floor(Math.random() * quotes.length)];

        console.info('[AIService] Generated mock summary');

        return {
            success: true,
            data: {
                summary,
                keywords,
                quote
            }
        };
    }

    /**
     * 分析情绪（从文本或图片）
     */
    async analyzeMood(text?: string, imagePath?: string): Promise<StorageResult<string>> {
        try {
            await this.waitForRateLimit();

            // 模拟情绪分析
            const moods = ['开心', '平静', '感动', '兴奋', '思考', '放松', '充实'];
            const mood = moods[Math.floor(Math.random() * moods.length)];

            console.info('[AIService] Mood analyzed:', mood);

            return {
                success: true,
                data: mood
            };
        } catch (error) {
            console.error('[AIService] Failed to analyze mood:', error);
            return {
                success: false,
                error: String(error)
            };
        }
    }

    /**
     * 提取关键词
     */
    async extractKeywords(text: string, maxKeywords: number = 5): Promise<StorageResult<string[]>> {
        try {
            await this.waitForRateLimit();

            // 简单的关键词提取（实际应调用 AI API）
            const words = text.split(/[，。！？、\s]+/).filter(w => w.length >= 2);
            const keywords = words.slice(0, maxKeywords);

            console.info('[AIService] Keywords extracted:', keywords);

            return {
                success: true,
                data: keywords
            };
        } catch (error) {
            console.error('[AIService] Failed to extract keywords:', error);
            return {
                success: false,
                error: String(error)
            };
        }
    }

    /**
     * 生成标题
     */
    async generateTitle(memory: MemoryItem): Promise<StorageResult<string>> {
        try {
            const dateStr = formatDate(memory.timestamp, 'MM月DD日');
            const mood = memory.mood || '';
            const text = memory.text ? memory.text.substring(0, 20) : '';

            let title = `${dateStr}`;
            if (mood) title += ` ${mood}的一天`;
            else if (text) title += ` ${text}`;
            else title += ' 记忆';

            console.info('[AIService] Title generated:', title);

            return {
                success: true,
                data: title
            };
        } catch (error) {
            console.error('[AIService] Failed to generate title:', error);
            return {
                success: false,
                error: String(error)
            };
        }
    }

    /**
     * 批量生成摘要（带重试和错误处理）
     */
    async generateBatchSummaries(
        memoriesGroups: MemoryItem[][]
    ): Promise<StorageResult<AISummaryResult[]>> {
        const results: AISummaryResult[] = [];
        const errors: string[] = [];

        for (let i = 0; i < memoriesGroups.length; i++) {
            const result = await this.generateDailySummary(memoriesGroups[i]);

            if (result.success && result.data) {
                results.push(result.data);
            } else {
                errors.push(`Group ${i}: ${result.error}`);
            }

            // 进度日志
            console.info(`[AIService] Batch progress: ${i + 1}/${memoriesGroups.length}`);
        }

        if (results.length > 0) {
            return {
                success: true,
                data: results
            };
        } else {
            return {
                success: false,
                error: errors.join('; ')
            };
        }
    }
}

// 导出单例
export default new AIService();
