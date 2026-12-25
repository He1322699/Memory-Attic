# 拾忆阁楼 · Memory Attic

> 《移动应用开发基础》期末大作业 · 主题一：交互式剧情探索与多分支决策系统  
> 作者：何毅（20240313105）· 物联网工程 24 物联 2

一款用 **HarmonyOS / ArkTS / ArkUI** 编写的复古像素风交互式剧情探索小游戏：在爷爷的旧阁楼里翻找旧物、打开地板暗格、探索木箱，最后主动离开阁楼时，根据探索进度触发不同结局。

---

## 项目介绍

玩家回到老家的旧阁楼帮爷爷整理杂物，却总觉得爷爷在藏什么东西。你可以在阁楼、窗外、相框、暗格、木箱五个场景里自由探索：翻四层书架，打开旧木箱，拖动钥匙撬开地板暗格，钻进暗格里找到木箱，发现铁皮青蛙和一台旧录音机。

完成探索后，**只有玩家主动点「离开阁楼」才会结算结局**：

| 结局 | 触发条件（离开阁楼时） |
|---|---|
| 隐藏真结局 · 爷爷的录音 | 听过录音机里的录音 |
| 普通回忆结局 · 窗台上的纸条 | 打开过地板暗格，但没有听完录音 |
| 离开结局 · 下次再来 | 没打开地板暗格就离开 |

主要特点：

- **多场景自由探索**：5 个场景、26 个可交互热点，底部常驻「上一层 / 下一层」导航，未探索的热点右上角有小黄点提示，顶部实时显示探索度（n/26）。
- **有条件的交互**：暗格不能点按钮打开——拿到钥匙后需要**把钥匙拖拽到地板暗格上**才能打开；录音机要先拿到铁皮青蛙才能播放录音。
- **道具放大查看**：点击道具栏——拍立得可以看到照片原图，铁皮青蛙会一蹦一蹦地跳，钥匙可以查看细节。
- **数据持久化**：使用 Preferences 保存进度，关闭并重启应用后道具、当前场景、探索度、回忆图鉴都能恢复。
- **原创像素素材**：13 张像素图全部由 Python + Pillow 自绘生成（分辨率 1080×1440 / 1080×810 / 1080×1920）。

---

## 功能说明

### 页面与导航

| 页面 | 说明 |
|---|---|
| 主菜单 | 开始整理（新游戏）/ 继续上次 / 回忆图鉴（n/3）/ 关于 |
| 游戏页 | 道具栏、提示条、场景区（热点 + 拖拽钥匙）、对话框、上一层 / 下一层、离开阁楼 |
| 结局页 | 结局插画 + 标题 + 正文；「再整理一次」「回到主菜单」 |
| 回忆图鉴 | 三个结局的解锁状态与达成条件 |

### 场景与热点

```
阁楼 attic（最上层）
 ├─ 窗外 window_view（点窗户进入，上一层回阁楼）
 ├─ 相框 frame_view（点相框进入，上一层回阁楼）
 └─ 暗格 hatch（拖钥匙打开 / 暗格已开后点暗格或点「下一层」进入）
       └─ 木箱 box_view（点木箱 / 点「下一层」进入，上一层回暗格）
```

| 场景 | 交互点 |
|---|---|
| 阁楼（10） | 旧木箱、缝纫机、书架第一层、第二层、第三层、第四层、地板暗格、墙上相框、窗户、屋顶横梁 |
| 窗外（5） | 老槐树、太阳、屋顶、竹椅、小路 |
| 相框（3） | 旧照片、相框一角、相框下沿 |
| 暗格（4） | 木箱、墙上刻痕、旧手电筒、蛛网 |
| 木箱（4） | 铁皮青蛙、录音机、纸条、盒盖内侧 |

其中：旧木箱 → 生锈的小钥匙；书架第三层 → 泛黄的拍立得；暗格木箱 → 铁皮青蛙；暗格里的录音机 → 听完录音后离开可触发真结局。

