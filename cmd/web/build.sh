#!/bin/bash

echo "🔨 建置 Wails 應用程式..."

# 檢查是否安裝了 wails
if ! command -v wails &> /dev/null; then
    echo "❌ Wails CLI 未安裝"
    echo "請執行: go install github.com/wailsapp/wails/v2/cmd/wails@latest"
    exit 1
fi

# 檢查是否在正確的目錄
if [ ! -f "wails.json" ]; then
    echo "❌ 未找到 wails.json 文件"
    echo "請在 cmd/web 目錄中執行此腳本"
    exit 1
fi

echo "✅ 環境檢查完成"
echo "🏗️ 正在建置應用程式..."

# 清理舊的建置
echo "🧹 清理舊的建置文件..."
wails build -clean

echo "✅ 建置完成！"
echo "📦 可執行文件位於: build/bin/"

# 列出建置結果
if [ -d "build/bin" ]; then
    echo "📋 建置文件列表:"
    ls -la build/bin/
fi

echo "🎉 建置成功完成！"