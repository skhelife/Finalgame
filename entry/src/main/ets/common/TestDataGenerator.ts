/**
 * 测试数据生成器
 * 用于生成演示数据
 */

import { MemoryItem } from './types';
import { generateId } from './utils';

export class TestDataGenerator {
    /**
     * 生成测试记忆数据
     */
    static generateTestMemories(count: number = 20): MemoryItem[] {
        const memories: MemoryItem[] = [];
        const now = Date.now();

        const moods = ['开心', '平静', '感动', '兴奋', '思考', '放松', '充实', '期待'];
        const texts = [
            '今天天气真好，和朋友们一起去公园散步。',
            '完成了一个重要的项目，感觉很有成就感。',
            '读了一本很棒的书，收获良多。',
            '尝试了新的咖啡店，味道不错。',
            '晚上看了场电影，剧情很感人。',
            '和家人一起吃了顿大餐，很温馨。',
            '运动了一个小时，身体轻松多了。',
            '学习了新的技能，很有趣。',
            '遇到了老朋友，聊得很开心。',
            '在家里做了顿美食，味道还不错。'
        ];

        const quotes = [
            '生活就是那些微小的幸福',
            '珍惜当下，记录美好',
            '每一天都值得被铭记',
            '时光不老，我们不散',
            '平凡的日子里，藏着不平凡的故事',
            '慢下来，感受生活的美好',
            '记录下来，就是永恒',
            '生活需要仪式感',
            '把普通的日子过成诗',
            '用心感受，用爱记录'
        ];

        for (let i = 0; i < count; i++) {
            // 生成过去30天内的随机时间
            const daysAgo = Math.floor(Math.random() * 30);
            const hoursOffset = Math.floor(Math.random() * 24);
            const timestamp = now - (daysAgo * 24 * 60 * 60 * 1000) - (hoursOffset * 60 * 60 * 1000);

            const memory: MemoryItem = {
                id: generateId(),
                timestamp: timestamp,
                photos: Math.random() > 0.3 ? [`/data/photos/test_${i}_1.jpg`] : [],
                videos: Math.random() > 0.8 ? [`/data/videos/test_${i}.mp4`] : [],
                audios: Math.random() > 0.7 ? [`/data/audios/test_${i}.m4a`] : [],
                text: texts[Math.floor(Math.random() * texts.length)],
                mood: moods[Math.floor(Math.random() * moods.length)],
                location: Math.random() > 0.5 ? {
                    latitude: 39.9042 + (Math.random() - 0.5) * 0.1,
                    longitude: 116.4074 + (Math.random() - 0.5) * 0.1,
                    address: `测试地址 ${i + 1}`
                } : undefined,
                aiSummary: Math.random() > 0.6 ?
                    `这是第 ${i + 1} 条记忆的 AI 摘要。${texts[Math.floor(Math.random() * texts.length)]}` :
                    undefined,
                keywords: Math.random() > 0.6 ?
                    [moods[Math.floor(Math.random() * moods.length)], '记录', '生活'] :
                    undefined,
                quote: Math.random() > 0.6 ?
                    quotes[Math.floor(Math.random() * quotes.length)] :
                    undefined
            };

            memories.push(memory);
        }

        // 按时间戳降序排序
        memories.sort((a, b) => b.timestamp - a.timestamp);

        return memories;
    }

    /**
     * 清空测试数据
     */
    static clearTestData(): void {
        AppStorage.setOrCreate('chronotrace_memories', '[]');
    }

    /**
     * 初始化测试数据
     */
    static async initTestData(count: number = 20): Promise<void> {
        const memories = this.generateTestMemories(count);
        const data = JSON.stringify(memories);
        AppStorage.setOrCreate('chronotrace_memories', data);
        console.info('[TestDataGenerator] Generated', memories.length, 'test memories');
    }
}

export default TestDataGenerator;
