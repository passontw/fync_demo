#!/bin/bash

echo "🚨 Wails 應用程式運行說明"
echo ""
echo "❌ 錯誤的運行方式:"
echo "   go run cmd/web/main.go"
echo ""
echo "✅ 正確的運行方式:"
echo ""
echo "1️⃣ 開發模式 (推薦):"
echo "   cd cmd/web && wails dev"
echo ""
echo "2️⃣ 建置後運行:"
echo "   cd cmd/web && wails build && ./build/bin/fyne-demo-web"
echo ""
echo "3️⃣ 使用腳本:"
echo "   cd cmd/web && ./run-dev.sh"
echo ""
echo "📝 原因說明:"
echo "   Wails 應用程式需要特殊的建置標籤和嵌入資源"
echo "   直接使用 go run 會缺少前端資源的嵌入"
echo ""

# 檢查是否安裝了 wails
if ! command -v wails &> /dev/null; then
    echo "⚠️  Wails CLI 未安裝，請先安裝:"
    echo "   go install github.com/wailsapp/wails/v2/cmd/wails@latest"
    echo ""
else
    echo "✅ Wails CLI 已安裝，版本資訊:"
    wails version
    echo ""
    echo "🚀 現在可以使用以下命令啟動應用:"
    echo "   cd cmd/web && wails dev"
fi