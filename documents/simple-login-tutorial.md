# Fyne 雙層路由模式教學 - 簡單登入/登出範例

## 目標

學習如何使用 Fyne 建立一個具有雙層路由的簡單應用程式，包含登入頁面和主頁面的切換功能。

## 前置需求

- Go 1.19 或更高版本
- 基本的 Go 語言知識
- 了解 struct 和 interface 概念

## 專案結構

```
simple-login-app/
├── go.mod
├── main.go
├── models/
│   └── user.go
├── views/
│   ├── login.go
│   └── main.go
└── router/
    └── app_router.go
```

## 步驟一：初始化專案

### 1.1 建立專案目錄和初始化 Go module

```bash
mkdir simple-login-app
cd simple-login-app
go mod init simple-login-app
go get fyne.io/fyne/v2@latest
go get fyne.io/fyne/v2/app
go get fyne.io/fyne/v2/widget
```

### 1.2 建立目錄結構

```bash
mkdir models views router
```

## 步驟二：建立用戶模型

創建 `models/user.go`：

```go
package models

// User 代表系統用戶
type User struct {
    Username string
    Password string
}

// UserService 提供用戶相關的服務
type UserService struct {
    users []User
}

// NewUserService 建立新的用戶服務實例
func NewUserService() *UserService {
    // 預設建立一些測試用戶
    users := []User{
        {Username: "admin", Password: "admin123"},
        {Username: "user", Password: "user123"},
        {Username: "demo", Password: "demo123"},
    }

    return &UserService{users: users}
}

// ValidateLogin 驗證用戶登入資訊
func (us *UserService) ValidateLogin(username, password string) bool {
    for _, user := range us.users {
        if user.Username == username && user.Password == password {
            return true
        }
    }
    return false
}

// GetUserByUsername 根據用戶名稱取得用戶資訊
func (us *UserService) GetUserByUsername(username string) *User {
    for _, user := range us.users {
        if user.Username == username {
            return &user
        }
    }
    return nil
}
```

## 步驟三：建立登入頁面視圖

創建 `views/login.go`：

