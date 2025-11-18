/**
 * 路由工具类
 * 简单实现 - 使用页面导航
 */

export class RouterUtil {
    private static params: Record<string, Object> = {};

    /**
     * 跳转到指定页面
     */
    static async push(url: string, params?: Record<string, Object>): Promise<void> {
        if (params) {
            this.params = params;
        }
        console.info('[RouterUtil] Navigate to:', url, params);
        // 注意：实际路由需要在页面组件中使用 Navigation 组件实现
        // 这里仅做参数存储，实际跳转由页面组件处理
    }

    /**
     * 返回上一页
     */
    static back(): void {
        console.info('[RouterUtil] Navigate back');
    }

    /**
     * 获取路由参数
     */
    static getParams<T extends Record<string, Object>>(): T {
        return this.params as T;
    }

    /**
     * 清除参数
     */
    static clearParams(): void {
        this.params = {};
    }
}

export default RouterUtil;
