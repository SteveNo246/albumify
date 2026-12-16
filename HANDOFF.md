# 项目交接文档 / Handoff

> 本文档供接手的开发者或 AI 阅读。记录项目现状、编译环境、已完成的修复，以及待办与问题清单。
> 最后更新：2026-12-17

---

## 1. 项目概况

**Album Player** —— 基于 Flutter 的专辑式音乐播放器，提供三套微软设计风格主题（Metro Modern UI / Fluent Design System / WinUI 3）。

- 平台：目前仅实现了 `android/` 目录，编译目标为 Android APK
- 技术栈：Flutter 3.50.3 / Dart 3.14.3，Riverpod 状态管理，just_audio 播放，on_audio_query 读取本地媒体库
- 版本：`1.1.0+2`（versionCode 2）
- 包名：`com.albumplayer.album_player_build`
- minSdk 24 / targetSdk 36 / compileSdk 36
- 源码规模较小（15 个 Dart 文件），结构见 `README.md`

### 目录速览

```
lib/
├── main.dart, app/app.dart
├── core/audio/{audio_engine.dart, metadata_parser.dart}   # 播放控制 / 媒体扫描
├── core/models/{album.dart, track.dart}                   # 数据模型
├── features/library/library_screen.dart                   # 专辑网格 + 详情
├── features/player/now_playing_screen.dart                # 播放界面
├── features/search/search_screen.dart
├── features/settings/settings_screen.dart
└── themes/{metro,fluent,winui3}/*_theme.dart + theme_provider.dart
```

---

## 2. 编译环境与已验证的构建流程

