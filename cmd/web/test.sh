#!/bin/bash

# 切換到腳本所在目錄
cd "$(dirname "$0")"

echo "🧪 測試 Wails 應用程式..."

# 檢查基本文件
echo "📁 檢查文件結構..."
if [ ! -f "main.go" ]; then
    echo "❌ main.go 不存在"
    exit 1
fi

if [ ! -f "frontend/index.html" ]; then
    echo "❌ frontend/index.html 不存在"
    exit 1
fi

if [ ! -f "wails.json" ]; then
    echo "❌ wails.json 不存在"
    exit 1
fi

echo "✅ 文件結構檢查通過"

# 測試 Go 程式碼編譯
echo "🔨 測試 Go 程式碼編譯..."
if go build -o test-build .; then
    echo "✅ Go 程式碼編譯成功"
    rm -f test-build
else
    echo "❌ Go 程式碼編譯失敗"
    exit 1
fi

# 檢查依賴
echo "📦 檢查依賴..."
go mod tidy
echo "✅ 依賴檢查完成"

echo ""
echo "🎉 所有測試通過！"
echo ""
echo "📋 使用說明："
echo "   開發模式: ./run-dev.sh 或 wails dev"
echo "   建置應用: ./build.sh 或 wails build"
echo ""
echo "📚 更多資訊請參閱 README.md"