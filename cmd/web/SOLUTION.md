# 🔧 Wails 應用程式運行解決方案

## ❌ 問題：無法直接用 go run 運行

當你嘗試執行 `go run cmd/web/main.go` 時，會出現以下錯誤：
```
Error: Wails applications will not build without the correct build tags.
```

## 📝 原因說明

Wails 應用程式需要特殊的建置標籤和資源嵌入，不能像普通 Go 程式那樣直接運行：

1. **嵌入資源**: 前端 HTML/CSS/JS 文件需要嵌入到 Go 二進制檔案中
2. **建置標籤**: Wails 需要特定的編譯標籤來啟用桌面功能
3. **原生依賴**: 需要系統 WebView 和視窗管理器的綁定

## ✅ 正確的解決方案

### 🥇 方案 1：使用 Wails 開發模式（推薦）

```bash
cd cmd/web
wails dev
```

**優點：**
- 熱重載支援
- 開發者工具
- 完整的 Wails 功能
- 真正的桌面應用體驗

### 🥈 方案 2：建置然後運行

```bash
cd cmd/web
wails build
./build/bin/fyne-demo-web
```

**優點：**
- 產品級建置
- 獨立可執行檔案
- 最佳效能

### 🥉 方案 3：使用腳本

```bash
cd cmd/web
./run-dev.sh      # 開發模式
./build.sh        # 建置
./test.sh         # 測試
```

### 🧪 方案 4：獨立測試版本（僅用於功能驗證）

```bash
go run cmd/web/standalone.go
# 然後在瀏覽器打開 http://localhost:8081
```

**注意：** 這不是真正的 Wails 應用，只是一個 Web 版本用於測試 Go 函數。

## 🛠️ 環境需求

### 必要工具
```bash
# 1. 安裝 Wails CLI
go install github.com/wailsapp/wails/v2/cmd/wails@latest

# 2. 檢查安裝
wails doctor
```

### 系統需求
- **Go 1.18+**
- **macOS**: 10.13 或更高版本
- **Windows**: Windows 10/11 + WebView2
- **Linux**: WebKitGTK 2.24+

## 🎯 功能對比

| 運行方式 | 桌面應用 | 熱重載 | 開發工具 | 原生效能 | 建置產品 |
|---------|---------|--------|----------|----------|---------|
| wails dev | ✅ | ✅ | ✅ | ✅ | ❌ |
| wails build | ✅ | ❌ | ❌ | ✅ | ✅ |
| standalone.go | ❌ | ❌ | ✅ | ❌ | ❌ |
| go run main.go | ❌ | ❌ | ❌ | ❌ | ❌ |

## 🚀 快速開始

1. **檢查環境**
   ```bash
   ./run-simple.sh
   ```

2. **啟動開發**
   ```bash
   cd cmd/web
   wails dev
   ```

3. **如果遇到問題**
   ```bash
   wails doctor
   ```

## 🔍 疑難排解

### 問題：wails 命令找不到
```bash
go install github.com/wailsapp/wails/v2/cmd/wails@latest
export PATH=$PATH:$(go env GOPATH)/bin
```

### 問題：WebView2 缺失（Windows）
```bash
# 下載並安裝 Microsoft Edge WebView2
```

### 問題：WebKitGTK 缺失（Linux）
```bash
# Ubuntu/Debian
sudo apt install webkit2gtk-4.0-dev

# Fedora
sudo dnf install webkit2gtk3-devel
```

## 📚 延伸閱讀

- [Wails 官方文檔](https://wails.io/docs/)
- [Wails GitHub](https://github.com/wailsapp/wails)
- [Go embed 文檔](https://golang.org/pkg/embed/)

## 💡 最佳實踐

1. **開發時**：使用 `wails dev` 獲得最佳體驗
2. **測試時**：使用 `standalone.go` 快速驗證函數邏輯
3. **部署時**：使用 `wails build` 創建產品版本
4. **調試時**：利用 Wails 的開發者工具

記住：Wails 不是普通的 Go 程式，它是一個完整的桌面應用框架！