本机为 Windows，用户明确要求 **不要往 C 盘写东西**。X/W 盘是网络映射盘（UNC），Flutter 会因路径产生 `\\?\` 前缀而启动失败，因此工具链和构建必须放在**本地盘**。

- 所有工具链位于 **`Y:\dev`（本地盘）**：
  - `Y:\dev\flutter\flutter` —— Flutter 3.50.3
  - `Y:\dev\jdk\jdk-21.0.13.1+2` —— JDK 21
  - `Y:\dev\android-sdk` —— Android SDK（platform 36 / build-tools 36 / NDK 28.2.13676358 / CMake 3.22.1）
  - `Y:\dev\gradle-home` —— Gradle 9.5.0（含阿里云镜像 init 脚本 `init.d/mirrors.gradle`，用 `beforeSettings` 钩子把镜像仓库置顶）
  - `Y:\dev\pub-cache` —— Dart 依赖缓存（镜像 `pub.flutter-io.cn`）
  - `Y:\dev\album_player` —— 本仓库工作副本
- 关键环境变量：`JAVA_HOME` / `ANDROID_HOME` / `ANDROID_SDK_ROOT` / `PUB_CACHE` / `GRADLE_USER_HOME` / `GIT_CONFIG_GLOBAL`（指向 `Y:\dev\gitconfig`，内含 `safe.directory=*`）/ `TEMP`、`TMP`（指向 `Y:\dev\tmp`）
- 构建命令：`flutter build apk --debug`，产物 `build/app/outputs/flutter-apk/app-debug.apk`

### ⚠️ 已知的编译陷阱（后来者务必先看）

1. **不要用网络映射盘（X/W）放置 SDK 或构建目录**，会出现 `\\?\ prefix is not supported` 导致 Dart VM 启动失败。用本地盘（本机是 Y）。
2. **依赖下载走国内镜像**：Gradle 用 `Y:\dev\gradle-home\init.d\mirrors.gradle`（阿里云），否则 Google/Maven 官方源在国内极慢。Gradle 发行版从腾讯云镜像下载。
3. **`android/gradle.properties` 的堆内存**：仓库原值 `-Xmx8G`。本机物理内存 32G，但曾因 `explorer.exe` 异常占用 42GB 导致系统提交内存耗尽、Gradle 反复 native OOM 崩溃。编译期临时改为 `-Xmx4G`。**按本次约定，该改动未提交到仓库**，仓库仍为 8G。若再次遇到 OOM：先检查资源管理器内存占用（必要时重启 explorer），再考虑降低 `org.gradle.jvmargs`。
4. **第三方插件 `on_audio_query_android` 1.1.0** 较老，为兼容 AGP 9 需要在其 `android/build.gradle` 补 `namespace`、`compileSdkVersion 36`、Java/Kotlin jvmTarget 17。这些修改在 `Y:\dev\pub-cache\hosted\pub.flutter-io.cn\on_audio_query_android-1.1.0\android\build.gradle`（pub 缓存内，**不随仓库提交**）。换机器需重新打这些补丁，或升级该插件。
5. `flutter analyze` 中 `test/widget_test.dart` 仍报错（模板残留，引用了不存在的 `MyApp` 等），**不影响 APK 编译**（build 不编译 test 目录）。

---

## 3. 本次已完成的修复（已提交）

为使项目能在 Flutter 3.50.3 上编译通过，修复了 9 处编译错误，涉及 5 个文件：

| 文件 | 问题 | 修复 |
|------|------|------|
| `lib/core/audio/metadata_parser.dart` | `SongModel` 新版移除 `disc`/`year` getter；`queryArtwork` 返回可空 `Uint8List?` | 改用 `s.getMap['disc_number']` / `['year']` 读原始字段；封面返回 `art ?? []` |
| `lib/features/player/now_playing_screen.dart` | `Container` 不接受 `aspectRatio` 参数 | 改为显式 `height`（与 width 相同）实现正方形封面占位 |
| `lib/themes/metro/metro_theme.dart` | `CardTheme` 类型在新版 Flutter 变更 | `CardTheme` → `CardThemeData` |
| `lib/themes/fluent/fluent_theme.dart` | 同上 | 同上 |
| `lib/themes/winui3/winui3_theme.dart` | 同上 | 同上 |

验证：`flutter analyze` 中 `lib/` 源码 0 error；`flutter build apk --debug` 成功，APK SHA-1 `d31819c008435ff9dd9af3def48cceda316fdc43`，已安装到真机并稳定运行。

---

## 4. 待办与问题清单 / Backlog & Issues

> 以下为项目负责人提出的需求与问题，按优先级和时间顺序记录，供后续开发逐项处理。

### 4.1 专辑封面显示问题 🐞

- 现状：`Album` 模型有 `coverPath` 字段但扫描时未填充（`metadata_parser.dart` 中 `albumArtPath: null`）；UI 中专辑网格卡片（`library_screen.dart` 的 `_AlbumCard`）、专辑详情页、正在播放页均使用 `Icons.album_outlined` 占位图标，**没有任何封面图**。
- 已有工具：`MusicScanner.getAlbumArt(int albumId)` 会调用 `queryArtwork`，但当前未被 UI 调用。注意 `on_audio_query` 的 `ArtworkType.AUDIO` 需要传 **songId** 而非 albumId，且返回 `Uint8List?`（原始字节），若要落盘或缓存需自行处理。
- 期望：专辑列表、详情页、播放页正确显示专辑封面；处理无封面时的占位与缓存。

### 4.2 专辑没有正确合并识别的问题 🐞

- 现状：`scanLibrary()` 以 `song.albumId` 分组。问题包括：`albumId` 为 0/null 的歌曲会被全部合并进一张「未知专辑」；不同 `albumId` 但同名（如不同来源的同一专辑、合辑、多 Disc）无法合并。
- 期望：按专辑名 + 艺术家等规则正确合并识别专辑，同名专辑不重复出现，多 Disc 曲目归入同一专辑。

### 4.3 UI 设计：要仿照设计，而不只是风格相似 🎨

- 现状：三套主题目前只是**风格上接近** Metro / Fluent / WinUI 3（配色、字体、圆角等），布局与控件细节并未逐屏还原目标设计。
- 期望：**仿照**指定设计稿，在布局结构、控件排布、交互细节上高度还原，而非仅采用相同视觉风格。
- ⚠️ **设计稿链接待项目负责人提供**。接手者应向用户索取具体的设计稿/参考图，确认要还原的目标页面后再动工。

### 4.4 专辑和音乐的信息读取功能 ✨

- 现状：仅读取了 title / artist / album / track / disc / duration / year / genre 等基础字段，且部分通过 `getMap` 读原始 media 字段（兼容性与完整性有限）。
- 期望：完善信息读取，可能包含更完整的 ID3/媒体元数据（如作曲者、歌词、比特率、采样率、专辑艺术家、封面嵌入数据等）。具体字段范围需与用户确认。

### 4.5 专辑名称自定义修改显示功能（仅软件内生效）✨

- 现状：`Album.title` 为 `final`，无修改入口，也无持久化机制。项目已依赖 `shared_preferences`。
- 期望：用户可在 App 内自定义专辑显示名称；**仅在软件内生效**（不写回音频文件元数据），通常需要本地持久化保存映射（如 albumId → 自定义名）。

### 4.6 软件包大小与性能优化 ⚡

- 现状：debug APK 约 152MB。
- 期望：减小包体积、提升运行性能。可从 release 构建、混淆/裁剪（R8/shrinkResources）、拆分 ABI、移除未用依赖、减少重建扫描开销等方向入手。具体目标值需与用户确认。

---

## 5. 其他备注

- 安装到真机时若报「应用未安装」且错误为 `INSTALL_FAILED_UPDATE_INCOMPATIBLE`，是因为设备上已有同包名但不同签名的旧版本（debug 签名是本机独有的）。先卸载旧版：`adb uninstall com.albumplayer.album_player_build`，再安装。
- 仓库为私有仓库（`https://github.com/steveno246/1`）。本次代码通过本地已配置的 git 凭据推送（GitHub MCP 连接器账号无此仓库权限）。
