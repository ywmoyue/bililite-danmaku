# danmaku-kernel

把两个第三方弹幕库整合到同一处构建与发布：**只发布一个 NuGet 包 `BiliLite.Danmaku`，包内同时包含 UWP 与 WinUI3 两套程序集**，使用方按工程的目标框架自动选取。

## 收录的库

| 库 | 上游仓库 | UWP 程序集 | WinUI3 程序集 |
| --- | --- | --- | --- |
| NSDanmaku | <https://github.com/xiaoyaocz/NSDanmaku> | `NSDanmaku.dll` | `NSDanmaku.WinUI.dll` |
| DanmakuFrostMaster | <https://github.com/cotaku/DanmakuFrostMaster> | `DanmakuFrostMaster.dll` | `DanmakuFrostMaster.WinUI.dll` |

源码保持上游原样，两个库各自保留程序集名与命名空间。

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

## 构建

需要 Visual Studio 的 UWP 工作负载、Windows SDK 10.0.19041 与 .NET 8 SDK。

```powershell
pwsh -File .\src\build.ps1   # 编译四个工程
pwsh -File .\src\pack.ps1    # 编译并打包到 packages/
```

包版本在 [`src/Directory.Build.props`](src/Directory.Build.props) 的 `PackageVersion` 中维护。

### 开源许可

- [DanmakuFrostMaster](https://github.com/cotaku/DanmakuFrostMaster)
- [NSDanmaku](https://github.com/xiaoyaocz/NSDanmaku)
- [danmaku-kernel](https://github.com/Richasy/danmaku-kernel)
