#Requires -Version 5.0
<#
.SYNOPSIS
    清理目录：仅保留 .dra / .psm 文件，其余全部删除。

.DESCRIPTION
    默认只处理脚本所在目录的第一层文件。
    加 -Recurse 可连子目录一起处理（只删文件，不删空目录）。
    脚本自身永远不会被删除。

.PARAMETER Preview
    只列出将被删除的文件，不做任何删除。

.PARAMETER Recurse
    递归处理子目录。

.PARAMETER Force
    跳过确认，直接删除。

.EXAMPLE
    .\KeepDraPsm.ps1 -Preview
    预览将要删除的文件。

.EXAMPLE
    .\KeepDraPsm.ps1
    执行删除，删除前会要求确认一次。

.EXAMPLE
    .\KeepDraPsm.ps1 -Force
    不确认直接删除。
#>
[CmdletBinding()]
param(
    [switch]$Preview,
    [switch]$Recurse,
    [switch]$Force
)

$ErrorActionPreference = 'Stop'

# ---------- 1. 定位脚本所在目录 ----------
if ($PSScriptRoot) {
    $root = $PSScriptRoot
}
elseif ($PSCommandPath) {
    $root = Split-Path -Parent $PSCommandPath
}
else {
    $root = (Get-Location).Path
}
$root = (Resolve-Path -LiteralPath $root).Path

$selfPath = $PSCommandPath

Write-Host "工作目录 : $root" -ForegroundColor Cyan
Write-Host ("包含子目录: {0}" -f $(if ($Recurse) { '是' } else { '否（仅第一层）' })) -ForegroundColor Cyan

# ---------- 2. 收集文件 ----------
$keepExt = @('.dra', '.psm')

$files = Get-ChildItem -LiteralPath $root -File -Recurse:$Recurse -ErrorAction Stop

$keepList = @()
$delList  = @()

foreach ($f in $files) {
    # 保护脚本自身
    if ($selfPath -and ($f.FullName -eq $selfPath)) { continue }

    if ($keepExt -contains $f.Extension.ToLower()) {
        $keepList += $f
    }
    else {
        $delList += $f
    }
}

Write-Host ''
Write-Host ("保留 .dra/.psm : {0} 个" -f $keepList.Count) -ForegroundColor Green
Write-Host ("待删除         : {0} 个" -f $delList.Count) -ForegroundColor Yellow

if ($delList.Count -eq 0) {
    Write-Host '没有需要删除的文件。'
    return
}

# 按扩展名汇总
Write-Host ''
$delList |
    Group-Object { if ($_.Extension) { $_.Extension.ToLower() } else { '(无扩展名)' } } |
    Sort-Object Count -Descending |
    ForEach-Object { Write-Host ("  {0,-12} {1,5} 个" -f $_.Name, $_.Count) }

# ---------- 3. 预览 / 确认 ----------
if ($Preview) {
    Write-Host ''
    Write-Host '[预览模式] 将删除以下文件：' -ForegroundColor Yellow
    $delList | ForEach-Object { Write-Host ('  ' + $_.FullName) }
    Write-Host ''
    Write-Host '未做任何删除。去掉 -Preview 参数即可执行。' -ForegroundColor Yellow
    return
}

if (-not $Force) {
    $answer = Read-Host ("`n确认删除以上 {0} 个文件？输入 Y 继续" -f $delList.Count)
    if ($answer -notin @('Y', 'y', 'yes')) {
        Write-Host '已取消，未删除任何文件。'
        return
    }
}

# ---------- 4. 执行删除 ----------
$okCount   = 0
$failCount = 0

foreach ($f in $delList) {
    try {
        Remove-Item -LiteralPath $f.FullName -Force -ErrorAction Stop
        $okCount++
    }
    catch {
        $failCount++
        Write-Warning ('删除失败: {0} -> {1}' -f $f.FullName, $_.Exception.Message)
    }
}

Write-Host ''
Write-Host ("完成：成功 {0} 个，失败 {1} 个。" -f $okCount, $failCount) -ForegroundColor Green