### 操作说明

1. **点击**场景里的可交互物件（未探索的右上角有黄色小圆点），对话框会给出反馈。
2. 拿到钥匙后，阁楼场景右上角会出现**可拖拽的钥匙块**，按住拖到地板暗格上松手即可打开暗格；拖偏会弹回原位。
3. 用底部 **▲ 上一层 / ▼ 下一层** 切换场景（走不通的按钮会置灰）。
4. 点击顶部**道具栏**里已获得的道具可放大查看。
5. 在阁楼点 **离开阁楼** 才会结算结局；点录音机只会播放录音，不会中途退出。
6. 读档：杀进程重新打开应用后点 **继续上次**，会回到上次所在场景，进度全部保留。

---

## 运行截图

| | |
|---|---|
| **主菜单**<br>![](docs/screenshots/01_主菜单.jpeg) | **阁楼全景**<br>![](docs/screenshots/02_阁楼全景.jpeg) |
| **拿到钥匙（右上角出现可拖拽钥匙）**<br>![](docs/screenshots/03_拿到钥匙.jpeg) | **窗外近景**<br>![](docs/screenshots/04_窗外近景.jpeg) |
| **相框近景**<br>![](docs/screenshots/05_相框近景.jpeg) | **暗格**<br>![](docs/screenshots/06_暗格.jpeg) |
| **木箱**<br>![](docs/screenshots/07_木箱.jpeg) | **拿到铁皮青蛙**<br>![](docs/screenshots/08_木箱_拿到铁皮青蛙.jpeg) |
| **道具放大：铁皮青蛙**<br>![](docs/screenshots/09_道具放大_铁皮青蛙.jpeg) | **录音机播放（不中途退出）**<br>![](docs/screenshots/10_录音机播放.jpeg) |
| **隐藏真结局**<br>![](docs/screenshots/11_隐藏真结局.jpeg) | **回忆图鉴（3/3）**<br>![](docs/screenshots/12_回忆图鉴.jpeg) |

---

## 开发环境

| 项 | 版本 / 说明 |
|---|---|
| 操作系统 | Windows 11 |
| 开发工具 | DevEco Studio 5.0.13.240 |
| SDK | HarmonyOS 5.0.5（API 17，随 DevEco 内置）；工程声明 `compatibleSdkVersion: 5.0.0(12)` |
| 语言 / 框架 | ArkTS + ArkUI（Stage 模型） |
| 持久化 | `@kit.ArkData` 的 Preferences（store：`attic_save`） |
| 单元测试 | `@ohos/hypium` 1.0.21（devDependencies） |
| 运行设备 | DevEco 自带 Huawei_Phone 模拟器（HarmonyOS 5.0.5，x86） |

---

## 运行方式

**用 DevEco Studio 运行（推荐）**

1. 克隆仓库：
   ```bash
   git clone https://github.com/He1322699/Memory-Attic.git
   ```
2. 打开 **DevEco Studio** → `File` → `Open`，选择仓库根目录 `Memory-Attic`，等待工程同步（Sync）完成（首次会自动通过 ohpm 安装依赖）。
3. 启动模拟器：菜单 `工具` → `设备管理器` → 选择 Phone 类型的本地模拟器 → 点 ▶ 启动；也可以连接 HarmonyOS 真机。
4. 在工具栏选择 `entry` 模块和目标设备，点击 **Run** 运行；应用会安装并启动。
5. 不需要联网，也不需要在应用内登录。

**命令行构建（可选）**

```bash
# 需要先设置 DEVECO_SDK_HOME 指向 DevEco Studio 的 sdk 目录
hvigorw assembleHap --mode module -p product=default -p module=entry@default -p buildMode=debug
```

产物在 `entry/build/default/outputs/default/entry-default-unsigned.hap`，可用 `hdc install` 安装到模拟器。

**运行单元测试**

