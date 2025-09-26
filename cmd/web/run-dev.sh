#!/bin/bash

echo "🚀 啟動 Wails 開發模式..."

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
echo "📱 正在啟動應用程式..."

# 啟動開發模式
wails dev

echo "👋 開發模式已結束"