```go
package views

import (
    "fyne.io/fyne/v2"
    "fyne.io/fyne/v2/container"
    "fyne.io/fyne/v2/widget"
    "simple-login-app/models"
)

// LoginView 代表登入頁面視圖
type LoginView struct {
    userService    *models.UserService
    usernameEntry  *widget.Entry
    passwordEntry  *widget.Entry
    loginButton    *widget.Button
    statusLabel    *widget.Label
    onLoginSuccess func(username string) // 登入成功回調函數
}

// NewLoginView 建立新的登入視圖
func NewLoginView(userService *models.UserService) *LoginView {
    view := &LoginView{
        userService: userService,
    }

    view.setupUI()
    return view
}

// setupUI 設置用戶介面元件
func (lv *LoginView) setupUI() {
    // 建立輸入框
    lv.usernameEntry = widget.NewEntry()
    lv.usernameEntry.SetPlaceHolder("請輸入用戶名稱")

    lv.passwordEntry = widget.NewPasswordEntry()
    lv.passwordEntry.SetPlaceHolder("請輸入密碼")

    // 建立狀態標籤
    lv.statusLabel = widget.NewLabel("")

    // 建立登入按鈕
    lv.loginButton = widget.NewButton("登入", lv.handleLogin)
    lv.loginButton.Importance = widget.HighImportance

    // 設置 Enter 鍵觸發登入
    lv.passwordEntry.OnSubmitted = func(string) {
        lv.handleLogin()
    }
}

// handleLogin 處理登入邏輯
func (lv *LoginView) handleLogin() {
    username := lv.usernameEntry.Text
    password := lv.passwordEntry.Text

    // 驗證輸入
    if username == "" || password == "" {
        lv.statusLabel.SetText("請輸入用戶名稱和密碼")
        lv.statusLabel.Importance = widget.DangerImportance
        lv.statusLabel.Refresh()
        return
    }

    // 驗證登入
    if lv.userService.ValidateLogin(username, password) {
        lv.statusLabel.SetText("登入成功！")
        lv.statusLabel.Importance = widget.SuccessImportance
        lv.statusLabel.Refresh()

        // 呼叫成功回調
        if lv.onLoginSuccess != nil {
            lv.onLoginSuccess(username)
        }
    } else {
        lv.statusLabel.SetText("用戶名稱或密碼錯誤")
        lv.statusLabel.Importance = widget.DangerImportance
        lv.statusLabel.Refresh()

        // 清空密碼欄位
        lv.passwordEntry.SetText("")
    }
}

// Render 渲染登入頁面
func (lv *LoginView) Render() fyne.CanvasObject {
    // 建立標題
    title := widget.NewLabel("用戶登入")
    title.Alignment = fyne.TextAlignCenter
    title.TextStyle = fyne.TextStyle{Bold: true}

    // 建立說明文字
    instructions := widget.NewLabel("測試帳號：admin/admin123, user/user123, demo/demo123")
    instructions.Alignment = fyne.TextAlignCenter
    instructions.TextStyle = fyne.TextStyle{Italic: true}

    // 建立表單
    form := container.NewVBox(
        widget.NewLabel("用戶名稱："),
        lv.usernameEntry,
        widget.NewLabel("密碼："),
        lv.passwordEntry,
        lv.statusLabel,
        lv.loginButton,
    )

    // 建立主要內容
    content := container.NewVBox(
        widget.NewSeparator(),
        title,
        widget.NewSeparator(),
        instructions,
        widget.NewSeparator(),
        form,
        widget.NewSeparator(),
    )

    // 建立置中容器
    centeredContent := container.NewBorder(
        nil, nil, nil, nil,
        container.NewPadded(content),
    )

    return centeredContent
}

// SetOnLoginSuccess 設置登入成功回調函數
func (lv *LoginView) SetOnLoginSuccess(callback func(username string)) {
    lv.onLoginSuccess = callback
}

// ClearForm 清空表單
func (lv *LoginView) ClearForm() {
    lv.usernameEntry.SetText("")
    lv.passwordEntry.SetText("")
    lv.statusLabel.SetText("")
}
```

## 步驟四：建立主頁面視圖

創建 `views/main.go`：

```go
package views

import (
    "fmt"
    "fyne.io/fyne/v2"
    "fyne.io/fyne/v2/container"
    "fyne.io/fyne/v2/widget"
)

// MainView 代表主頁面視圖
type MainView struct {
    currentUser   string
    welcomeLabel  *widget.Label
    logoutButton  *widget.Button
    onLogout      func() // 登出回調函數
}

// NewMainView 建立新的主頁面視圖
func NewMainView() *MainView {
    view := &MainView{}
    view.setupUI()
    return view
}

// setupUI 設置用戶介面元件
func (mv *MainView) setupUI() {
    // 歡迎標籤
    mv.welcomeLabel = widget.NewLabel("")
    mv.welcomeLabel.Alignment = fyne.TextAlignCenter
    mv.welcomeLabel.TextStyle = fyne.TextStyle{Bold: true}

    // 登出按鈕
    mv.logoutButton = widget.NewButton("登出", mv.handleLogout)
    mv.logoutButton.Importance = widget.MediumImportance
}

// handleLogout 處理登出邏輯
func (mv *MainView) handleLogout() {
    if mv.onLogout != nil {
        mv.onLogout()
    }
}

// Render 渲染主頁面
func (mv *MainView) Render() fyne.CanvasObject {
    // 建立標題
    title := widget.NewLabel("主頁面")
    title.Alignment = fyne.TextAlignCenter
    title.TextStyle = fyne.TextStyle{Bold: true}

    // 建立功能區域
    functionsArea := container.NewVBox(
        widget.NewLabel("可用功能："),
        widget.NewButton("查看個人資料", func() {
            // 這裡可以添加查看個人資料的邏輯
            widget.ShowInformation("個人資料", fmt.Sprintf("用戶：%s\n狀態：已登入", mv.currentUser), nil)
        }),
        widget.NewButton("系統資訊", func() {
            // 這裡可以添加系統資訊的邏輯
            widget.ShowInformation("系統資訊", "Fyne 簡單登入範例\n版本：1.0.0", nil)
        }),
        widget.NewSeparator(),
        mv.logoutButton,
    )

    // 建立主要內容
    content := container.NewVBox(
        widget.NewSeparator(),
        title,
        widget.NewSeparator(),
        mv.welcomeLabel,
        widget.NewSeparator(),
        functionsArea,
        widget.NewSeparator(),
    )

    // 建立置中容器
    centeredContent := container.NewBorder(
        nil, nil, nil, nil,
        container.NewPadded(content),
    )

    return centeredContent
}

// SetCurrentUser 設置當前用戶
func (mv *MainView) SetCurrentUser(username string) {
    mv.currentUser = username
    mv.welcomeLabel.SetText(fmt.Sprintf("歡迎，%s！", username))
}

// SetOnLogout 設置登出回調函數
func (mv *MainView) SetOnLogout(callback func()) {
    mv.onLogout = callback
}
```

