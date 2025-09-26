.PHONY: help run-native run-html run-wails build clean deps test-all install-wails

# Show help information
help:
	@echo "🎯 Fyne Demo 專案命令"
	@echo ""
	@echo "🚀 運行範例："
	@echo "  make run-native    - 運行 Fyne 原生應用程式"
	@echo "  make run-wails     - 運行 Wails 混合應用程式"
	@echo ""
	@echo "🔨 建置命令："
	@echo "  make build         - 建置所有應用程式"
	@echo "  make clean         - 清理建置文件"
	@echo ""
	@echo "📦 環境管理："
	@echo "  make deps          - 安裝 Go 依賴"
	@echo "  make install-wails - 安裝 Wails CLI"
	@echo "  make test-all      - 測試所有應用程式"

# Run Fyne native application (with warning filter)
run-native:
	@echo "🎨 啟動 Fyne 原生應用程式..."
	@go run cmd/native/main.go 2>&1 | grep -v "ld: warning: ignoring duplicate libraries" || true


# Run Wails application
run-wails:
	@echo "⚡ 啟動 Wails 混合應用程式..."
	@if ! command -v wails >/dev/null 2>&1; then \
		echo "❌ Wails CLI 未安裝，請先運行: make install-wails"; \
		exit 1; \
	fi
	@cd cmd/web && wails dev

# Build all applications
build:
	@echo "🔨 建置所有應用程式..."
	@mkdir -p bin
	@echo "  📱 建置 Fyne 原生應用..."
	@go build -o bin/native cmd/native/main.go
	@if command -v wails >/dev/null 2>&1; then \
		echo "  ⚡ 建置 Wails 應用..."; \
		cd cmd/web && wails build; \
	else \
		echo "  ⚠️  跳過 Wails 建置 (未安裝 CLI)"; \
	fi
	@echo "✅ 建置完成！"

# Clean build artifacts
clean:
	@echo "🧹 清理建置文件..."
	@rm -rf bin/
	@rm -rf cmd/web/build/
	@echo "✅ 清理完成！"

# Install dependencies
deps:
	@echo "📦 安裝 Go 依賴..."
	@go mod tidy
	@echo "✅ 依賴安裝完成！"

# Install Wails CLI
install-wails:
	@echo "🔧 安裝 Wails CLI..."
	@go install github.com/wailsapp/wails/v2/cmd/wails@latest
	@echo "✅ Wails CLI 安裝完成！"
	@echo "🔍 檢查安裝："
	@wails version

# Test all applications
test-all:
	@echo "🧪 測試所有應用程式..."
	@echo "  📱 測試 Fyne 應用編譯..."
	@go build -o /tmp/test-native cmd/native/main.go && rm -f /tmp/test-native
	@if command -v wails >/dev/null 2>&1; then \
		echo "  ⚡ 測試 Wails 專案..."; \
		cd cmd/web && ./test.sh; \
	else \
		echo "  ⚠️  跳過 Wails 測試 (未安裝 CLI)"; \
	fi
	@echo "✅ 所有測試通過！"

# Default target
default: help