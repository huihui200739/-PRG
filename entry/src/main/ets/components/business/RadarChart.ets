/**
 * 六边形雷达图 — 6轴属性可视化
 * v4.0 替换 Profile 占位符圆
 */

import { AvatarStats } from '../../model/AvatarModel';
import { AppTheme } from '../../common/constants/AppTheme';

interface AxisDef {
  key: string;
  label: string;
  angle: number;
}

interface Point2D {
  x: number;
  y: number;
}

@Component
export struct RadarChart {
  @Prop stats: AvatarStats = { int: 0, str: 0, vit: 0, soc: 0, luk: 0, foc: 0 };
  @State animProgress: number = 0;

  private readonly cx: number = 95;
  private readonly cy: number = 100;
  private readonly maxR: number = 68;

  private readonly axes: AxisDef[] = [
    { key: 'int', label: 'INT', angle: -Math.PI / 2 },
    { key: 'str', label: 'STR', angle: -Math.PI / 6 },
    { key: 'vit', label: 'VIT', angle: Math.PI / 6 },
    { key: 'soc', label: 'SOC', angle: Math.PI / 2 },
    { key: 'luk', label: 'LUK', angle: 5 * Math.PI / 6 },
    { key: 'foc', label: 'FOC', angle: 7 * Math.PI / 6 }
  ];

  aboutToAppear(): void {
    this.animProgress = 1;
  }

  private getValue(key: string): number {
    let v: number = 0;
    switch (key) {
      case 'int':
        v = this.stats.int;
        break;
      case 'str':
        v = this.stats.str;
        break;
      case 'vit':
        v = this.stats.vit;
        break;
      case 'soc':
        v = this.stats.soc;
        break;
      case 'luk':
        v = this.stats.luk;
        break;
      case 'foc':
        v = this.stats.foc;
        break;
      default:
        v = 0;
        break;
    }
    return Math.min(100, Math.max(0, v)) / 100;
  }

  private getStatValue(key: string): number {
    switch (key) {
      case 'int':
        return this.stats.int;
      case 'str':
        return this.stats.str;
      case 'vit':
        return this.stats.vit;
      case 'soc':
        return this.stats.soc;
      case 'luk':
        return this.stats.luk;
      case 'foc':
        return this.stats.foc;
      default:
        return 0;
    }
  }

  private toXY(angle: number, radius: number): Point2D {
    return {
      x: this.cx + radius * Math.cos(angle),
      y: this.cy + radius * Math.sin(angle)
    };
  }

  private gridPolygon(level: number): string {
    const scale = level / 4;
    const parts: string[] = [];
    for (let i = 0; i < this.axes.length; i++) {
      const pt: Point2D = this.toXY(this.axes[i].angle, this.maxR * scale);
      parts.push(i === 0 ? `M${pt.x} ${pt.y}` : `L${pt.x} ${pt.y}`);
    }
    return parts.join(' ') + ' Z';
  }

  private dataPolygon(): string {
    const parts: string[] = [];
    for (let i = 0; i < this.axes.length; i++) {
      const val = this.getValue(this.axes[i].key) * this.animProgress;
      const pt: Point2D = this.toXY(this.axes[i].angle, this.maxR * val);
      parts.push(i === 0 ? `M${pt.x} ${pt.y}` : `L${pt.x} ${pt.y}`);
    }
    return parts.join(' ') + ' Z';
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Shape() {
        Path()
          .commands(this.gridPolygon(1))
          .fill('#FFFFFF06')
          .stroke('#FFFFFF10')
          .strokeWidth(1)
      }
      Shape() {
        Path()
          .commands(this.gridPolygon(2))
          .fill(Color.Transparent)
          .stroke('#FFFFFF10')
          .strokeWidth(1)
      }
      Shape() {
        Path()
          .commands(this.gridPolygon(3))
          .fill(Color.Transparent)
          .stroke('#FFFFFF14')
          .strokeWidth(1)
      }

      ForEach(this.axes, (axis: AxisDef) => {
        Shape() {
          Path()
            .commands(`M${this.cx} ${this.cy} L${this.toXY(axis.angle, this.maxR).x} ${this.toXY(axis.angle, this.maxR).y}`)
            .stroke('#FFFFFF0C')
            .strokeWidth(1)
        }
      }, (axis: AxisDef) => axis.key)

      Shape() {
        Path()
          .commands(this.dataPolygon())
          .fill('#7C5AE830')
          .stroke(AppTheme.BRAND_PURPLE)
          .strokeWidth(2)
      }
      .animation({
        duration: 600,
        curve: Curve.EaseOut
      })

      ForEach(this.axes, (axis: AxisDef) => {
        Column() {
          Text(axis.label)
            .fontSize(8)
            .fontColor(AppTheme.TEXT_DIM)
          Text(`${this.getStatValue(axis.key) ?? 0}`)
            .fontSize(10)
            .fontColor(AppTheme.TEXT_PRIMARY)
            .fontWeight(FontWeight.Bold)
        }
        .alignItems(HorizontalAlign.Center)
        .position({
          x: this.toXY(axis.angle, this.maxR + 18).x - 16,
          y: this.toXY(axis.angle, this.maxR + 18).y - 12
        })
      }, (axis: AxisDef) => `label_${axis.key}`)
    }
    .width(190)
    .height(200)
  }
}
