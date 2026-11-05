@echo off
REM ============================================================
REM  Cadence PCBFootprint 目录 - 日志文件清理脚本
REM  功能：删除指定目录下所有 .log / .jrl / .log,1 等日志文件
REM  使用方法：双击运行，或在 CMD 中执行
REM ============================================================

set TARGET_DIR=C:\Users\Liyh1\Desktop\Cadence_Prj_Github\My_Lib\PCB\PCBFootprint

echo.
echo ============================================================
echo    Cadence 日志文件清理工具
echo ============================================================
echo.
echo 目标目录：%TARGET_DIR%
echo.

REM 检查目录是否存在
if not exist "%TARGET_DIR%" (
    echo [错误] 目录不存在：%TARGET_DIR%
    echo 请修改脚本中的 TARGET_DIR 路径为你实际的封装库目录。
    echo.
    pause
    exit /b 1
)

REM 显示清理前的文件统计
echo --- 清理前 ---
dir /b "%TARGET_DIR%\*.log" 2>nul | find /c /v "" >nul && (
    echo 找到以下日志文件：
    dir /b "%TARGET_DIR%\*.log" 2>nul
    echo.
) || (
    echo 未发现 .log 文件。
    echo.
)

dir /b "%TARGET_DIR%\*.jrl" 2>nul | find /c /v "" >nul && (
    echo 找到以下 JRL 文件：
    dir /b "%TARGET_DIR%\*.jrl" 2>nul
    echo.
) || (
    echo 未发现 .jrl 文件。
    echo.
)

REM 查找 .log,1 这类带逗号后缀的日志文件
dir /b "%TARGET_DIR%\*.log,*" 2>nul | find /c /v "" >nul && (
    echo 找到以下 .log,N 文件：
    dir /b "%TARGET_DIR%\*.log,*" 2>nul
    echo.
) || (
    echo 未发现 .log,N 文件。
    echo.
)

echo ============================================================
echo 开始删除...
echo.

REM 删除各类日志文件
del /q "%TARGET_DIR%\*.log"  2>nul && echo [已删除] *.log 文件
del /q "%TARGET_DIR%\*.jrl"  2>nul && echo [已删除] *.jrl 文件
del /q "%TARGET_DIR%\*.log,*" 2>nul && echo [已删除] *.log,* 文件

echo.
echo ============================================================
echo 清理完成！
echo.
echo 清理后剩余文件：
dir /b "%TARGET_DIR%" 2>nul
echo.
echo ============================================================
echo.

pause
