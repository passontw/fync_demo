# 🚀 Wails Hello World 快速開始

這是一個完整的 Wails v2 示例應用程式，展示了 Go 後端與 HTML 前端的完美結合。

## ⚡ 一分鐘啟動

### 1. 安裝 Wails CLI（如果尚未安裝）
```bash
go install github.com/wailsapp/wails/v2/cmd/wails@latest
```

### 2. 運行測試
```bash
./test.sh
```

### 3. 啟動開發模式
```bash
./run-dev.sh
```

## 🎯 功能預覽

應用程式包含以下互動功能：

### 📝 個人問候系統
- 輸入您的名字
- 從 Go 後端獲取個性化問候訊息
- 支援 Enter 鍵快速提交

### ⏰ 即時時間顯示
- 點擊按鈕獲取當前時間
- 支援自動更新模式
- 展示前後端即時交互

### 🧮 簡易計算器
- 支援基本數學運算（+、-、×、÷）
- 即時計算結果顯示
- 完整的錯誤處理

### 💬 多語言訊息
- 中文界面
- Go 後端提供的歡迎訊息
- 自動載入功能

## 🎨 UI 特色

- **現代化設計**: 玻璃擬態效果、漸層背景
- **響應式佈局**: 適應不同視窗大小
- **流暢動畫**: 按鈕懸停、載入狀態動畫
- **直觀交互**: 清晰的視覺回饋

## 🏗️ 技術架構

```
cmd/web/
├── main.go              # Go 後端 API
├── frontend/
│   └── index.html      # HTML + CSS + JavaScript 前端
├── wails.json          # Wails 配置
└── 輔助腳本/
    ├── run-dev.sh      # 開發模式
    ├── build.sh        # 建置腳本
    └── test.sh         # 測試腳本
```

## 🔥 核心技術

- **Wails v2**: 輕量級桌面應用框架
- **Go 1.19+**: 高效能後端語言
- **Modern HTML5**: 現代網頁技術
- **Native WebView**: 系統原生 WebView

## 📱 跨平台支援

- ✅ **macOS**: 原生支援
- ✅ **Windows**: WebView2 支援
- ✅ **Linux**: WebKitGTK 支援

## 🎮 使用指南

### 開發模式
```bash
./run-dev.sh    # 或者 wails dev
```
- 自動重載
- 開發者工具
- 熱更新支援

### 產品建置
```bash
./build.sh      # 或者 wails build
```
- 優化建置
- 小體積執行檔
- 跨平台分發

### 測試驗證
```bash
./test.sh
```
- 檔案完整性檢查
- 編譯測試
- 依賴驗證

## 🔧 自定義擴展

### 添加新的 Go 函數
1. 在 `main.go` 的 `App` 結構體中添加方法
2. 在 `frontend/index.html` 中通過 `window.go.main.App.YourMethod()` 調用

### 修改界面
- 直接編輯 `frontend/index.html`
- 支援任何 HTML/CSS/JavaScript 技術

## ⚠️ 注意事項

- 確保已安裝 Go 1.19+
- macOS 用戶可能需要允許應用程式權限
- 首次建置可能需要下載依賴

## 🎉 開始探索

現在就運行 `./run-dev.sh` 來體驗這個令人驚艷的 Wails 應用程式吧！