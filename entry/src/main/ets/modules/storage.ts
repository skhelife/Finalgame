/**
 * 存储模块 - 使用内存存储
 * 简化实现，适用于演示和开发
 */

import { MemoryItem, StorageResult } from '../common/types';
import { generateId } from '../common/utils';

const STORAGE_KEY = 'chronotrace_memories';

class Storage {
    private memories: Map<string, MemoryItem> = new Map();
    private initialized: boolean = false;

    /**
     * 初始化存储
     */
    async init(): Promise<void> {
        try {
            // 使用内存存储（应用重启后数据会丢失，但适合演示）
            // 如果需要持久化，可以使用 preferences 或 RDB
            this.initialized = true;
            console.info('[Storage] Initialized successfully (in-memory mode)');
        } catch (error) {
            console.error('[Storage] Failed to init:', error);
            this.initialized = true;
        }
    }

    /**
     * 持久化数据（占位实现）
     */
    private persist(): void {
        try {
            // TODO: 使用 preferences 或其他持久化方案
            const memoriesArray = Array.from(this.memories.values());
            console.info('[Storage] Would persist', memoriesArray.length, 'memories');
        } catch (error) {
            console.error('[Storage] Failed to persist:', error);
        }
    }

    /**
     * 保存记忆项
     */
    async saveMemory(item: MemoryItem): Promise<StorageResult<string>> {
        if (!this.initialized) {
            return { success: false, error: 'Storage not initialized' };
        }

        try {
            // 如果没有 ID，生成新的
            if (!item.id) {
                item.id = generateId();
            }

            this.memories.set(item.id, item);
            this.persist();

            console.info('[Storage] Memory saved:', item.id);
            return { success: true, data: item.id };
        } catch (error) {
            console.error('[Storage] Failed to save memory:', error);
            return { success: false, error: String(error) };
        }
    }

    /**
     * 获取单个记忆项
     */
    async getMemory(id: string): Promise<StorageResult<MemoryItem>> {
        if (!this.initialized) {
            return { success: false, error: 'Storage not initialized' };
        }

        const memory = this.memories.get(id);
        if (memory) {
            return { success: true, data: memory };
        } else {
            return { success: false, error: 'Memory not found' };
        }
    }

    /**
     * 获取记忆列表
     */
    async listMemories(startTime?: number, endTime?: number): Promise<StorageResult<MemoryItem[]>> {
        if (!this.initialized) {
            return { success: false, error: 'Storage not initialized' };
        }

        try {
            let memories = Array.from(this.memories.values());

            // 应用时间过滤
            if (startTime !== undefined) {
                memories = memories.filter(m => m.timestamp >= startTime);
            }
            if (endTime !== undefined) {
                memories = memories.filter(m => m.timestamp <= endTime);
            }

            // 按时间戳降序排序
            memories.sort((a, b) => b.timestamp - a.timestamp);

            return { success: true, data: memories };
        } catch (error) {
            console.error('[Storage] Failed to list memories:', error);
            return { success: false, error: String(error) };
        }
    }

    /**
     * 删除记忆项
     */
    async deleteMemory(id: string): Promise<StorageResult<void>> {
        if (!this.initialized) {
            return { success: false, error: 'Storage not initialized' };
        }

        try {
            if (this.memories.has(id)) {
                this.memories.delete(id);
                this.persist();
                console.info('[Storage] Memory deleted:', id);
                return { success: true };
            } else {
                return { success: false, error: 'Memory not found' };
            }
        } catch (error) {
            console.error('[Storage] Failed to delete memory:', error);
            return { success: false, error: String(error) };
        }
    }

    /**
     * 更新记忆项的 AI 摘要
     */
    async updateAISummary(
        id: string,
        aiSummary: string,
        keywords?: string[],
        quote?: string
    ): Promise<StorageResult<void>> {
        if (!this.initialized) {
            return { success: false, error: 'Storage not initialized' };
        }

        const memory = this.memories.get(id);
        if (!memory) {
            return { success: false, error: 'Memory not found' };
        }

        memory.aiSummary = aiSummary;
        if (keywords) memory.keywords = keywords;
        if (quote) memory.quote = quote;

        this.memories.set(id, memory);
        this.persist();

        console.info('[Storage] AI summary updated for:', id);
        return { success: true };
    }

    /**
     * 获取所有记忆的统计信息
     */
    getStatistics(): {
        total: number;
        withPhotos: number;
        withVideos: number;
        withAudios: number;
        withLocation: number;
        withAI: number;
    } {
        const memories = Array.from(this.memories.values());
        return {
            total: memories.length,
            withPhotos: memories.filter(m => m.photos && m.photos.length > 0).length,
            withVideos: memories.filter(m => m.videos && m.videos.length > 0).length,
            withAudios: memories.filter(m => m.audios && m.audios.length > 0).length,
            withLocation: memories.filter(m => m.location !== undefined).length,
            withAI: memories.filter(m => m.aiSummary !== undefined).length
        };
    }

    /**
     * 清空所有数据（仅用于测试）
     */
    async clearAll(): Promise<StorageResult<void>> {
        try {
            this.memories.clear();
            this.persist();
            console.info('[Storage] All memories cleared');
            return { success: true };
        } catch (error) {
            console.error('[Storage] Failed to clear:', error);
            return { success: false, error: String(error) };
        }
    }

    /**
     * 导出项目数据（生成 JSON）
     */
    async exportData(): Promise<StorageResult<string>> {
        try {
            const memories = Array.from(this.memories.values());
            const data = JSON.stringify(memories, null, 2);
            console.info('[Storage] Data exported,', memories.length, 'memories');
            return { success: true, data };
        } catch (error) {
            console.error('[Storage] Failed to export:', error);
            return { success: false, error: String(error) };
        }
    }

    /**
     * 导入项目数据
     */
    async importData(data: string): Promise<StorageResult<number>> {
        try {
            const memories: MemoryItem[] = JSON.parse(data);
            let imported = 0;

            memories.forEach(item => {
                if (item.id && item.timestamp) {
                    this.memories.set(item.id, item);
                    imported++;
                }
            });

            this.persist();
            console.info('[Storage] Imported', imported, 'memories');
            return { success: true, data: imported };
        } catch (error) {
            console.error('[Storage] Failed to import:', error);
            return { success: false, error: String(error) };
        }
    }
}

// 导出单例
export default new Storage();
