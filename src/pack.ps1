<#
.SYNOPSIS
    打包：产出一个「同时支持 UWP 与 WinUI3」的 nupkg（BiliLite.Danmaku）到仓库根部 packages 目录。

.DESCRIPTION
    1. 编译四个工程（可用 -NoBuild 跳过）；
    2. 用 src/packaging/BiliLite.Danmaku.nuspec 打包（dotnet pack 只作为 nuspec 的执行壳）。

.PARAMETER NoBuild
    跳过编译，直接用现有 bin 产物打包。

.PARAMETER Configuration
    编译配置，默认 Release。

.PARAMETER PackageVersion
    指定包版本，覆盖 Directory.Build.props 里的 PackageVersion（CI 用 tag 名传入）。

.EXAMPLE
    pwsh -File .\pack.ps1

.EXAMPLE
    pwsh -File .\pack.ps1 -NoBuild -PackageVersion 0.1.0
#>
[CmdletBinding()]
param(
    [switch]$NoBuild,
    [string]$Configuration = 'Release',
    [string]$PackageVersion
)

$ErrorActionPreference = 'Stop'
$srcDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$repoRoot = Split-Path -Parent $srcDir
$outputDir = Join-Path $repoRoot 'packages'

if (-not $NoBuild) {
    & (Join-Path $srcDir 'build.ps1') -Configuration $Configuration
}

$props = [xml](Get-Content (Join-Path $srcDir 'Directory.Build.props'))
if (-not $PackageVersion) {
    $PackageVersion = $props.Project.PropertyGroup.PackageVersion
}
$nsAssemblyVersion = $props.Project.PropertyGroup.NSDanmakuAssemblyVersion
$frostAssemblyVersion = $props.Project.PropertyGroup.DanmakuFrostMasterAssemblyVersion
$directxAssemblyVersion = $props.Project.PropertyGroup.DanmakuDirectXAssemblyVersion
Write-Host "包 BiliLite.Danmaku = $PackageVersion（程序集：NSDanmaku $nsAssemblyVersion / DanmakuFrostMaster $frostAssemblyVersion / DanmakuDirectX $directxAssemblyVersion）" -ForegroundColor Cyan

$required = @(
    'NSDanmaku/bin/Release/NSDanmaku.dll',
    'NSDanmaku/bin/Release/NSDanmaku.pri',
    'NSDanmaku/bin/Release/NSDanmaku/NSDanmaku.xr.xml',
    'NSDanmaku/bin/Release/NSDanmaku/Controls/Danmaku.xaml',
    'NSDanmaku.WinUI/bin/Release/net8.0-windows10.0.19041.0/NSDanmaku.WinUI.dll',
    'NSDanmaku.WinUI/bin/Release/net8.0-windows10.0.19041.0/NSDanmaku.WinUI.pri',
    'DanmakuFrostMaster/bin/Release/DanmakuFrostMaster.dll',
    'DanmakuFrostMaster.WinUI/bin/Release/net8.0-windows10.0.19041.0/DanmakuFrostMaster.WinUI.dll',
    'DanmakuFrostMaster.WinUI/bin/Release/net8.0-windows10.0.19041.0/DanmakuFrostMaster.WinUI.pri',
    'DanmakuDirectX/bin/Release/DanmakuDirectX.dll',
    'DanmakuDirectX.WinUI/bin/Release/net8.0-windows10.0.19041.0/DanmakuDirectX.WinUI.dll'
)
$missing = $required | Where-Object { -not (Test-Path (Join-Path $srcDir $_)) }
if ($missing) {
    throw "缺少编译产物（请先执行 .\build.ps1）：`n  $($missing -join "`n  ")"
}

$project = Join-Path $srcDir 'packaging\BiliLite.Danmaku.pack.csproj'
Write-Host '[pack] BiliLite.Danmaku' -ForegroundColor Cyan
dotnet pack $project -c $Configuration --nologo "-p:PackageVersion=$PackageVersion"
if ($LASTEXITCODE -ne 0) { throw "打包失败：$project" }

Write-Host ''
Get-ChildItem $outputDir -Filter *.nupkg | ForEach-Object { Write-Host "  $($_.FullName)  ($([math]::Round($_.Length / 1KB, 1)) KB)" }
Write-Host '打包完成。' -ForegroundColor Green