## 步驟五：建立應用路由器

創建 `router/app_router.go`：

```go
package router

import (
    "fyne.io/fyne/v2"
    "fyne.io/fyne/v2/container"
    "simple-login-app/models"
    "simple-login-app/views"
)

// AppState 應用程式狀態
type AppState int

const (
    StateLogin AppState = iota // 登入狀態
    StateMain                  // 主頁面狀態
)

// AppRouter 應用程式路由器
type AppRouter struct {
    window      fyne.Window
    userService *models.UserService

    // 視圖
    loginView *views.LoginView
    mainView  *views.MainView

    // 狀態
    currentState AppState
    currentUser  string

    // 容器
    contentStack *container.Stack
}

// NewAppRouter 建立新的應用路由器
func NewAppRouter(window fyne.Window) *AppRouter {
    router := &AppRouter{
        window:      window,
        userService: models.NewUserService(),
        currentState: StateLogin,
    }

    router.setupViews()
    router.setupRoutes()

    return router
}

// setupViews 設置所有視圖
func (ar *AppRouter) setupViews() {
    // 建立登入視圖
    ar.loginView = views.NewLoginView(ar.userService)
    ar.loginView.SetOnLoginSuccess(ar.handleLoginSuccess)

    // 建立主視圖
    ar.mainView = views.NewMainView()
    ar.mainView.SetOnLogout(ar.handleLogout)

    // 建立內容堆疊容器
    ar.contentStack = container.NewStack()
}

// setupRoutes 設置路由
func (ar *AppRouter) setupRoutes() {
    // 初始顯示登入頁面
    ar.showLogin()
}

// handleLoginSuccess 處理登入成功
func (ar *AppRouter) handleLoginSuccess(username string) {
    ar.currentUser = username
    ar.showMain()
}

// handleLogout 處理登出
func (ar *AppRouter) handleLogout() {
    ar.currentUser = ""
    ar.showLogin()
}

// showLogin 顯示登入頁面
func (ar *AppRouter) showLogin() {
    ar.currentState = StateLogin
    ar.window.SetTitle("用戶登入")

    // 清空登入表單
    ar.loginView.ClearForm()

    // 更新內容
    ar.contentStack.RemoveAll()
    ar.contentStack.Add(ar.loginView.Render())
    ar.contentStack.Refresh()
}

// showMain 顯示主頁面
func (ar *AppRouter) showMain() {
    ar.currentState = StateMain
    ar.window.SetTitle("主頁面 - " + ar.currentUser)

    // 設置當前用戶
    ar.mainView.SetCurrentUser(ar.currentUser)

    // 更新內容
    ar.contentStack.RemoveAll()
    ar.contentStack.Add(ar.mainView.Render())
    ar.contentStack.Refresh()
}

// GetContent 取得當前內容
func (ar *AppRouter) GetContent() fyne.CanvasObject {
    return ar.contentStack
}

// GetCurrentState 取得當前狀態
func (ar *AppRouter) GetCurrentState() AppState {
    return ar.currentState
}

// GetCurrentUser 取得當前用戶
func (ar *AppRouter) GetCurrentUser() string {
    return ar.currentUser
}
```

