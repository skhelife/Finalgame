/**
 * 时间轴渲染器 - 基于 Canvas 绘制星环时间线
 */

import { MemoryItem } from '../common/types';
import { getDayStart, groupMemoriesByDay } from '../common/utils';

export interface TimelineConfig {
    centerX: number;
    centerY: number;
    radius: number;
    startAngle: number;
    particleMinSize: number;
    particleMaxSize: number;
    glowColor: string;
    backgroundColor: string;
}

export interface ParticleData {
    x: number;
    y: number;
    size: number;
    glow: number;
    timestamp: number;
    count: number;
    date: string;
}

class TimelineRenderer {
    private config: TimelineConfig;
    private particles: ParticleData[] = [];
    private animationId: number = 0;
    private isAnimating: boolean = false;

    constructor(config?: Partial<TimelineConfig>) {
        this.config = {
            centerX: 0,
            centerY: 0,
            radius: 150,
            startAngle: -Math.PI / 2, // 从12点钟方向开始
            particleMinSize: 4,
            particleMaxSize: 12,
            glowColor: '#4A90E2',
            backgroundColor: '#0A0E27',
            ...config
        };
    }

    /**
     * 更新配置
     */
    updateConfig(config: Partial<TimelineConfig>): void {
        this.config = { ...this.config, ...config };
    }

    /**
     * 准备粒子数据
     */
    prepareParticles(memories: MemoryItem[]): void {
        this.particles = [];

        // 按日期分组
        const grouped = groupMemoriesByDay(memories);
        const dates = Array.from(grouped.keys()).sort();

        if (dates.length === 0) {
            return;
        }

        // 计算每个日期的角度
        const angleStep = (Math.PI * 2) / 365; // 一年365天

        dates.forEach((dateStr, index) => {
            const memoriesOfDay = grouped.get(dateStr) || [];
            const firstMemory = memoriesOfDay[0];

            // 计算粒子在圆环上的位置
            const dayOfYear = this.getDayOfYear(firstMemory.timestamp);
            const angle = this.config.startAngle + dayOfYear * angleStep;

            const x = this.config.centerX + Math.cos(angle) * this.config.radius;
            const y = this.config.centerY + Math.sin(angle) * this.config.radius;

            // 粒子大小根据记忆数量决定
            const count = memoriesOfDay.length;
            const size = this.config.particleMinSize +
                Math.min(count, 10) * (this.config.particleMaxSize - this.config.particleMinSize) / 10;

            // 光晕强度
            const glow = 0.3 + Math.min(count, 10) * 0.07;

            this.particles.push({
                x,
                y,
                size,
                glow,
                timestamp: firstMemory.timestamp,
                count,
                date: dateStr
            });
        });

        console.info('[TimelineRenderer] Prepared', this.particles.length, 'particles');
    }

    /**
     * 获取一年中的第几天
     */
    private getDayOfYear(timestamp: number): number {
        const date = new Date(timestamp);
        const start = new Date(date.getFullYear(), 0, 0);
        const diff = date.getTime() - start.getTime();
        const oneDay = 1000 * 60 * 60 * 24;
        return Math.floor(diff / oneDay);
    }

    /**
     * 渲染到 Canvas
     */
    render(ctx: any, width: number, height: number): void {
        if (!ctx) return;

        // 清空画布
        ctx.fillStyle = this.config.backgroundColor;
        ctx.fillRect(0, 0, width, height);

        // 绘制圆环轨道
        this.drawOrbit(ctx);

        // 绘制粒子
        this.particles.forEach((particle: ParticleData) => {
            this.drawParticle(ctx, particle);
        });

        // 绘制中心点
        this.drawCenter(ctx);
    }

    /**
     * 绘制圆环轨道
     */
    private drawOrbit(ctx: any): void {
        ctx.strokeStyle = 'rgba(74, 144, 226, 0.1)';
        ctx.lineWidth = 1;
        ctx.beginPath();
        ctx.arc(this.config.centerX, this.config.centerY, this.config.radius, 0, Math.PI * 2);
        ctx.stroke();

        // 绘制内环
        ctx.strokeStyle = 'rgba(74, 144, 226, 0.05)';
        ctx.beginPath();
        ctx.arc(this.config.centerX, this.config.centerY, this.config.radius - 20, 0, Math.PI * 2);
        ctx.stroke();

        // 绘制外环
        ctx.beginPath();
        ctx.arc(this.config.centerX, this.config.centerY, this.config.radius + 20, 0, Math.PI * 2);
        ctx.stroke();
    }

