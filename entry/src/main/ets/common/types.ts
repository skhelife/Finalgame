/**
 * ChronoTrace 应用的核心数据类型定义
 */

/**
 * 记忆项数据结构
 */
export interface MemoryItem {
    id: string;
    timestamp: number;
    photos: string[];      // 图片本地路径数组
    videos: string[];      // 视频本地路径数组
    audios: string[];      // 音频本地路径数组
    text: string;          // 文本内容
    location?: Location;   // 位置信息（可选）
    mood?: string;         // 情绪标签（可选）
    aiSummary?: string;    // AI 生成的摘要（可选）
    keywords?: string[];   // AI 生成的关键词
    quote?: string;        // AI 生成的一句话金句
}

/**
 * 位置信息
 */
export interface Location {
    latitude: number;
    longitude: number;
    address?: string;      // 地址描述
}

/**
 * AI 生成结果
 */
export interface AISummaryResult {
    summary: string;       // 摘要文本
    keywords: string[];    // 关键词数组
    quote: string;         // 金句
}

/**
 * 时间轴配置
 */
export interface TimelineConfig {
    startDate?: number;
    endDate?: number;
    filterMood?: string;
}

/**
 * 导出配置
 */
export interface ExportConfig {
    includeDocx: boolean;
    includeVideo: boolean;
    includeMedia: boolean;
    studentId: string;
    studentName: string;
}

/**
 * 存储操作结果
 */
export interface StorageResult<T> {
    success: boolean;
    data?: T;
    error?: string;
}
