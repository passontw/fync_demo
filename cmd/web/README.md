# Wails Hello World 應用程式

這是一個使用 Wails v2 框架建立的 Hello World 示例應用程式，結合了 Go 後端和 HTML/CSS/JavaScript 前端。

## 功能特色

### 🎯 主要功能
- **個人問候**: 輸入名字獲得個性化問候
- **即時時間顯示**: 顯示當前系統時間
- **簡易計算器**: 執行基本數學運算
- **歡迎訊息**: 從 Go 後端獲取多語言訊息
- **自動時間更新**: 展示前後端即時交互

### 🏗️ 技術架構
- **後端**: Go 語言 + Wails v2 框架
- **前端**: HTML5 + CSS3 + Vanilla JavaScript
- **通訊**: Wails 提供的原生 Go-JavaScript 綁定
- **UI**: 現代化響應式設計，支援玻璃擬態效果

### 📁 專案結構
```
cmd/web/
├── main.go              # Go 後端主程式
├── wails.json           # Wails 配置文件
├── README.md            # 說明文檔
├── run-dev.sh          # 開發模式運行腳本
├── build.sh            # 建置腳本
├── frontend/
│   └── index.html      # 前端 HTML 文件
└── build/
    └── appicon.png     # 應用程式圖標
```

## 🚀 快速開始

### 前提需求
- Go 1.19 或更高版本
- Wails v2 CLI 工具

### 安裝 Wails CLI
```bash
go install github.com/wailsapp/wails/v2/cmd/wails@latest
```

### 開發模式運行
```bash
# 在 cmd/web 目錄中執行
./run-dev.sh

# 或者直接使用 wails 命令
wails dev
```

### 建置應用程式
```bash
# 建置為可執行文件
./build.sh

# 或者直接使用 wails 命令
wails build
```

## 🎮 使用說明

### Go 後端 API
應用程式後端提供以下方法：

1. **Greet(name string) string**
   - 接收姓名，返回個性化問候

2. **GetTime() string**
   - 返回格式化的當前時間

3. **GetMessage() string**
   - 返回歡迎訊息

4. **Calculate(a1, a2 int, operation string) int**
   - 執行數學運算（+、-、*、/）

### 前端交互
- 所有 Go 函數都通過 `window.go.main.App` 物件在 JavaScript 中可用
- 支援 async/await 語法
- 包含錯誤處理和載入狀態

## 🛠️ 開發特色

### Wails v2 優勢
- **輕量級**: 不嵌入完整瀏覽器，使用系統 WebView
- **原生效能**: Go 後端提供原生效能
- **跨平台**: 支援 Windows、macOS、Linux
- **現代化**: 支援最新的 Web 技術

### 程式碼特色
- 現代化 ES6+ JavaScript
- 響應式 CSS 設計
- 玻璃擬態 UI 效果
- 即時狀態更新
- 完整的錯誤處理

## 🔧 自定義開發

### 添加新功能
1. 在 `main.go` 中添加新的結構體方法
2. 在 `index.html` 中創建對應的 JavaScript 函數
3. 重新啟動開發伺服器或重建應用程式

### 修改 UI
- 編輯 `frontend/index.html` 中的 HTML 和 CSS
- 支援熱重載（開發模式下）

## 📦 建置選項

### 開發建置
```bash
wails build -debug
```

### 產品建置
```bash
wails build -clean -upx
```

### 建置選項說明
- `-clean`: 清理建置快取
- `-upx`: 使用 UPX 壓縮執行檔
- `-debug`: 包含除錯資訊

## 🚨 疑難排解

### 常見問題
1. **無法啟動**: 確保已安裝 Wails CLI 和 Go
2. **前端無法載入**: 檢查 `frontend` 目錄路徑
3. **Go 函數無法呼叫**: 確保函數是公開的（首字母大寫）

### 調試技巧
- 使用 `wails dev` 開啟開發者工具
- 檢查瀏覽器控制台錯誤
- 檢查 Go 後端日誌輸出

## 📝 授權條款

此專案僅供學習和演示使用。

## 🤝 貢獻

歡迎提交 Issue 和 Pull Request！