# 文化1000问 📜

> 穿越时空，探索中华文化的博大精深

一款游戏化的中华文化学习App，无网络需求，所有数据内置。让您在答题闯关的过程中，领略五千年中华文明的璀璨辉煌。

---

## 🌟 特色功能

### 🗺️ 古卷闯关
- **8大知识领域**：历史常识、文学艺术、民俗节庆、思想哲学、建筑文物、饮食文化、传统医学、书画艺术
- 按领域解锁闯关，答对题目点亮知识地图
- 循序渐进的关卡设计，从初学者到圣人的进阶之路

### 📅 每日策问
- 每天10题随机挑战，保持学习热情
- 连续答题获得额外奖励，培养学习习惯
- 知识卡片收藏，答对10题获得精美成就卡片

### 🧠 智能答题系统
- 炫酷的答题界面，流畅的动画过渡
- 实时答案解析，加深知识理解
- 错题本功能，智能记录错题，支持专项练习

### 🏆 成就等级系统
- **10级修习境界**：初学者 → 书生 → 秀才 → 举人 → 进士 → 状元 → 翰林 → 大学士 → 圣人 → 仙人
- 7个成就徽章，记录您的学习历程
- 详细的统计数据，追踪学习进度

### 📊 个人中心
- 总答题统计与正确率分析
- 连续学习天数记录
- 各知识领域进度可视化

---

## 🎨 设计理念

### 视觉风格
- **深色主题**：沉稳大气的深色背景，营造沉浸式学习体验
- **中国传统色彩**：朱砂红、琥珀金、墨绿等传统配色
- **渐变光晕效果**：霓虹灯般的流光溢彩，增添科技感
- **流畅动画**：精心设计的过渡动画，提升交互体验

### 美学元素
- 古典书卷意象
- 水墨山水画意境
- 印章篆刻风格
- 传统纹样装饰

---

## 🛠️ 技术栈

| 类别 | 技术 |
|------|------|
| 框架 | Flutter 3.38.5 |
| 语言 | Dart 3.10.4 |
| 状态管理 | Provider |
| 本地存储 | SharedPreferences |
| 动画 | flutter_animate |
| 特效 | confetti |
| 进度条 | percent_indicator |
| 内购 | in_app_purchase (iOS) |

---

## 📱 运行方式

### 前置条件
- Flutter SDK 3.38+
- Dart SDK 3.10+

### 本地运行

```bash
# 克隆项目
git clone https://github.com/your-repo/culture-1000.git
cd culture-1000/culture_1000

# 安装依赖
flutter pub get

# 运行应用
flutter run

# 指定平台运行
flutter run -d ios      # iOS
flutter run -d android  # Android
flutter run -d chrome   # Web
```

### 构建发布版本

```bash
# iOS 构建
flutter build ios

# Android 构建
flutter build apk

# Web 构建
flutter build web
```

---

## 📁 项目结构

```
lib/
├── main.dart                 # 主入口 & 启动页
├── models/                   # 数据模型
│   ├── question.dart         # 题目模型
│   ├── user_progress.dart    # 用户进度模型
│   └── purchase_product.dart # 内购产品模型
├── providers/                # 状态管理
│   └── game_provider.dart    # 游戏状态管理
├── services/                 # 服务层
│   └── purchase_service.dart # 内购服务
├── screens/                  # 页面
│   ├── home_screen.dart      # 主页（探索）
│   ├── quiz_screen.dart      # 答题页面
│   ├── cards_screen.dart     # 卡片收藏
│   ├── stats_screen.dart     # 统计页面
│   ├── wrong_questions_screen.dart  # 错题本
│   └── purchase_screen.dart  # 商店页面
├── theme/                    # 主题配置
│   └── game_theme.dart       # 游戏主题
└── data/                     # 内置数据
    ├── questions.json        # 题库数据（1150题）
    └── *.json                # 各领域数据文件
```

---

## 📚 数据概览

- **题库规模**：1150道中华文化题目
- **知识领域**：8大分类
- **难度等级**：简单、中等、困难
- **题目类型**：单选题为主

### 各领域题目分布

| 领域 | 题目数量 |
|------|----------|
| 历史常识 | 150题 |
| 文学艺术 | 150题 |
| 民俗节庆 | 140题 |
| 思想哲学 | 140题 |
| 建筑文物 | 140题 |
| 饮食文化 | 140题 |
| 传统医学 | 150题 |
| 书画艺术 | 150题 |

---

## 💳 iOS 内购配置

详见 `IN_APP_PURCHASE_SETUP.md`

需要在 App Store Connect 中配置内购项目：
- `unlock_all_categorie` - 解锁全部领域（¥18）

---

## 🤝 贡献指南

欢迎贡献代码、题目数据或提出改进建议！

### 贡献方式

1. **提交题目数据**：在 `lib/data/` 目录下添加新的题目JSON文件
2. **代码贡献**：提交 Pull Request
3. **反馈建议**：创建 Issue

### 提交规范

- 代码风格遵循 Dart 官方规范
- 提交信息使用中文描述
- 新增功能需附带测试用例

---

## 📄 许可证

MIT License

---

## 🌟 致谢

感谢所有为中华文化传承做出贡献的学者和教育工作者。

---

## 📧 联系方式

如有问题或建议，欢迎联系：
- GitHub Issues: [点击提交](https://github.com/your-repo/culture-1000/issues)

---

*传承中华文化，从这里开始* 📚✨