/**
 * 页面管理器
 * 使用 AppStorage 管理页面栈和导航
 */

export enum PageRoute {
    INDEX = 'Index',
    ADD_MEMORY = 'AddMemory',
    DAY_MEMORY = 'DayMemory',
    STORY_MODE = 'StoryMode',
    MAP_VIEW = 'MapView'
}

export interface PageStackItem {
    route: PageRoute;
    params?: Record<string, Object>;
}

class PageManager {
    private static instance: PageManager;
    private pageStack: PageStackItem[] = [];
    private paramsCache: Map<string, Record<string, Object>> = new Map();
    private changeCallback?: () => void;

    private constructor() {
        // 初始化首页
        this.pageStack = [{ route: PageRoute.INDEX }];
    }

    static getInstance(): PageManager {
        if (!PageManager.instance) {
            PageManager.instance = new PageManager();
        }
        return PageManager.instance;
    }

    /**
     * 设置页面变化回调
     */
    setChangeCallback(callback: () => void): void {
        this.changeCallback = callback;
    }

    /**
     * 推入新页面
     */
    push(route: PageRoute, params?: Record<string, Object>): void {
        console.info('[PageManager] Push:', route, params);

        // 保存参数
        if (params) {
            this.paramsCache.set(route, params);
        }

        // 推入页面栈
        this.pageStack.push({ route, params });

        // 通知更新
        this.notifyStackChange();
    }

    /**
     * 弹出当前页面
     */
    pop(): void {
        if (this.pageStack.length > 1) {
            const popped = this.pageStack.pop();
            console.info('[PageManager] Pop:', popped?.route);

            // 清除参数缓存
            if (popped?.route) {
                this.paramsCache.delete(popped.route);
            }

            this.notifyStackChange();
        } else {
            console.warn('[PageManager] Cannot pop: already at root');
        }
    }

    /**
     * 获取当前页面
     */
    getCurrentPage(): PageStackItem {
        return this.pageStack[this.pageStack.length - 1];
    }

    /**
     * 获取页面参数
     */
    getParams<T extends Record<string, Object>>(route: PageRoute): T | undefined {
        return this.paramsCache.get(route) as T;
    }

    /**
     * 获取页面栈深度
     */
    getStackDepth(): number {
        return this.pageStack.length;
    }

    /**
     * 通知页面栈变化
     */
    private notifyStackChange(): void {
        // 调用回调通知变化
        if (this.changeCallback) {
            this.changeCallback();
        }
    }

    /**
     * 重置到首页
     */
    reset(): void {
        this.pageStack = [{ route: PageRoute.INDEX }];
        this.paramsCache.clear();
        this.notifyStackChange();
    }
}

export default PageManager.getInstance();
