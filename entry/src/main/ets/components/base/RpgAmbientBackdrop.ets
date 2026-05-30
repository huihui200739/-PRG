/**
 * RpgAmbientBackdrop v5.1 — 日系轻RPG奶紫氛围底座
 *
 * Stack 三层：
 *   1. 全屏渐变：angle=180, #F7F5FF → #FFFFFF
 *   2. 城堡背景图：高度 400vp，顶部对齐
 *   3. 渐变遮罩：覆盖在图片上，从 40% 处开始隐入背景色
 */

import { Colors } from '../../common/constants/DesignTokens';

// ═══════════════════════════════════════════
// 全局毛玻璃卡片底座样式
// 用法：Column() { ... }.glassCardBase().borderRadius(28)
// ═══════════════════════════════════════════
@Styles
export function glassCardBase() {
  .backgroundColor('rgba(255, 255, 255, 0.72)')
  .backdropBlur(30)
  .shadow({
    radius: 24,
    color: 'rgba(140, 120, 255, 0.08)',
    offsetX: 0,
    offsetY: 8
  })
}

// ═══════════════════════════════════════════
// 沉浸式背景组件
// ═══════════════════════════════════════════
@Component
export struct RpgAmbientBackdrop {
  build() {
    Stack({ alignContent: Alignment.Top }) {
      // Layer 1: 全屏纯色渐变
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 180,
          colors: [
            ['#F7F5FF', 0],
            ['#FFFFFF', 1]
          ]
        })

      // Layer 2: 城堡背景图（控制在顶部）
      Image($r('app.media.bg_castle'))
        .width('100%')
        .height(400)
        .objectFit(ImageFit.Cover)

      // Layer 3: 融合遮罩 — 覆盖图片，下半部平滑过渡到背景色
      Column()
        .width('100%')
        .height(400)
        .linearGradient({
          angle: 180,
          colors: [
            ['rgba(247, 245, 255, 0)', 0.4],
            ['rgba(247, 245, 255, 1)', 1]
          ]
        })
    }
    .width('100%')
    .height('100%')
  }
}
