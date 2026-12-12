## BiliLite.Danmaku

本包来自 [ywmoyue/bililite-danmaku](https://github.com/ywmoyue/bililite-danmaku)，是把两个相互独立的弹幕库整合到同一个仓库后的产物。

**一个包同时提供两个库的 UWP 与 WinUI3 程序集**，使用方按工程的目标框架自动选取；
两个库各自保留原来的程序集名与命名空间，包只是把它们放在一起发布，原有代码不需要改。

### 包内程序集

| 库 | UWP（`uap10.0`） | WinUI3（`net8.0-windows10.0.19041.0`） |
| --- | --- | --- |
| NSDanmaku | `NSDanmaku.dll`，XAML 命名空间 `using:NSDanmaku.Controls` | `NSDanmaku.WinUI.dll`，XAML 命名空间 `using:NSDanmaku.WinUI.Controls` |
| DanmakuFrostMaster | `DanmakuFrostMaster.dll`，`namespace Atelier39` | `DanmakuFrostMaster.WinUI.dll`，`namespace Atelier39` |

### 原始仓库地址

| 库 | 原始仓库 | 原作者 | 上游授权 |
| --- | --- | --- | --- |
| NSDanmaku | https://github.com/xiaoyaocz/NSDanmaku | [xiaoyaocz](https://github.com/xiaoyaocz) | 上游未附授权文件 |
| DanmakuFrostMaster | https://github.com/cotaku/DanmakuFrostMaster | [cotaku](https://github.com/cotaku) | MIT |

### 开源许可

- [NSDanmaku](https://github.com/xiaoyaocz/NSDanmaku)
- [DanmakuFrostMaster](https://github.com/cotaku/DanmakuFrostMaster)
- [danmaku-kernel](https://github.com/Richasy/danmaku-kernel)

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