    /**
     * 绘制单个粒子
     */
    private drawParticle(ctx: any, particle: ParticleData): void {
        // 绘制光晕
        const gradient = ctx.createRadialGradient(
            particle.x, particle.y, 0,
            particle.x, particle.y, particle.size * 2
        );
        gradient.addColorStop(0, `rgba(74, 144, 226, ${particle.glow})`);
        gradient.addColorStop(1, 'rgba(74, 144, 226, 0)');

        ctx.fillStyle = gradient;
        ctx.beginPath();
        ctx.arc(particle.x, particle.y, particle.size * 2, 0, Math.PI * 2);
        ctx.fill();

        // 绘制粒子核心
        ctx.fillStyle = '#FFFFFF';
        ctx.beginPath();
        ctx.arc(particle.x, particle.y, particle.size, 0, Math.PI * 2);
        ctx.fill();

        // 绘制粒子数量标记
        if (particle.count > 1) {
            ctx.fillStyle = this.config.glowColor;
            ctx.font = `${Math.max(10, particle.size)}px sans-serif`;
            ctx.textAlign = 'center';
            ctx.textBaseline = 'middle';
            ctx.fillText(String(particle.count), particle.x, particle.y);
        }
    }

    /**
     * 绘制中心点
     */
    private drawCenter(ctx: any): void {
        // 绘制中心光晕
        const gradient = ctx.createRadialGradient(
            this.config.centerX, this.config.centerY, 0,
            this.config.centerX, this.config.centerY, 30
        );
        gradient.addColorStop(0, 'rgba(74, 144, 226, 0.3)');
        gradient.addColorStop(1, 'rgba(74, 144, 226, 0)');

        ctx.fillStyle = gradient;
        ctx.beginPath();
        ctx.arc(this.config.centerX, this.config.centerY, 30, 0, Math.PI * 2);
        ctx.fill();

        // 绘制中心圆
        ctx.fillStyle = '#4A90E2';
        ctx.beginPath();
        ctx.arc(this.config.centerX, this.config.centerY, 8, 0, Math.PI * 2);
        ctx.fill();
    }

    /**
     * 启动动画
     */
    startAnimation(
        ctx: any,
        width: number,
        height: number,
        onFrame?: () => void
    ): void {
        if (this.isAnimating) return;

        this.isAnimating = true;
        let rotation = 0;

        const animate = () => {
            if (!this.isAnimating) return;

            // 保存当前变换
            ctx.save();

            // 应用旋转（缓慢旋转星环）
            ctx.translate(this.config.centerX, this.config.centerY);
            ctx.rotate(rotation);
            ctx.translate(-this.config.centerX, -this.config.centerY);

            // 渲染
            this.render(ctx, width, height);

            // 恢复变换
            ctx.restore();

            // 更新旋转角度
            rotation += 0.001;

            // 调用回调
            if (onFrame) onFrame();

            // 使用 setTimeout 模拟动画帧（HarmonyOS 不支持 requestAnimationFrame）
            this.animationId = setTimeout(animate, 16) as any; // ~60fps
        };

        animate();
    }

    /**
     * 停止动画
     */
    stopAnimation(): void {
        this.isAnimating = false;
        if (this.animationId) {
            clearTimeout(this.animationId);
            this.animationId = 0;
        }
    }

    /**
     * 点击测试 - 检测点击位置是否在某个粒子上
     */
    hitTest(x: number, y: number): ParticleData | null {
        for (const particle of this.particles) {
            const dx = x - particle.x;
            const dy = y - particle.y;
            const distance = Math.sqrt(dx * dx + dy * dy);

            if (distance <= particle.size * 2) {
                return particle;
            }
        }
        return null;
    }

    /**
     * 获取所有粒子数据
     */
    getParticles(): ParticleData[] {
        return [...this.particles];
    }

    /**
     * 清空粒子
     */
    clear(): void {
        this.particles = [];
        this.stopAnimation();
    }
}

export default TimelineRenderer;
