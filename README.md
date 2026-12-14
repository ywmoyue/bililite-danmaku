# danmaku-kernel

把两个第三方弹幕库，和一个派生自 [Richasy/danmaku-kernel](https://github.com/Richasy/danmaku-kernel)、为 UWP + WinUI3 双平台重写的 DirectX 弹幕内核，整合到同一处构建与发布：**只发布一个 NuGet 包 `BiliLite.Danmaku`，包内同时包含 UWP 与 WinUI3 两套程序集**，使用方按工程的目标框架自动选取。

## 收录的库

| 库 | 来源 | UWP 程序集 | WinUI3 程序集 |
| --- | --- | --- | --- |
| NSDanmaku | <https://github.com/xiaoyaocz/NSDanmaku> | `NSDanmaku.dll` | `NSDanmaku.WinUI.dll` |
| DanmakuFrostMaster | <https://github.com/cotaku/DanmakuFrostMaster> | `DanmakuFrostMaster.dll` | `DanmakuFrostMaster.WinUI.dll` |
| DanmakuDirectX | 派生自 <https://github.com/Richasy/danmaku-kernel>（MIT） | `DanmakuDirectX.dll` | `DanmakuDirectX.WinUI.dll` |

前两个库的源码保持上游原样，各自保留程序集名与命名空间。`DanmakuDirectX`（命名空间 `DanmakuDirectX`）派生自上游的 `src/Danmaku.Core`：时间轴调度、图层划分与 Y 槽分配、纹理缓存思路、配置模型和模式枚举沿用上游；图形栈（Vortice → SharpDX 4.2.0）、交换链绑定、线程模型（单渲染线程 + 命令队列）、设备丢失恢复与诊断日志为本仓库重写，因此同一份源码可以同时编译给 UWP 与 WinUI3。逐文件的来源标注见各文件头部注释，第三方声明汇总见 [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md)。

## 使用

```xml
<!-- UWP -->
xmlns:danmaku="using:NSDanmaku.Controls"
<!-- WinUI3 -->
xmlns:danmaku="using:NSDanmaku.WinUI.Controls"

<danmaku:Danmaku x:Name="danmaku" />
```

```csharp
using Atelier39;

var master = new DanmakuFrostMaster(canvasAnimatedControl);
master.SetDanmakuList(BilibiliDanmakuXmlParser.GetDanmakuList(xml, null, true, out _, out _, out _));
master.UpdateTime((uint)playTime.TotalMilliseconds);
```

Win2D 由包依赖带入，无需额外引用。

### DanmakuDirectX（DirectX 引擎）

和上面两个基于 XAML 控件 / Win2D 控件的实现不同，这套引擎不往可视树里塞弹幕元素：面板上只有一个 `SwapChainPanel`，它自己建 D3D11 交换链、用 DirectWrite 排版、Direct2D 把每条弹幕光栅化成纹理，再由一个独立渲染线程 `Present`。因此同屏几千条弹幕也不会产生同量级的 UIElement，不参与布局与命中测试。

UWP 与 WinUI3 的用法**完全一致**（命名空间都是 `DanmakuDirectX`，源码共用一份，只有 `SwapChainPanel` 的命名空间差异由 `WINDOWS_UWP` 宏切换）：

```csharp
using DanmakuDirectX;

// rootGrid 里会自动放入一个铺满的 SwapChainPanel（已存在则直接复用）
var renderer = new DanmakuDirectXRenderer(rootGrid, DanmakuConfiguration.CreateDefault());

renderer.SetDanmakuList(items);                       // items 为 IEnumerable<DanmakuItem>
renderer.UpdateTime((uint)player.Position.TotalMilliseconds);
renderer.AddRealtimeDanmaku(new DanmakuItem { Text = "666", Mode = DanmakuMode.Rolling });
renderer.DebugMode = true;                            // 左上角显示帧率/纹理数/弹幕数
```

也可以直接把面板交给它，方便在 XAML 里控制层级：

```csharp
var renderer = new DanmakuDirectXRenderer(MySwapChainPanel);
```

引擎能力：

- 弹幕模式：滚动、逆向滚动、顶部、底部、高级（平移 + 淡入淡出）、字幕；
- 按图层（滚动 / 逆向滚动 / 顶部 / 底部 / 高级 / 字幕各一层）独立开关与清屏；
- Y 槽位管理做防重叠，支持密度控制、滚动区域比例、字号缩放、描边、字体、透明度等配置；
- 文本纹理缓存（键 = 文本 + 颜色 + 字号 + 描边 + 字体），超过上限按 LRU 淘汰；
- 独立渲染线程 + `Present(1, vsync)` 帧步进；空闲时不排版、不绘制、不 Present；
- 设备丢失（驱动重置、远程桌面切换等）自动重建全部 DirectX 资源并重新绑定面板。

支持的依赖：`SharpDX 4.2.0`（UWP 用 `uap10.0` 资产，WinUI3 用 `netstandard1.1` 资产），已作为本包依赖带入。

## 构建

需要 Visual Studio 的 UWP 工作负载、Windows SDK 10.0.19041 与 .NET 8 SDK。

```powershell
pwsh -File .\src\build.ps1   # 编译六个工程
pwsh -File .\src\pack.ps1    # 编译并打包到 packages/
```

### 开源许可

- [DanmakuFrostMaster](https://github.com/cotaku/DanmakuFrostMaster)
- [NSDanmaku](https://github.com/xiaoyaocz/NSDanmaku)
- [danmaku-kernel](https://github.com/Richasy/danmaku-kernel)