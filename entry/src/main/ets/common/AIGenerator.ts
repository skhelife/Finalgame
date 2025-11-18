/**
 * AI 智能摘要生成器
 * 创新点: 基于文本内容和心情自动生成诗意摘要和金句
 */

import { AISummaryResult } from '../common/types';

export class AIGenerator {
    // 诗意模板库
    private static poeticTemplates = [
        { mood: '😊', templates: ['阳光洒落心间,{keyword}如诗般绽放', '欢笑声中,{keyword}成为永恒的乐章'] },
        { mood: '😢', templates: ['泪水凝结成珍珠,记录{keyword}的痕迹', '忧伤如雨,却滋养着{keyword}的成长'] },
        { mood: '😌', templates: ['心如止水,{keyword}在平静中流淌', '岁月静好,{keyword}是最美的风景'] },
        { mood: '😎', templates: ['风华正茂,{keyword}写就传奇篇章', '独特如你,{keyword}是生命的勋章'] },
        { mood: '🤔', templates: ['思绪如潮,{keyword}引发无限遐想', '深思熟虑间,{keyword}成为智慧的源泉'] },
        { mood: '😴', templates: ['在梦境与现实之间,{keyword}悄然绽放', '睡梦中依然记得,{keyword}的温柔'] },
        { mood: '😡', templates: ['怒火中淬炼,{keyword}见证内心的力量', '愤怒过后,{keyword}教会我成长'] },
        { mood: '🥳', templates: ['欢庆时刻,{keyword}点亮生命的光芒', '兴奋不已,{keyword}成就难忘瞬间'] }
    ];

    // 金句模板
    private static quoteTemplates = [
        '时光不语,{keyword}自成章。',
        '此刻的{keyword},是未来的宝藏。',
        '记忆如诗,{keyword}是最美的韵脚。',
        '岁月流转,{keyword}永恒不变。',
        '生活因{keyword}而闪光。',
        '铭记{keyword},便是铭记最好的自己。',
        '每一个{keyword},都值得被温柔以待。',
        '{keyword}如星辰,点亮生命的夜空。'
    ];

    /**
     * 智能提取关键词
     */
    private static extractKeywords(text: string, mood: string): string[] {
        const keywords: string[] = [];

        // 情感关键词库
        const emotionWords = {
            '😊': ['快乐', '幸福', '欢笑', '美好', '温暖'],
            '😢': ['思念', '回忆', '感动', '珍惜', '成长'],
            '😌': ['平静', '安宁', '舒适', '惬意', '自在'],
            '😎': ['自信', '酷炫', '精彩', '成功', '骄傲'],
            '🤔': ['思考', '探索', '领悟', '智慧', '理解'],
            '😴': ['休息', '放松', '梦境', '安心', '宁静'],
            '😡': ['挑战', '突破', '坚强', '勇气', '力量'],
            '🥳': ['庆祝', '狂欢', '激动', '兴奋', '喜悦']
        };

        // 添加基于心情的关键词
        const moodEmoji = mood.split(' ')[0];
        const moodKeywords = emotionWords[moodEmoji] || ['时光', '记忆'];
        keywords.push(...moodKeywords.slice(0, 2));

        // 简单的中文分词(提取2-4字的词组)
        const matches = text.match(/[\u4e00-\u9fa5]{2,4}/g);
        if (matches && matches.length > 0) {
            // 取前3个词
            keywords.push(...matches.slice(0, 3));
        }

        return keywords.slice(0, 5);
    }

    /**
     * 生成AI摘要
     */
    static generateSummary(text: string, mood?: string): AISummaryResult {
        // 提取关键词
        const keywords = this.extractKeywords(text, mood || '');
        const mainKeyword = keywords[0] || '时光';

        // 选择诗意模板
        let summary = '';
        if (mood) {
            const moodEmoji = mood.split(' ')[0];
            const moodTemplate = this.poeticTemplates.find(t => t.mood === moodEmoji);
            if (moodTemplate) {
                const template = moodTemplate.templates[Math.floor(Math.random() * moodTemplate.templates.length)];
                summary = template.replace('{keyword}', mainKeyword);
            }
        }

        if (!summary) {
            summary = `在${mainKeyword}中,留下了深刻的印记。${text.length > 20 ? text.substring(0, 20) + '...' : text}`;
        }

        // 生成金句
        const quoteTemplate = this.quoteTemplates[Math.floor(Math.random() * this.quoteTemplates.length)];
        const quote = quoteTemplate.replace('{keyword}', mainKeyword);

        return {
            summary,
            keywords,
            quote
        };
    }

    /**
     * 生成时间线标题
     */
    static generateTimelineTitle(date: Date): string {
        const hour = date.getHours();
        const month = date.getMonth() + 1;

        // 时段描述
        let timeOfDay = '';
        if (hour >= 5 && hour < 8) timeOfDay = '晨曦微光';
        else if (hour >= 8 && hour < 12) timeOfDay = '朝阳初升';
        else if (hour >= 12 && hour < 14) timeOfDay = '正午时分';
        else if (hour >= 14 && hour < 18) timeOfDay = '午后时光';
        else if (hour >= 18 && hour < 20) timeOfDay = '暮色苍茫';
        else timeOfDay = '星夜璀璨';

        // 季节描述
        let season = '';
        if (month >= 3 && month <= 5) season = '春日';
        else if (month >= 6 && month <= 8) season = '夏日';
        else if (month >= 9 && month <= 11) season = '秋日';
        else season = '冬日';

        return `${season}·${timeOfDay}`;
    }

    /**
     * 生成记忆徽章
     */
    static generateMemoryBadge(memoryCount: number): { title: string, icon: string, description: string } {
        const badges = [
            { min: 1, max: 5, title: '记忆初心者', icon: '🌱', description: '开始记录生活的点滴' },
            { min: 6, max: 20, title: '时光收集者', icon: '📚', description: '用心记录每一个瞬间' },
            { min: 21, max: 50, title: '记忆织梦师', icon: '✨', description: '编织属于自己的记忆之网' },
            { min: 51, max: 100, title: '时空守护者', icon: '🛡️', description: '守护珍贵的时光宝藏' },
            { min: 101, max: 500, title: '传奇记录者', icon: '👑', description: '书写传奇的人生篇章' },
            { min: 501, max: 99999, title: '永恒时光使', icon: '🌟', description: '与时光共舞,铭刻永恒' }
        ];

        const badge = badges.find(b => memoryCount >= b.min && memoryCount <= b.max) || badges[0];
        return badge;
    }
}
