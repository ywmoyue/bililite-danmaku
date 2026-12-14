## BiliLite.Danmaku

本包来自 [ywmoyue/bililite-danmaku](https://github.com/ywmoyue/bililite-danmaku)：把两个相互独立的第三方弹幕库，以及一个派生自 [Richasy/danmaku-kernel](https://github.com/Richasy/danmaku-kernel)、为 UWP + WinUI3 双平台重写的 DirectX 弹幕内核，整合到同一个仓库。

**一个包同时提供三个库的 UWP 与 WinUI3 程序集**，使用方按工程的目标框架自动选取；
前两个库各自保留原来的程序集名与命名空间，包只是把它们放在一起发布，原有代码不需要改。

### 包内程序集

| 库 | UWP（`uap10.0`） | WinUI3（`net8.0-windows10.0.19041.0`） |
| --- | --- | --- |
| NSDanmaku | `NSDanmaku.dll`，XAML 命名空间 `using:NSDanmaku.Controls` | `NSDanmaku.WinUI.dll`，XAML 命名空间 `using:NSDanmaku.WinUI.Controls` |
| DanmakuFrostMaster | `DanmakuFrostMaster.dll`，`namespace Atelier39` | `DanmakuFrostMaster.WinUI.dll`，`namespace Atelier39` |
| DanmakuDirectX | `DanmakuDirectX.dll`，`namespace DanmakuDirectX` | `DanmakuDirectX.WinUI.dll`，`namespace DanmakuDirectX` |

### 原始仓库地址

| 库 | 来源 | 作者 | 上游授权 |
| --- | --- | --- | --- |
| NSDanmaku | https://github.com/xiaoyaocz/NSDanmaku | [xiaoyaocz](https://github.com/xiaoyaocz) | 上游未附授权文件 |
| DanmakuFrostMaster | https://github.com/cotaku/DanmakuFrostMaster | [cotaku](https://github.com/cotaku) | MIT |
| DanmakuDirectX | 派生自 https://github.com/Richasy/danmaku-kernel（`src/Danmaku.Core`） | muyan（重写部分） | MIT |

`DanmakuDirectX` 沿用了上游的时间轴调度、图层与 Y 槽分配、纹理缓存思路、配置模型和模式枚举；
图形栈（Vortice → SharpDX 4.2.0）、交换链绑定、线程模型、设备丢失恢复与诊断日志由本仓库重写。
上游的 MIT 声明与逐项说明见包内 `THIRD-PARTY-NOTICES.md`。

### 开源许可

- [NSDanmaku](https://github.com/xiaoyaocz/NSDanmaku)（上游未附授权文件）
- [DanmakuFrostMaster](https://github.com/cotaku/DanmakuFrostMaster)（MIT）
- [danmaku-kernel](https://github.com/Richasy/danmaku-kernel)（MIT，`DanmakuDirectX` 派生自其 `src/Danmaku.Core`）
- [SharpDX](https://github.com/sharpdx/SharpDX)（MIT）

完整声明见包内 `THIRD-PARTY-NOTICES.md` 与 `LICENSE`。

### 用法（NSDanmaku）

```xml
<!-- UWP -->
xmlns:controls="using:NSDanmaku.Controls"
<!-- WinUI3 -->
xmlns:controls="using:NSDanmaku.WinUI.Controls"

<controls:Danmaku x:Name="danmaku" />
```

### 用法（DanmakuFrostMaster）

```xml
<!-- 两个平台都是 Win2D 的 CanvasAnimatedControl -->
<canvas:CanvasAnimatedControl x:Name="danmakuCanvas" />
```

```csharp
using Atelier39;

var master = new DanmakuFrostMaster(danmakuCanvas);
master.SetDanmakuList(BilibiliDanmakuXmlParser.GetDanmakuList(xml, null, true, out _, out _, out _));
master.UpdateTime((uint)playTime.TotalMilliseconds);
```

Win2D 由本包作为依赖带入，不需要额外引用。

### 用法（DanmakuDirectX）

DirectX 引擎：面板里只放一个 `SwapChainPanel`，D3D11 交换链 + DirectWrite 排版 + Direct2D 文字纹理，独立渲染线程 Present，同屏几千条弹幕也不会生成等量的 UIElement。

UWP 与 WinUI3 代码完全一致（命名空间都是 `DanmakuDirectX`）：

```csharp
using DanmakuDirectX;

var renderer = new DanmakuDirectXRenderer(rootGrid, DanmakuConfiguration.CreateDefault());
renderer.SetDanmakuList(items);   // IEnumerable<DanmakuItem>
renderer.UpdateTime((uint)player.Position.TotalMilliseconds);

// 也可以直接给面板：new DanmakuDirectXRenderer(mySwapChainPanel)
// 调试面板：renderer.DebugMode = true;
```

`DanmakuItem` 的字段与 B 站弹幕协议一一对应（`Mode` / `StartMs` / `TextColor` / `FontFamilyName` / 高级弹幕的 `StartX`…`RotateY` 等），可直接由解析结果填充。
SharpDX 由本包作为依赖带入，不需要额外引用。
