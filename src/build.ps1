<#
.SYNOPSIS
    编译整合后的四个工程（两个库 × UWP/WinUI3 两套程序集）。

.DESCRIPTION
    UWP 工程必须用 Visual Studio 的 MSBuild 编译（需要 WindowsXaml 目标与 Windows SDK），
    WinUI3 工程用 dotnet build 即可。
    NSDanmaku 的 UWP 侧会编译 AnyCPU + x86/x64/ARM/ARM64 五份，因为 nuspec 里按架构分发
    （ref/uap10.0 + runtimes/win10-<arch>/lib/uap10.0）。

.PARAMETER Configuration
    编译配置，默认 Release。

.PARAMETER SkipRestore
    跳过 NuGet 还原。

.EXAMPLE
    pwsh -File .\build.ps1
#>
[CmdletBinding()]
param(
    [string]$Configuration = 'Release',
    [switch]$SkipRestore
)

$ErrorActionPreference = 'Stop'
$srcDir = Split-Path -Parent $MyInvocation.MyCommand.Path

function Get-MSBuildPath {
    $vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
    if (Test-Path $vswhere) {
        $found = & $vswhere -latest -products * -requires Microsoft.Component.MSBuild -find 'MSBuild\**\Bin\MSBuild.exe' 2>$null
        if ($found) { return @($found)[0] }
    }
    foreach ($candidate in @(
            (Join-Path $env:ProgramFiles 'Microsoft Visual Studio\2022\*\MSBuild\Current\Bin\MSBuild.exe'),
            (Join-Path $env:ProgramFiles 'Microsoft Visual Studio\18\*\MSBuild\Current\Bin\MSBuild.exe'))) {
        $hit = Get-ChildItem $candidate -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($hit) { return $hit.FullName }
    }
    throw '未找到 MSBuild.exe，请安装 Visual Studio（含 UWP 工作负载）。'
}

function Invoke-MSBuild {
    param([string]$Project, [string]$Platform)

    $msbuild = Get-MSBuildPath
    $arguments = @($Project, '/nologo', '/v:m', "/p:Configuration=$Configuration", "/p:Platform=$Platform")
    if (-not $SkipRestore) { $arguments += '/restore' }

    Write-Host "[msbuild] $(Split-Path -Leaf $Project) / $Configuration / $Platform" -ForegroundColor Cyan
    & $msbuild @arguments
    if ($LASTEXITCODE -ne 0) { throw "编译失败：$Project ($Platform)" }
}

# ---------- DanmakuFrostMaster ----------
# UWP：AnyCPU 库，nuspec 直接放 lib/uap10.0
Invoke-MSBuild -Project (Join-Path $srcDir 'DanmakuFrostMaster\DanmakuFrostMaster.csproj') -Platform 'AnyCPU'
# WinUI3（也用 MSBuild：含 XAML 的 WinUI 工程用 dotnet build 时，WindowsAppSDK 的 PRI 任务可能因找不到
# Microsoft.Build.Packaging.Pri.Tasks.dll 而报 MSB4062，统一走 VS 的 MSBuild 本地与 CI 行为一致）
Invoke-MSBuild -Project (Join-Path $srcDir 'DanmakuFrostMaster.WinUI\DanmakuFrostMaster.WinUI.csproj') -Platform 'AnyCPU'

# ---------- NSDanmaku ----------
# UWP：AnyCPU 库即可通吃各架构（Release|AnyCPU 会额外产出 XAML 布局目录：NSDanmaku.xr.xml 与 Controls/*.xaml），
# 打包装的是这一份，不再按架构出多份。
Invoke-MSBuild -Project (Join-Path $srcDir 'NSDanmaku\NSDanmaku.csproj') -Platform 'AnyCPU'
# WinUI3
Invoke-MSBuild -Project (Join-Path $srcDir 'NSDanmaku.WinUI\NSDanmaku.WinUI.csproj') -Platform 'AnyCPU'

# ---------- DanmakuDirectX（派生自 Richasy/danmaku-kernel，两个平台共用一份源码） ----------
# UWP
Invoke-MSBuild -Project (Join-Path $srcDir 'DanmakuDirectX\DanmakuDirectX.csproj') -Platform 'AnyCPU'
# WinUI3
Invoke-MSBuild -Project (Join-Path $srcDir 'DanmakuDirectX.WinUI\DanmakuDirectX.WinUI.csproj') -Platform 'AnyCPU'

Write-Host '全部工程编译完成。' -ForegroundColor Green