```bash
hvigorw test --mode module -p module=entry@default -p product=default -p buildMode=debug
```

或在 DevEco Studio 里右键 `entry/src/test/StoryEngine.test.ets` 运行。StoryEngine 的 21 条用例覆盖正常路径、边界条件、异常输入、探索度与持久化，全部通过。

---

## 运行录屏

[▶ 点击查看运行录屏（约 22 秒，docs/demo.mp4）](docs/demo.mp4)

录屏内容：主菜单 → 开始整理 → 拿钥匙 → 拖钥匙开暗格 → 暗格 → 木箱 → 拿铁皮青蛙 → 道具放大（铁皮青蛙跳动）→ 录音机播放 → 上一层回阁楼 → 离开阁楼 → 真结局 → 回到主菜单 → 回忆图鉴。

---

## 项目结构

```
Memory-Attic/
├── README.md                      项目说明（本文件）
├── 软件需求说明书.md                需求设计文档（开发前完成，随仓库提交）
├── docs/
│   ├── demo.mp4                   运行录屏
│   └── screenshots/               运行截图（12 张）
├── AppScope/                      应用级资源与配置（应用名、图标、包名）
├── entry/
│   ├── src/main/ets/
│   │   ├── entryability/EntryAbility.ets    启动：初始化 Preferences、读档、加载首页
│   │   ├── model/GameTypes.ets              数据模型（GameState、Hotspot、SceneDef 等）
│   │   ├── model/StoryData.ets              场景 / 热点 / 结局 / 道具配置（数据驱动）
│   │   ├── common/StoryEngine.ets           剧情逻辑引擎（纯逻辑）
│   │   ├── common/PreferenceUtil.ets        Preferences 持久化单例
│   │   ├── components/PixelButton.ets       自定义组件：像素按钮
│   │   ├── components/ItemBar.ets           自定义组件：道具栏（ItemSlot）
│   │   ├── components/DialogueBox.ets       自定义组件：对话框
│   │   ├── pages/Index.ets                  主菜单
│   │   ├── pages/GamePage.ets               游戏页（场景 / 热点 / 拖拽 / 道具放大）
│   │   ├── pages/EndingPage.ets             结局页
│   │   └── pages/GalleryPage.ets            回忆图鉴
│   ├── src/main/resources/base/media/       13 张像素素材
│   └── src/test/StoryEngine.test.ets        单元测试（21 条）
├── build-profile.json5 / hvigorfile.ts / oh-package.json5 / hvigor/
└── .gitignore
```

### 架构与实现要点

- **分层架构**：表现层（pages + components）→ 业务逻辑层（StoryEngine，纯逻辑、可单测）→ 数据层（StoryData 配置驱动）→ 持久化层（PreferenceUtil 封装 Preferences）。
- **数据驱动**：新增场景、热点或结局只需要改 `StoryData.ets`，页面按配置渲染热点（百分比归一化坐标，适配不同屏幕）。
- **拖拽开暗格**：`PanGesture` 拖动钥匙，松手时判断钥匙中心是否落在暗格热点矩形内；命中则调用 `StoryEngine.openHatchByKey`。
- **持久化**：`GameState` 完整序列化为 JSON 存入 Preferences（`attic_save` / `game_state`），写入后 `flush()` 落盘；启动时先读档再加载首页；JSON 解析失败自动回退默认状态，不崩溃。
- **状态管理**：`@State`、`@Prop`、`@StorageLink`、`AppStorage` 组合使用。
- **素材**：13 张像素图由 Python + Pillow 低分辨率绘制后最近邻放大生成（源脚本在个人工作目录，未随仓库提交）。

更详细的需求、架构、接口与数据结构说明见 [软件需求说明书](软件需求说明书.md)。

---

## 作者

- 何毅
- 学号：20240313105
- 专业班级：物联网工程 · 24 物联 2
- GitHub：[@He1322699](https://github.com/He1322699)
