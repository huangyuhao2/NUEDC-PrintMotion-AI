# NUEDC PrintMotion AI — 面向全国大学生电子设计竞赛的 SolidWorks AI 3D 打印运动机构插件

[![SolidWorks](https://img.shields.io/badge/SolidWorks-2020--2026%20(x64)-E11D48?style=flat-square)](https://www.solidworks.com/)
[![Platform](https://img.shields.io/badge/Windows-64--bit-2563EB?style=flat-square)](#一键安装下载后仅需一条命令)
[![Release](https://img.shields.io/badge/Release-v1.0.0-10B981?style=flat-square)](https://github.com/huangyuhao2/NUEDC-PrintMotion-AI/releases/latest)
[![License](https://img.shields.io/badge/License-Freeware%20(Non--Commercial)-6366F1?style=flat-square)](LICENSE)

> **4 天 3 夜电赛机械结构痛点终结者**：在 SolidWorks 右侧任务窗格中直接拖入赛题 PDF / Word（自动识别文字与内嵌机构示意图）或输入一句中文需求，AI 自动完成 **DfAM 免支撑拆件建模 → 24 帧全行程碰撞与防粘死间隙校验 → PID 线性度与分辨率分析 → 自动修复 → SolidWorks 原生分件装配 + 自动施加 Mate + Parasolid 0 干涉终验 → 单盘 3MF 一键切片打印**。

![NUEDC PrintMotion AI SolidWorks 实操演示](docs/images/demo_hero.png)

> 🎬 **1 分钟 B 站实操演示视频**：*发布后将在此补充 Bilibili 视频链接*

---

## 一键下载与安装（免费使用，免装 Visual Studio）

> ⚠️ **说明**：本项目采用**免费闭源分发（Freeware）**模式，公开仓库提供安装脚本与使用文档，预编译插件二进制与本地计算引擎请从右侧 **Releases** 页面下载安装包（绿色免装 Visual Studio，支持全国电赛与个人学习免费使用）。

### 方式：下载 GitHub Release 绿色安装包（推荐）

1. 前往本仓库右侧 [**Releases**](https://github.com/huangyuhao2/NUEDC-PrintMotion-AI/releases/latest) 下载 `NUEDC-PrintMotion-AI-v1.0.0-win64.zip`。
2. 解压到任意**常驻目录**（建议路径简短，避免放到临时下载文件夹或事后移动目录）。
3. 在解压目录右键 `install.bat` 选择 **「以管理员身份运行」**，或在 PowerShell 中运行：

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

> - 脚本会自动检测本机 SolidWorks (2020–2026 x64)、自动安装 `uv` + Python 3.12 独立虚拟环境（默认开启清华 PyPI 镜像加速，加 `-OfficialPyPI` 可切回官方源）并注册 SolidWorks 64 位原生插件。
> - 若没有管理员权限也可直接运行，脚本会自动降级注册到当前用户 `HKCU`。

### 卸载

```powershell
powershell -ExecutionPolicy Bypass -File .\uninstall.ps1
```

---

## 核心特色（专攻电赛 96 小时极速迭代）

- **📄 赛题文档 + 附图多模态直读**：支持直接将 `.pdf` / `.docx` / `.md` / `.png` / `.jpg` / `.step` 拖入任务窗格，自动提取关键指标参数与示意图交给视觉大模型理解。
- **🔧 内置电赛真实 3D 标准件与原厂 2D 工程图库**：
  - **轮趣科技 (WHEELTEC)**：MG513/520 霍尔/光电编码电机、JGB37-520、L 型 520 编码电机、65mm / 85mm 橡胶轮胎、多款小车底板与静音万向轮/牛眼滚珠轮。
  - **亚博智能 (Yahboom) & 开源视觉**：CanMV-K230、四路电机驱动板、巡线模块、OpenMV H7。
  - **电赛通用驱动与结构件**：张大头 Emm42 步进电机、28BYJ-48、SG90/MG996R/DS3218 舵机、608ZZ 轴承、M3 六角铜柱、4 分 PPR 半剖水管等。
- **🔩 全机械紧固 DfAM 免支撑规范**：所有承力件、电机支架与传动关节优先使用标准 M2/M3 螺丝螺母与顶丝连接，彻底告别热熔胶/502，同时自动规避悬垂与薄壁，一次打印成功率拉满。
- **📐 运动控制耦合深度体检（不止画外壳）**：
  - 全行程 24 帧三维碰撞检测（`python-fcl` + B-Rep 精确距离查询），确保 **0 干涉** 与 **0.35 mm 防粘死活动间隙**。
  - 自动输出 **PID 线性度 ($R^2$)**、步进/舵机分辨率（`°/步` 或 `mm/步`）、机械齿隙死区与电赛占地尺寸包络。
- **🎛️ 免大模型秒级数值微调 + 多轮源码记忆**：
  - **只改尺寸**：在「秒级尺寸微调」面板改行程/齿数/间隙，**3 秒本地重算校验，零 API Token 消耗**。
  - **改结构**：保留多轮对话与历史版本快照，随时自然语言增量修改，不满意可 **⏪ 一键回退上一版**。
- **📦 SolidWorks 一键原生装配 + 所见即所得 3MF 排盘**：
  - **一键导入 SW**：自动转换 `.SLDPRT`、对齐世界坐标、自动施加同轴心/距离/齿轮齿条 Mate，并调用 SolidWorks 原生 Parasolid 干涉检查终验。
  - **一键导出 3MF**：自动跳过外购参考件（`_Ref` 电机/轮胎/传感器），将所有打印件按最佳免支撑贴底面自动排盘生成 `.3mf` + `.stl` + 完整五金 `BOM.md`，拖进 Bambu Studio / OrcaSlicer / Cura 直接开打。
- **🤖 全面支持主流大模型 API**：支持 **Gemini**、**DeepSeek**、**OpenAI (GPT)**、**Claude**、**通义千问 (Qwen)**、**智谱 GLM**、**Kimi**、**OpenRouter / 各类中转站 / 本地 Ollama**，支持一键拉取服务端模型列表与连通性测试。

---

## 实战案例展示：2026 电赛滚球平衡车（线性 PID 版）

使用本插件生成的一体化车载滚球平衡机构（24 个装配零件，含 12 个 3D 打印结构件 + 12 个原厂标准参考件）：
- **传动方案**：张大头 42 闭环步进电机 → 16 齿渐开线主动齿轮 → 23 齿 108mm 加长齿条（144mm 双桥闭合防晃导轨）→ 4 分 PPR 半管 `±35mm` / `17.76°` 线性倾转 + K230 视觉模块随管同步俯视。
- **自动体检结果**：全行程 24 帧 156 对零件 **0 干涉** · 防粘死间隙 `0.35 mm` · PID 线性度 **$R^2 = 1.0000$**（最大非线性偏差仅 `0.16%`）· 分辨率 `0.0060 °/步` · 预估 PLA 耗材 `150.7 g`。

![滚球平衡车四视图装配体检](docs/images/demo_rolling_ball_4view.png)

---

## 5 分钟快速上手

1. 打开 **SolidWorks**（2020–2026 x64），点击右侧任务窗格中的 **PrintMotion AI** 图标（首次点击会自动拉起本地引擎 `127.0.0.1:18765`）。
2. 点击顶部 **「🔑 API设置」**，选择你的大模型服务商并填入 **API Base URL** 与 **API Key**，点击测试通过后保存。
3. 输入机构需求、点击底部电赛快捷预设，或直接把赛题 PDF / Word / 示意图拖入任务窗格。
4. 点击 **「1. AI 解析运动需求」** → 核对分件方案 → 点击 **「▶ 确认生成 B-Rep 并全行程校验」**。
5. 校验全部绿勾通过后，点击 **「📦 一键导入 SolidWorks 装配体」**，确认无误后点击 **「🖨 导出桌面 3MF」** 即可切片打印！

更多电赛实战技巧请参阅 [电赛 96 小时极速 3D 打印实战指南](docs/NUEDC_QUICKSTART.md)。

---

## 常见问题 (FAQ)

<details>
<summary><b>1. 打开 SolidWorks 后在右侧没看到 PrintMotion AI 图标？</b></summary>

- 请在 SolidWorks 顶部菜单打开 **「工具 → 插件」**，找到 **NUEDC PrintMotion AI** 并勾选左右两个复选框（当前加载 + 启动时加载）。
- 若列表中没有，请关闭 SolidWorks 后，在解压目录右键 `install.bat` 选择 **「以管理员身份运行」** 重新注册。
</details>

<details>
<summary><b>2. 插件需要自备大模型 API Key 吗？支持哪些平台？</b></summary>

- 是的，插件纯本地运行、不收集任何数据，API Key 仅保存在你本机。你可以自由填写 DeepSeek、Gemini、OpenAI、通义千问、智谱 GLM 或任意 OpenAI 兼容中转站与本地 Ollama。
</details>

<details>
<summary><b>3. 安装完成后可以移动或删除解压文件夹吗？</b></summary>

- 请勿移动解压文件夹（SolidWorks COM 插件路径绑定到该目录）。如需更换目录，请先运行 `uninstall.ps1`，移动目录后再重新运行 `install.ps1`。
</details>

---

## 许可与反馈

- 本软件以 **闭源免费软件（Freeware）** 形式发布，免费供个人学习、高校科研与电赛等非商业竞赛使用，详情请参阅 [LICENSE](LICENSE)。
- 遇到安装问题或有新电赛标准件/功能需求，欢迎在本仓库提交 [**Issue**](https://github.com/huangyuhao2/NUEDC-PrintMotion-AI/issues)！