## 步驟六：建立主程式

創建 `main.go`：

```go
package main

import (
    "fyne.io/fyne/v2"
    "fyne.io/fyne/v2/app"
    "simple-login-app/router"
)

func main() {
    // 建立應用程式
    myApp := app.New()
    myApp.Settings().SetTheme(&myTheme{}) // 可選：自訂主題

    // 建立主視窗
    myWindow := myApp.NewWindow("簡單登入範例")
    myWindow.Resize(fyne.NewSize(500, 400))
    myWindow.CenterOnScreen()

    // 建立路由器
    appRouter := router.NewAppRouter(myWindow)

    // 設置視窗內容
    myWindow.SetContent(appRouter.GetContent())

    // 設置關閉確認
    myWindow.SetCloseIntercept(func() {
        myApp.Quit()
    })

    // 顯示並執行
    myWindow.ShowAndRun()
}

// myTheme 自訂主題（可選）
type myTheme struct{}

func (m myTheme) Color(name fyne.ThemeColorName, variant fyne.ThemeVariant) color.Color {
    return theme.DefaultTheme().Color(name, variant)
}

func (m myTheme) Icon(name fyne.ThemeIconName) fyne.Resource {
    return theme.DefaultTheme().Icon(name)
}

func (m myTheme) Font(style fyne.TextStyle) fyne.Resource {
    return theme.DefaultTheme().Font(style)
}

func (m myTheme) Size(name fyne.ThemeSizeName) float32 {
    return theme.DefaultTheme().Size(name)
}
```

## 步驟七：執行應用程式

### 7.1 確保依賴

```bash
go mod tidy
```

### 7.2 執行應用

```bash
go run main.go
```

## 功能測試

1. **登入測試**：
   - 使用測試帳號：`admin/admin123`、`user/user123`、`demo/demo123`
   - 測試錯誤密碼的情況
   - 測試空白輸入的情況

2. **主頁面測試**：
   - 確認歡迎訊息顯示正確的用戶名稱
   - 測試功能按鈕
   - 測試登出功能

3. **路由測試**：
   - 確認登入後正確切換到主頁面
   - 確認登出後正確返回登入頁面
   - 確認視窗標題正確更新

## 程式碼重點說明

### 1. 雙層路由設計

- **第一層**：應用狀態路由（登入 ↔ 主頁面）
- 使用 `AppState` 列舉管理狀態
- 使用 `container.Stack` 進行頁面切換

### 2. 職責分離

- **Models**：處理資料邏輯
- **Views**：處理用戶介面
- **Router**：處理路由邏輯

### 3. 回調機制

- 使用回調函數處理視圖間的通訊
- `OnLoginSuccess`：登入成功回調
- `OnLogout`：登出回調

### 4. 狀態管理

- 集中管理應用狀態
- 清晰的狀態轉換邏輯
- 用戶資訊的傳遞和清理

## 擴展建議

1. **資料持久化**：將用戶資料儲存到檔案或資料庫
2. **記住登入**：添加記住用戶的功能
3. **錯誤處理**：增加更完整的錯誤處理機制
4. **國際化**：支援多語言介面
5. **主題系統**：實作完整的主題切換功能

## 總結

這個範例展示了如何使用 Fyne 建立一個具有雙層路由的簡單應用程式。透過清晰的架構設計和職責分離，程式碼易於理解和維護。初學者可以在此基礎上進一步擴展功能。