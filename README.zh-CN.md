# 专辑播放器 (Album Player)

一款基于 Flutter 的跨平台专辑式音乐播放器，提供三套微软设计风格主题：**Metro Modern UI**、**Fluent Design System** 和 **WinUI 3**。

## ✨ 功能特性

- **三套微软 UI 主题** — 在设置中自由切换，每套完整还原对应平台的导航结构和交互逻辑
  - **Metro** — Windows Phone 8 Xbox Music 风格：Pivot 横向标签页、全屏封面播放、零圆角排版
  - **Fluent** — Windows 10 Mobile Groove Music 风格：汉堡菜单、Acrylic 材质、深度阴影
  - **WinUI 3** — Windows 11 Media Player 风格：NavigationView 侧边栏、网格/列表双视图、Mica 底色
- **专辑顺序播放** — 自动读取曲目号（track number + disc number），按正确顺序播放整张专辑
- **专辑封面显示** — 从设备媒体库读取嵌入封面，专辑列表、详情页、播放页均展示真实封面
- **智能专辑合并** — 按专辑名称分组，同一专辑不同艺术家的曲目（合辑/feat.）正确归入同一专辑
- **全格式支持** — MP3、FLAC、AAC、WAV、OGG、OPUS、WMA、ALAC、APE（通过 just_audio）
- **后台播放** — 通知栏控制、锁屏媒体控件、音频焦点管理
- **搜索** — 跨曲目、艺术家、专辑实时搜索
- **响应式布局** — 自适应手机、平板、折叠屏
- **跨平台就绪** — Flutter 构建，可扩展至 iOS / Desktop

## 📋 系统要求

- Flutter SDK ≥ 3.24.0
- Dart SDK ≥ 3.5.0
- Android SDK（minSdk 24 / Android 7.0+）

## 🚀 快速开始

```bash
# 安装依赖
flutter pub get

# 连接设备后运行
flutter run

# 构建 Debug APK
flutter build apk --debug

# 构建 Release APK
flutter build apk --release

# 构建 App Bundle（Google Play）
flutter build appbundle --release
```

APK 输出路径：`build/app/outputs/flutter-apk/app-debug.apk`

### ⚠️ 编译注意事项

1. **第三方插件 `on_audio_query_android` 1.1.0** 较老，为兼容 AGP 9.x 需在其 `android/build.gradle` 中补：
   - `namespace "com.lucasjosino.on_audio_query"`
   - `compileSdkVersion 36`
   - `compileOptions { sourceCompatibility/targetCompatibility JavaVersion.VERSION_17 }`
   - `kotlinOptions { jvmTarget = '17' }`
   
   这些修改位于 pub-cache 内，不随仓库提交，换机器需重新打补丁或升级插件。

2. **Gradle 国内镜像**：建议在 `settings.gradle.kts` 的 repositories 中添加阿里云镜像：
   ```kotlin
   maven { url = uri("https://maven.aliyun.com/repository/google") }
   maven { url = uri("https://maven.aliyun.com/repository/central") }
   ```

3. **Kotlin 增量编译**：如遇 `Could not close incremental caches` 错误，在 `gradle.properties` 中添加 `kotlin.incremental=false`。

## 📁 项目结构

```
lib/
├── main.dart                              # 入口
├── app/app.dart                           # MaterialApp + 主题感知路由分发
├── core/
│   ├── audio/
│   │   ├── audio_engine.dart              # 播放控制器（just_audio）
│   │   └── metadata_parser.dart           # MediaStore 扫描 + 封面读取
│   └── models/
│       ├── album.dart                     # 专辑模型（含 sortedTracks）
│       └── track.dart                     # 曲目模型
├── features/
│   ├── library/library_screen.dart        # 通用专辑详情 + 曲目列表
│   ├── player/now_playing_screen.dart     # 通用播放界面
│   ├── search/search_screen.dart          # 搜索页
│   └── settings/settings_screen.dart      # 设置页（含主题切换器）
├── themes/
│   ├── theme_provider.dart                # 主题状态管理 + SharedPreferences 持久化
│   ├── theme_mode_enum.dart               # AppThemeMode 枚举
│   ├── metro/
│   │   ├── metro_theme.dart               # Metro 主题数据
│   │   └── screens/                       # WP8 风格专属页面
│   ├── fluent/
│   │   ├── fluent_theme.dart              # Fluent 主题数据 + AcrylicContainer
│   │   └── screens/                       # W10M 风格专属页面
│   └── winui3/
│       ├── winui3_theme.dart              # WinUI3 主题数据
│       └── screens/                       # Win11 风格专属页面
└── shared/                                # 共享组件
```

## 🎨 三套设计系统详解

### Metro Modern UI（Windows Phone 8）
- **导航**：Pivot 横向滑动标签页（专辑 / 艺术家 / 歌曲 / 播放列表）
- **播放页**：纯黑背景，专辑封面占屏幕 70%，底部扁平控制条
- **视觉**：Segoe WP Light 超大标题、零圆角、系统强调色色块、无阴影

### Fluent Design System（Windows 10 Mobile）
- **导航**：汉堡菜单 DrawerLayout，从左边缘右滑打开
- **播放页**：大封面 + 底部圆形控制按钮
- **视觉**：Acrylic 半透明材质、8px 圆角、Reveal Highlight、深度阴影

### WinUI 3（Windows 11）
- **导航**：NavigationView 左侧边栏（宽屏展开 / 窄屏折叠为底部导航栏）
- **播放页**：大封面居中 + 底部固定控制条
- **视觉**：Mica 底色、4px 圆角卡片、细边框、Segoe UI Variable 紧凑排版

## 🏗️ 架构决策

| 决策 | 理由 |
|------|------|
| Flutter 而非 React Native | Skia 自绘引擎可像素级还原三套 UI；跨平台扩展性最佳 |
| 从零构建而非 fork | GPL/AGPL 协议限制商用；现有开源播放器均为 Material Design |
| just_audio + audio_service | MIT 协议、成熟稳定、无缝播放、后台服务内置 |
| Riverpod 状态管理 | 编译安全、可测试、样板代码少 |
| minSdk 24 | 覆盖 99%+ 活跃设备；Flutter 3.38 最低要求 |
| on_audio_query | MediaStore API 扫描本地音乐，无需手动选择文件夹 |

## 📄 原创声明

本项目为**原创作品**，未 fork 或衍生自任何现有开源音乐播放器。所有代码均为本项目专门编写。

第三方依赖均采用宽松协议：
- `just_audio` — MIT
- `audio_service` / `audio_session` — MIT
- `flutter_riverpod` — MIT
- `on_audio_query` — MIT
- `shared_preferences` / `path_provider` / `path` — BSD
- `permission_handler` — MIT

## 📝 许可证

MIT License — 详见 [LICENSE](LICENSE)

## 🤖 AIGC 声明

本项目由 AI 辅助开发，代码主要通过大语言模型生成并经人工审核、调试和完善。

- **AI 模型**：Claude（Anthropic）
- **AI 贡献范围**：项目架构设计、全部 Dart/Flutter 源代码、三套 UI 主题实现、构建配置、文档编写、Bug 诊断与修复
- **人工贡献**：需求定义、UI 设计规范指定、真机测试验证、编译环境搭建与维护、最终质量把关
