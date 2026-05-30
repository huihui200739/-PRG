# 🎮 人生RPG — HarmonyOS NEXT 项目

> 基于 ArkUI + ArkTS + ArkData 的游戏化任务管理应用

---

## 📁 项目结构

```
app creat/
├── AppScope/
│   └── app.json5                          # 应用配置
├── entry/
│   └── src/main/
│       ├── module.json5                   # 模块配置（Ability + Extension + 权限）
│       ├── ets/
│       │   ├── entryability/
│       │   │   └── EntryAbility.ets       # 应用入口（含 Deep Link 处理）
│       │   ├── model/
│       │   │   ├── TaskModel.ets          # Task/Quest 实体 + 枚举
│       │   │   ├── AvatarModel.ets        # Avatar 数字分身实体
│       │   │   └── PetModel.ets           # Pet 宠物状态机
│       │   ├── engine/
│       │   │   ├── RuleEngine.ets         # AI打标 Layer1：Trie树+正则匹配
│       │   │   └── TagEngine.ets          # 双层打标编排器
│       │   ├── pages/
│       │   │   ├── Index.ets              # 主入口 5-Tab 导航
│       │   │   ├── HomePage.ets           # Tab1：首页（角色+属性+路线+Boss）
│       │   │   ├── QuestsPage.ets         # Tab2：任务全量管理
│       │   │   ├── QuickAddModal.ets      # Tab3：极速记录浮层
│       │   │   ├── CampPage.ets           # Tab4：宠物营地
│       │   │   ├── ProfilePage.ets        # Tab5：个人履历与成就
│       │   │   └── BossBattlePage.ets     # Boss战系统
│       │   ├── viewmodel/
│       │   │   └── GlobalState.ets        # 全局共享状态（经济系统+解锁）
│       │   ├── data/
│       │   │   └── DatabaseHelper.ets     # ArkData RelationalStore 访问层
│       │   └── widget/
│       │       ├── DeskCardFormAbility.ets # 桌面卡片后台服务
│       │       └── pages/
│       │           └── DeskCard.ets        # 2×4 桌面卡片 UI
│       └── resources/base/
│           ├── element/
│           │   └── string.json            # 字符串资源
│           └── profile/
│               ├── main_pages.json        # 页面路由配置
│               └── form_config.json       # 卡片配置
└── widget/
    └── pages/
        └── DeskCard.ets                   # Widget 卡片（引用入口）
```

## 🏗️ 技术栈

| 层级 | 技术 | 说明 |
|------|------|------|
| UI | ArkUI 声明式 | Column/Row/Stack/Flex/List/Grid |
| 语言 | ArkTS | TypeScript 超集 |
| 存储 | ArkData RelationalStore | 本地 SQLite |
| 动画 | Live2D Cubism SDK | XComponent + Native 渲染 |
| AI | 规则引擎 (Trie树) | Layer1 主力，< 5ms |
| 卡片 | FormExtensionAbility | 2×4 Service Widget |

## 🚀 核心功能

- **5 Tab 导航**：Home / Quests / QuickAdd(+) / Camp / Profile
- **AI 智能打标**：双层引擎（规则+Trie树 + 端侧模型预留）
- **Boss 战系统**：逾期/高优先级触发，番茄钟专注战斗
- **宠物状态机**：HAPPY/NORMAL/SAD/WEAK 四态联动
- **桌面卡片**：2×4 Widget 零跳转完成 + 危机Deep Link
- **渐进解锁**：Day1 基础 → Day2-3 宠物 → Day4-7 Boss/成就
- **经济系统**：XP/金币/信誉分/主题碎片闭环
- **数据安全**：本地 ArkData 原生加密 + 加密备份导出

## 📋 下一步

1. 添加图片资源（`app.media.ic_*`, `app.media.bg_*`）
2. 集成 Live2D Cubism SDK（XComponent + NAPI 桥接）
3. 实现 ArkData 数据库 CRUD 操作
4. 接入语音识别 API
5. 制作 Lottie 动效 JSON（< 20KB）
6. 实现端侧模型 Layer2

---

> 📄 文档版本：v3.0 | 📅 更新：2026-05-17
