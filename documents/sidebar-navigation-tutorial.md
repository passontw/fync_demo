# Fyne 雙層路由模式教學 - 側邊欄導航路由範例

## 目標

學習如何使用 Fyne 建立一個具有雙層路由的進階應用程式，包含登入頁面和具有側邊欄導航的主應用，並支援子路由功能。

## 前置需求

- Go 1.19 或更高版本
- 基本的 Go 語言知識
- 了解 struct、interface 和 goroutine 概念
- 建議先完成簡單登入/登出範例

## 專案結構

```
sidebar-navigation-app/
├── go.mod
├── main.go
├── models/
│   ├── user.go
│   └── navigation.go
├── views/
│   ├── login.go
│   ├── main.go
│   ├── home.go
│   ├── settings.go
│   ├── member_settings.go
│   └── system_settings.go
├── router/
│   ├── app_router.go
│   └── sidebar_router.go
└── components/
    └── sidebar.go
```

## 步驟一：初始化專案

### 1.1 建立專案目錄和初始化 Go module

```bash
mkdir sidebar-navigation-app
cd sidebar-navigation-app
go mod init sidebar-navigation-app
go get fyne.io/fyne/v2@latest
go get fyne.io/fyne/v2/app
go get fyne.io/fyne/v2/widget
go get fyne.io/fyne/v2/theme
```

### 1.2 建立目錄結構

```bash
mkdir models views router components
```

## 步驟二：建立資料模型

### 2.1 建立用戶模型 `models/user.go`

```go
package models

// User 代表系統用戶
type User struct {
    ID       int    `json:"id"`
    Username string `json:"username"`
    Password string `json:"password"`
    Email    string `json:"email"`
    Role     string `json:"role"`
}

// UserSettings 用戶設定
type UserSettings struct {
    UserID           int    `json:"user_id"`
    DisplayName      string `json:"display_name"`
    Email            string `json:"email"`
    NotificationEnabled bool   `json:"notification_enabled"`
    Theme            string `json:"theme"`
    Language         string `json:"language"`
}

// UserService 提供用戶相關的服務
type UserService struct {
    users    []User
    settings map[int]*UserSettings
}

// NewUserService 建立新的用戶服務實例
func NewUserService() *UserService {
    // 預設建立一些測試用戶
    users := []User{
        {ID: 1, Username: "admin", Password: "admin123", Email: "admin@example.com", Role: "admin"},
        {ID: 2, Username: "user", Password: "user123", Email: "user@example.com", Role: "user"},
        {ID: 3, Username: "demo", Password: "demo123", Email: "demo@example.com", Role: "demo"},
    }

    // 預設用戶設定
    settings := map[int]*UserSettings{
        1: {UserID: 1, DisplayName: "系統管理員", Email: "admin@example.com", NotificationEnabled: true, Theme: "light", Language: "zh-TW"},
        2: {UserID: 2, DisplayName: "一般用戶", Email: "user@example.com", NotificationEnabled: false, Theme: "dark", Language: "en"},
        3: {UserID: 3, DisplayName: "示範用戶", Email: "demo@example.com", NotificationEnabled: true, Theme: "light", Language: "zh-TW"},
    }

    return &UserService{
        users:    users,
        settings: settings,
    }
}

// ValidateLogin 驗證用戶登入資訊
func (us *UserService) ValidateLogin(username, password string) *User {
    for _, user := range us.users {
        if user.Username == username && user.Password == password {
            return &user
        }
    }
    return nil
}

// GetUserByID 根據用戶ID取得用戶資訊
func (us *UserService) GetUserByID(id int) *User {
    for _, user := range us.users {
        if user.ID == id {
            return &user
        }
    }
    return nil
}

// GetUserSettings 取得用戶設定
func (us *UserService) GetUserSettings(userID int) *UserSettings {
    if settings, exists := us.settings[userID]; exists {
        return settings
    }
    return nil
}

// UpdateUserSettings 更新用戶設定
func (us *UserService) UpdateUserSettings(userID int, settings *UserSettings) error {
    settings.UserID = userID
    us.settings[userID] = settings
    return nil
}
```

### 2.2 建立導航模型 `models/navigation.go`

```go
package models

import "fyne.io/fyne/v2"

// NavigationItem 導航項目
type NavigationItem struct {
    ID       string
    Title    string
    Icon     fyne.Resource
    Route    string
    Children []*NavigationItem
    Parent   *NavigationItem
}

// NavigationService 導航服務
type NavigationService struct {
    items []*NavigationItem
}

// NewNavigationService 建立新的導航服務
func NewNavigationService() *NavigationService {
    return &NavigationService{
        items: buildNavigationItems(),
    }
}

// buildNavigationItems 建立導航項目
func buildNavigationItems() []*NavigationItem {
    // 首頁
    home := &NavigationItem{
        ID:    "home",
        Title: "首頁",
        Route: "/home",
    }

    // 設定主項目
    settings := &NavigationItem{
        ID:    "settings",
        Title: "設定",
        Route: "/settings",
    }

    // 設定子項目
    memberSettings := &NavigationItem{
        ID:     "member_settings",
        Title:  "會員設定",
        Route:  "/settings/member",
        Parent: settings,
    }

    systemSettings := &NavigationItem{
        ID:     "system_settings",
        Title:  "系統設定",
        Route:  "/settings/system",
        Parent: settings,
    }

    // 設置父子關係
    settings.Children = []*NavigationItem{memberSettings, systemSettings}

    return []*NavigationItem{home, settings}
}

// GetItems 取得所有導航項目
func (ns *NavigationService) GetItems() []*NavigationItem {
    return ns.items
}

// GetItemByRoute 根據路由取得導航項目
func (ns *NavigationService) GetItemByRoute(route string) *NavigationItem {
    return ns.findItemByRoute(ns.items, route)
}

// findItemByRoute 遞歸搜尋導航項目
func (ns *NavigationService) findItemByRoute(items []*NavigationItem, route string) *NavigationItem {
    for _, item := range items {
        if item.Route == route {
            return item
        }
        if len(item.Children) > 0 {
            if found := ns.findItemByRoute(item.Children, route); found != nil {
                return found
            }
        }
    }
    return nil
}

// GetItemByID 根據ID取得導航項目
func (ns *NavigationService) GetItemByID(id string) *NavigationItem {
    return ns.findItemByID(ns.items, id)
}

// findItemByID 遞歸搜尋導航項目
func (ns *NavigationService) findItemByID(items []*NavigationItem, id string) *NavigationItem {
    for _, item := range items {
        if item.ID == id {
            return item
        }
        if len(item.Children) > 0 {
            if found := ns.findItemByID(item.Children, id); found != nil {
                return found
            }
        }
    }
    return nil
}
```

## 步驟三：建立側邊欄組件

創建 `components/sidebar.go`：

```go
package components

import (
    "fyne.io/fyne/v2"
    "fyne.io/fyne/v2/container"
    "fyne.io/fyne/v2/theme"
    "fyne.io/fyne/v2/widget"
    "sidebar-navigation-app/models"
)

// Sidebar 側邊欄組件
type Sidebar struct {
    navigationService *models.NavigationService
    list              *widget.List
    currentRoute      string
    onRouteChanged    func(route string)

    // 展開狀態
    expandedItems map[string]bool
}

// SidebarItem 側邊欄項目資料
type SidebarItem struct {
    Item     *models.NavigationItem
    Level    int
    IsExpanded bool
}

// NewSidebar 建立新的側邊欄
func NewSidebar(navigationService *models.NavigationService) *Sidebar {
    sidebar := &Sidebar{
        navigationService: navigationService,
        expandedItems:     make(map[string]bool),
    }

    sidebar.setupList()
    return sidebar
}

// setupList 設置列表組件
func (s *Sidebar) setupList() {
    items := s.getFlattenedItems()

    s.list = widget.NewList(
        func() int {
            return len(items)
        },
        func() fyne.CanvasObject {
            return s.createListItem()
        },
        func(id widget.ListItemID, obj fyne.CanvasObject) {
            s.updateListItem(id, obj, items[id])
        },
    )

    s.list.OnSelected = func(id widget.ListItemID) {
        if id < len(items) {
            item := items[id]
            s.handleItemSelected(item.Item)
        }
        s.list.UnselectAll()
    }
}

// createListItem 建立列表項目組件
func (s *Sidebar) createListItem() fyne.CanvasObject {
    icon := widget.NewIcon(theme.DocumentIcon())
    icon.Resize(fyne.NewSize(16, 16))

    label := widget.NewLabel("")
    expandIcon := widget.NewIcon(theme.NavigateNextIcon())
    expandIcon.Resize(fyne.NewSize(12, 12))

    content := container.NewBorder(
        nil, nil,
        container.NewHBox(icon, expandIcon),
        nil,
        label,
    )

    return container.NewPadded(content)
}

// updateListItem 更新列表項目
func (s *Sidebar) updateListItem(id widget.ListItemID, obj fyne.CanvasObject, sidebarItem *SidebarItem) {
    container := obj.(*container.Padded)
    border := container.Objects[0].(*container.Border)

    label := border.Objects[0].(*widget.Label)
    leftContainer := border.Leading.(*container.Box)
    icon := leftContainer.Objects[0].(*widget.Icon)
    expandIcon := leftContainer.Objects[1].(*widget.Icon)

    // 設置項目內容
    item := sidebarItem.Item
    label.SetText(item.Title)

    // 設置縮排
    padding := float32(sidebarItem.Level * 20)
    container.Resize(fyne.NewSize(container.Size().Width-padding, container.Size().Height))

    // 設置圖示
    if len(item.Children) > 0 {
        expandIcon.Show()
        if sidebarItem.IsExpanded {
            expandIcon.SetResource(theme.MenuDropDownIcon())
        } else {
            expandIcon.SetResource(theme.NavigateNextIcon())
        }
    } else {
        expandIcon.Hide()
    }

    // 設置選中狀態
    if item.Route == s.currentRoute {
        label.TextStyle = fyne.TextStyle{Bold: true}
        label.Importance = widget.HighImportance
    } else {
        label.TextStyle = fyne.TextStyle{}
        label.Importance = widget.MediumImportance
    }

    label.Refresh()
}

// getFlattenedItems 取得扁平化的項目列表
func (s *Sidebar) getFlattenedItems() []*SidebarItem {
    var items []*SidebarItem
    s.flattenItems(s.navigationService.GetItems(), 0, &items)
    return items
}

// flattenItems 遞歸扁平化項目
func (s *Sidebar) flattenItems(navigationItems []*models.NavigationItem, level int, result *[]*SidebarItem) {
    for _, item := range navigationItems {
        isExpanded := s.expandedItems[item.ID]

        sidebarItem := &SidebarItem{
            Item:       item,
            Level:      level,
            IsExpanded: isExpanded,
        }

        *result = append(*result, sidebarItem)

        // 如果有子項目且已展開，則添加子項目
        if len(item.Children) > 0 && isExpanded {
            s.flattenItems(item.Children, level+1, result)
        }
    }
}

// handleItemSelected 處理項目選擇
func (s *Sidebar) handleItemSelected(item *models.NavigationItem) {
    if len(item.Children) > 0 {
        // 切換展開狀態
        s.expandedItems[item.ID] = !s.expandedItems[item.ID]
        s.refresh()
    } else {
        // 導航到路由
        if s.onRouteChanged != nil {
            s.onRouteChanged(item.Route)
        }
    }
}

// SetCurrentRoute 設置當前路由
func (s *Sidebar) SetCurrentRoute(route string) {
    s.currentRoute = route

    // 自動展開包含當前路由的父項目
    if item := s.navigationService.GetItemByRoute(route); item != nil {
        current := item.Parent
        for current != nil {
            s.expandedItems[current.ID] = true
            current = current.Parent
        }
    }

    s.refresh()
}

// SetOnRouteChanged 設置路由改變回調
func (s *Sidebar) SetOnRouteChanged(callback func(route string)) {
    s.onRouteChanged = callback
}

// refresh 刷新側邊欄
func (s *Sidebar) refresh() {
    s.setupList()
}

// Render 渲染側邊欄
func (s *Sidebar) Render() fyne.CanvasObject {
    // 建立標題
    title := widget.NewLabel("導航選單")
    title.TextStyle = fyne.TextStyle{Bold: true}
    title.Alignment = fyne.TextAlignCenter

    // 建立容器
    content := container.NewBorder(
        container.NewVBox(title, widget.NewSeparator()),
        nil,
        nil,
        nil,
        s.list,
    )

    return content
}
```

## 步驟四：建立頁面視圖

### 4.1 登入頁面 `views/login.go`

```go
package views

import (
    "fyne.io/fyne/v2"
    "fyne.io/fyne/v2/container"
    "fyne.io/fyne/v2/widget"
    "sidebar-navigation-app/models"
)

// LoginView 登入頁面視圖
type LoginView struct {
    userService    *models.UserService
    usernameEntry  *widget.Entry
    passwordEntry  *widget.Entry
    loginButton    *widget.Button
    statusLabel    *widget.Label
    onLoginSuccess func(user *models.User)
}

// NewLoginView 建立新的登入視圖
func NewLoginView(userService *models.UserService) *LoginView {
    view := &LoginView{
        userService: userService,
    }

    view.setupUI()
    return view
}

// setupUI 設置用戶介面
func (lv *LoginView) setupUI() {
    lv.usernameEntry = widget.NewEntry()
    lv.usernameEntry.SetPlaceHolder("請輸入用戶名稱")

    lv.passwordEntry = widget.NewPasswordEntry()
    lv.passwordEntry.SetPlaceHolder("請輸入密碼")

    lv.statusLabel = widget.NewLabel("")

    lv.loginButton = widget.NewButton("登入", lv.handleLogin)
    lv.loginButton.Importance = widget.HighImportance

    lv.passwordEntry.OnSubmitted = func(string) {
        lv.handleLogin()
    }
}

// handleLogin 處理登入
func (lv *LoginView) handleLogin() {
    username := lv.usernameEntry.Text
    password := lv.passwordEntry.Text

    if username == "" || password == "" {
        lv.statusLabel.SetText("請輸入用戶名稱和密碼")
        lv.statusLabel.Importance = widget.DangerImportance
        lv.statusLabel.Refresh()
        return
    }

    if user := lv.userService.ValidateLogin(username, password); user != nil {
        lv.statusLabel.SetText("登入成功！")
        lv.statusLabel.Importance = widget.SuccessImportance
        lv.statusLabel.Refresh()

        if lv.onLoginSuccess != nil {
            lv.onLoginSuccess(user)
        }
    } else {
        lv.statusLabel.SetText("用戶名稱或密碼錯誤")
        lv.statusLabel.Importance = widget.DangerImportance
        lv.statusLabel.Refresh()
        lv.passwordEntry.SetText("")
    }
}

// Render 渲染登入頁面
func (lv *LoginView) Render() fyne.CanvasObject {
    title := widget.NewLabel("用戶登入")
    title.Alignment = fyne.TextAlignCenter
    title.TextStyle = fyne.TextStyle{Bold: true}

    instructions := widget.NewLabel("測試帳號：admin/admin123, user/user123, demo/demo123")
    instructions.Alignment = fyne.TextAlignCenter
    instructions.TextStyle = fyne.TextStyle{Italic: true}

    form := container.NewVBox(
        widget.NewLabel("用戶名稱："),
        lv.usernameEntry,
        widget.NewLabel("密碼："),
        lv.passwordEntry,
        lv.statusLabel,
        lv.loginButton,
    )

    content := container.NewVBox(
        widget.NewSeparator(),
        title,
        widget.NewSeparator(),
        instructions,
        widget.NewSeparator(),
        form,
        widget.NewSeparator(),
    )

    return container.NewBorder(
        nil, nil, nil, nil,
        container.NewPadded(content),
    )
}

// SetOnLoginSuccess 設置登入成功回調
func (lv *LoginView) SetOnLoginSuccess(callback func(user *models.User)) {
    lv.onLoginSuccess = callback
}

// ClearForm 清空表單
func (lv *LoginView) ClearForm() {
    lv.usernameEntry.SetText("")
    lv.passwordEntry.SetText("")
    lv.statusLabel.SetText("")
}
```

### 4.2 主頁面 `views/home.go`

```go
package views

import (
    "fmt"
    "fyne.io/fyne/v2"
    "fyne.io/fyne/v2/container"
    "fyne.io/fyne/v2/widget"
    "sidebar-navigation-app/models"
    "time"
)

// HomeView 首頁視圖
type HomeView struct {
    userService *models.UserService
    currentUser *models.User
    clockLabel  *widget.Label
    stopClock   chan bool
}

// NewHomeView 建立新的首頁視圖
func NewHomeView(userService *models.UserService) *HomeView {
    return &HomeView{
        userService: userService,
        stopClock:   make(chan bool),
    }
}

// SetCurrentUser 設置當前用戶
func (hv *HomeView) SetCurrentUser(user *models.User) {
    hv.currentUser = user
}

// startClock 啟動時鐘
func (hv *HomeView) startClock() {
    go func() {
        ticker := time.NewTicker(time.Second)
        defer ticker.Stop()

        for {
            select {
            case <-ticker.C:
                if hv.clockLabel != nil {
                    hv.clockLabel.SetText(time.Now().Format("2006-01-02 15:04:05"))
                }
            case <-hv.stopClock:
                return
            }
        }
    }()
}

// StopClock 停止時鐘
func (hv *HomeView) StopClock() {
    select {
    case hv.stopClock <- true:
    default:
    }
}

// Render 渲染首頁
func (hv *HomeView) Render() fyne.CanvasObject {
    // 建立歡迎訊息
    welcomeText := "歡迎來到系統首頁"
    if hv.currentUser != nil {
        welcomeText = fmt.Sprintf("歡迎，%s！", hv.currentUser.Username)
    }

    welcomeLabel := widget.NewLabel(welcomeText)
    welcomeLabel.Alignment = fyne.TextAlignCenter
    welcomeLabel.TextStyle = fyne.TextStyle{Bold: true}

    // 建立時鐘
    hv.clockLabel = widget.NewLabel(time.Now().Format("2006-01-02 15:04:05"))
    hv.clockLabel.Alignment = fyne.TextAlignCenter
    hv.clockLabel.TextStyle = fyne.TextStyle{Monospace: true}
    hv.startClock()

    // 建立系統資訊
    systemInfo := container.NewVBox(
        widget.NewLabel("系統資訊"),
        widget.NewSeparator(),
        widget.NewLabel("• 版本：1.0.0"),
        widget.NewLabel("• 框架：Fyne v2"),
        widget.NewLabel("• 語言：Go"),
        widget.NewLabel("• 模式：側邊欄導航"),
    )

    // 建立功能快捷方式
    shortcuts := container.NewVBox(
        widget.NewLabel("快捷功能"),
        widget.NewSeparator(),
        widget.NewButton("查看個人資料", func() {
            if hv.currentUser != nil {
                widget.ShowInformation("個人資料",
                    fmt.Sprintf("用戶名稱：%s\n電子郵件：%s\n角色：%s",
                        hv.currentUser.Username,
                        hv.currentUser.Email,
                        hv.currentUser.Role), nil)
            }
        }),
        widget.NewButton("系統統計", func() {
            widget.ShowInformation("系統統計",
                "• 在線用戶：3\n• 總訪問量：1,234\n• 系統運行時間：24小時", nil)
        }),
    )

    // 建立內容
    content := container.NewVBox(
        welcomeLabel,
        widget.NewSeparator(),
        hv.clockLabel,
        widget.NewSeparator(),
        container.NewHBox(
            container.NewPadded(systemInfo),
            widget.NewSeparator(),
            container.NewPadded(shortcuts),
        ),
    )

    return container.NewScroll(content)
}
```

### 4.3 設定頁面 `views/settings.go`

```go
package views

import (
    "fyne.io/fyne/v2"
    "fyne.io/fyne/v2/container"
    "fyne.io/fyne/v2/widget"
)

// SettingsView 設定頁面視圖
type SettingsView struct {
    onNavigate func(route string)
}

// NewSettingsView 建立新的設定視圖
func NewSettingsView() *SettingsView {
    return &SettingsView{}
}

// SetOnNavigate 設置導航回調
func (sv *SettingsView) SetOnNavigate(callback func(route string)) {
    sv.onNavigate = callback
}

// Render 渲染設定頁面
func (sv *SettingsView) Render() fyne.CanvasObject {
    title := widget.NewLabel("設定首頁")
    title.Alignment = fyne.TextAlignCenter
    title.TextStyle = fyne.TextStyle{Bold: true}

    description := widget.NewLabel("請選擇要進行的設定類型：")
    description.Alignment = fyne.TextAlignCenter

    // 建立設定選項
    memberSettingsCard := widget.NewCard("會員設定", "管理個人資料和偏好設定",
        widget.NewButton("進入會員設定", func() {
            if sv.onNavigate != nil {
                sv.onNavigate("/settings/member")
            }
        }),
    )

    systemSettingsCard := widget.NewCard("系統設定", "管理系統參數和配置",
        widget.NewButton("進入系統設定", func() {
            if sv.onNavigate != nil {
                sv.onNavigate("/settings/system")
            }
        }),
    )

    // 建立佈局
    cards := container.NewHBox(
        memberSettingsCard,
        systemSettingsCard,
    )

    content := container.NewVBox(
        title,
        widget.NewSeparator(),
        description,
        widget.NewSeparator(),
        cards,
    )

    return container.NewScroll(content)
}
```

### 4.4 會員設定頁面 `views/member_settings.go`

```go
package views

import (
    "fyne.io/fyne/v2"
    "fyne.io/fyne/v2/container"
    "fyne.io/fyne/v2/widget"
    "sidebar-navigation-app/models"
)

// MemberSettingsView 會員設定視圖
type MemberSettingsView struct {
    userService *models.UserService
    currentUser *models.User

    displayNameEntry      *widget.Entry
    emailEntry           *widget.Entry
    notificationCheck    *widget.Check
    themeSelect          *widget.Select
    languageSelect       *widget.Select
}

// NewMemberSettingsView 建立新的會員設定視圖
func NewMemberSettingsView(userService *models.UserService) *MemberSettingsView {
    return &MemberSettingsView{
        userService: userService,
    }
}

// SetCurrentUser 設置當前用戶
func (msv *MemberSettingsView) SetCurrentUser(user *models.User) {
    msv.currentUser = user
    msv.loadUserSettings()
}

// setupUI 設置用戶介面
func (msv *MemberSettingsView) setupUI() {
    msv.displayNameEntry = widget.NewEntry()
    msv.displayNameEntry.SetPlaceHolder("請輸入顯示名稱")

    msv.emailEntry = widget.NewEntry()
    msv.emailEntry.SetPlaceHolder("請輸入電子郵件")

    msv.notificationCheck = widget.NewCheck("啟用通知", nil)

    msv.themeSelect = widget.NewSelect([]string{"light", "dark"}, nil)
    msv.themeSelect.SetSelected("light")

    msv.languageSelect = widget.NewSelect([]string{"zh-TW", "en", "ja"}, nil)
    msv.languageSelect.SetSelected("zh-TW")
}

// loadUserSettings 載入用戶設定
func (msv *MemberSettingsView) loadUserSettings() {
    if msv.currentUser == nil {
        return
    }

    settings := msv.userService.GetUserSettings(msv.currentUser.ID)
    if settings != nil {
        if msv.displayNameEntry != nil {
            msv.displayNameEntry.SetText(settings.DisplayName)
        }
        if msv.emailEntry != nil {
            msv.emailEntry.SetText(settings.Email)
        }
        if msv.notificationCheck != nil {
            msv.notificationCheck.SetChecked(settings.NotificationEnabled)
        }
        if msv.themeSelect != nil {
            msv.themeSelect.SetSelected(settings.Theme)
        }
        if msv.languageSelect != nil {
            msv.languageSelect.SetSelected(settings.Language)
        }
    }
}

// saveSettings 儲存設定
func (msv *MemberSettingsView) saveSettings() {
    if msv.currentUser == nil {
        return
    }

    settings := &models.UserSettings{
        UserID:              msv.currentUser.ID,
        DisplayName:         msv.displayNameEntry.Text,
        Email:               msv.emailEntry.Text,
        NotificationEnabled: msv.notificationCheck.Checked,
        Theme:               msv.themeSelect.Selected,
        Language:            msv.languageSelect.Selected,
    }

    if err := msv.userService.UpdateUserSettings(msv.currentUser.ID, settings); err != nil {
        widget.ShowError(err, nil)
    } else {
        widget.ShowInformation("成功", "設定已儲存", nil)
    }
}

// Render 渲染會員設定頁面
func (msv *MemberSettingsView) Render() fyne.CanvasObject {
    msv.setupUI()
    msv.loadUserSettings()

    title := widget.NewLabel("會員設定")
    title.Alignment = fyne.TextAlignCenter
    title.TextStyle = fyne.TextStyle{Bold: true}

    // 建立表單
    form := container.NewVBox(
        widget.NewLabel("顯示名稱："),
        msv.displayNameEntry,
        widget.NewSeparator(),

        widget.NewLabel("電子郵件："),
        msv.emailEntry,
        widget.NewSeparator(),

        msv.notificationCheck,
        widget.NewSeparator(),

        widget.NewLabel("主題："),
        msv.themeSelect,
        widget.NewSeparator(),

        widget.NewLabel("語言："),
        msv.languageSelect,
        widget.NewSeparator(),

        container.NewHBox(
            widget.NewButton("儲存設定", msv.saveSettings),
            widget.NewButton("重設", func() {
                msv.loadUserSettings()
            }),
        ),
    )

    content := container.NewVBox(
        title,
        widget.NewSeparator(),
        form,
    )

    return container.NewScroll(content)
}
```

### 4.5 系統設定頁面 `views/system_settings.go`

```go
package views

import (
    "fyne.io/fyne/v2"
    "fyne.io/fyne/v2/container"
    "fyne.io/fyne/v2/widget"
)

// SystemSettingsView 系統設定視圖
type SystemSettingsView struct {
    maxUsersEntry    *widget.Entry
    sessionTimeoutEntry *widget.Entry
    debugModeCheck   *widget.Check
    logLevelSelect   *widget.Select
    backupEnabledCheck *widget.Check
}

// NewSystemSettingsView 建立新的系統設定視圖
func NewSystemSettingsView() *SystemSettingsView {
    return &SystemSettingsView{}
}

// setupUI 設置用戶介面
func (ssv *SystemSettingsView) setupUI() {
    ssv.maxUsersEntry = widget.NewEntry()
    ssv.maxUsersEntry.SetText("100")
    ssv.maxUsersEntry.SetPlaceHolder("最大用戶數")

    ssv.sessionTimeoutEntry = widget.NewEntry()
    ssv.sessionTimeoutEntry.SetText("30")
    ssv.sessionTimeoutEntry.SetPlaceHolder("會話超時（分鐘）")

    ssv.debugModeCheck = widget.NewCheck("啟用除錯模式", nil)

    ssv.logLevelSelect = widget.NewSelect([]string{"DEBUG", "INFO", "WARN", "ERROR"}, nil)
    ssv.logLevelSelect.SetSelected("INFO")

    ssv.backupEnabledCheck = widget.NewCheck("啟用自動備份", nil)
    ssv.backupEnabledCheck.SetChecked(true)
}

// saveSystemSettings 儲存系統設定
func (ssv *SystemSettingsView) saveSystemSettings() {
    // 這裡應該實作實際的儲存邏輯
    widget.ShowInformation("成功", "系統設定已儲存", nil)
}

// resetToDefaults 重設為預設值
func (ssv *SystemSettingsView) resetToDefaults() {
    ssv.maxUsersEntry.SetText("100")
    ssv.sessionTimeoutEntry.SetText("30")
    ssv.debugModeCheck.SetChecked(false)
    ssv.logLevelSelect.SetSelected("INFO")
    ssv.backupEnabledCheck.SetChecked(true)
}

// Render 渲染系統設定頁面
func (ssv *SystemSettingsView) Render() fyne.CanvasObject {
    ssv.setupUI()

    title := widget.NewLabel("系統設定")
    title.Alignment = fyne.TextAlignCenter
    title.TextStyle = fyne.TextStyle{Bold: true}

    // 用戶管理設定
    userManagementCard := widget.NewCard("用戶管理", "",
        container.NewVBox(
            widget.NewLabel("最大用戶數："),
            ssv.maxUsersEntry,
            widget.NewLabel("會話超時（分鐘）："),
            ssv.sessionTimeoutEntry,
        ),
    )

    // 系統設定
    systemCard := widget.NewCard("系統配置", "",
        container.NewVBox(
            ssv.debugModeCheck,
            widget.NewLabel("日誌等級："),
            ssv.logLevelSelect,
            ssv.backupEnabledCheck,
        ),
    )

    // 按鈕
    buttonsCard := widget.NewCard("操作", "",
        container.NewHBox(
            widget.NewButton("儲存設定", ssv.saveSystemSettings),
            widget.NewButton("重設預設", ssv.resetToDefaults),
            widget.NewButton("匯出設定", func() {
                widget.ShowInformation("匯出", "設定已匯出到 config.json", nil)
            }),
        ),
    )

    // 佈局
    content := container.NewVBox(
        title,
        widget.NewSeparator(),
        container.NewHBox(userManagementCard, systemCard),
        buttonsCard,
    )

    return container.NewScroll(content)
}
```

## 步驟五：建立路由器

### 5.1 側邊欄路由器 `router/sidebar_router.go`

```go
package router

import (
    "fyne.io/fyne/v2"
    "fyne.io/fyne/v2/container"
    "sidebar-navigation-app/components"
    "sidebar-navigation-app/models"
    "sidebar-navigation-app/views"
)

// SidebarRouter 側邊欄路由器
type SidebarRouter struct {
    userService       *models.UserService
    navigationService *models.NavigationService
    currentUser       *models.User

    // 組件
    sidebar      *components.Sidebar
    contentArea  *container.Scroll

    // 視圖
    homeView           *views.HomeView
    settingsView       *views.SettingsView
    memberSettingsView *views.MemberSettingsView
    systemSettingsView *views.SystemSettingsView

    // 狀態
    currentRoute string

    // 回調
    onLogout func()
}

// NewSidebarRouter 建立新的側邊欄路由器
func NewSidebarRouter(userService *models.UserService, currentUser *models.User) *SidebarRouter {
    router := &SidebarRouter{
        userService:       userService,
        navigationService: models.NewNavigationService(),
        currentUser:       currentUser,
    }

    router.setupViews()
    router.setupSidebar()
    router.setupContent()

    // 預設導航到首頁
    router.NavigateTo("/home")

    return router
}

// setupViews 設置所有視圖
func (sr *SidebarRouter) setupViews() {
    sr.homeView = views.NewHomeView(sr.userService)
    sr.homeView.SetCurrentUser(sr.currentUser)

    sr.settingsView = views.NewSettingsView()
    sr.settingsView.SetOnNavigate(sr.NavigateTo)

    sr.memberSettingsView = views.NewMemberSettingsView(sr.userService)
    sr.memberSettingsView.SetCurrentUser(sr.currentUser)

    sr.systemSettingsView = views.NewSystemSettingsView()
}

// setupSidebar 設置側邊欄
func (sr *SidebarRouter) setupSidebar() {
    sr.sidebar = components.NewSidebar(sr.navigationService)
    sr.sidebar.SetOnRouteChanged(sr.NavigateTo)
}

// setupContent 設置內容區域
func (sr *SidebarRouter) setupContent() {
    sr.contentArea = container.NewScroll(container.NewVBox())
}

// NavigateTo 導航到指定路由
func (sr *SidebarRouter) NavigateTo(route string) {
    sr.currentRoute = route
    sr.sidebar.SetCurrentRoute(route)

    var content fyne.CanvasObject

    switch route {
    case "/home":
        content = sr.homeView.Render()
    case "/settings":
        content = sr.settingsView.Render()
    case "/settings/member":
        content = sr.memberSettingsView.Render()
    case "/settings/system":
        content = sr.systemSettingsView.Render()
    default:
        content = sr.homeView.Render()
        sr.currentRoute = "/home"
        sr.sidebar.SetCurrentRoute("/home")
    }

    sr.contentArea.Content = content
    sr.contentArea.Refresh()
}

// Render 渲染側邊欄路由器
func (sr *SidebarRouter) Render() fyne.CanvasObject {
    // 建立頂部欄
    topBar := container.NewBorder(
        nil, nil,
        container.NewHBox(
            container.NewPadded(container.NewVBox(
                container.NewHBox(
                    container.NewWithoutLayout(),
                ),
            )),
        ),
        container.NewHBox(
            container.NewPadded(
                container.NewWithoutLayout(
                    container.NewHBox(
                        container.NewVBox(
                            container.NewWithoutLayout(),
                        ),
                    ),
                ),
            ),
        ),
        container.NewCenter(
            container.NewHBox(
                container.NewWithoutLayout(),
            ),
        ),
    )

    // 建立用戶資訊欄
    userInfoLabel := container.NewVBox(
        container.NewPadded(
            container.NewHBox(
                container.NewWithoutLayout(),
            ),
        ),
    )

    // 建立登出按鈕
    logoutButton := container.NewHBox(
        container.NewPadded(
            container.NewWithoutLayout(),
            ),
    )

    // 建立標題欄
    headerContent := container.NewBorder(
        nil, nil,
        userInfoLabel,
        logoutButton,
        topBar,
    )

    // 建立主要佈局
    sidebarContent := sr.sidebar.Render()

    mainContent := container.NewBorder(
        headerContent,
        nil,
        nil,
        nil,
        sr.contentArea,
    )

    // 建立分割視圖
    split := container.NewHSplit(
        sidebarContent,
        mainContent,
    )
    split.SetOffset(0.25) // 側邊欄佔 25% 寬度

    return split
}

// SetOnLogout 設置登出回調
func (sr *SidebarRouter) SetOnLogout(callback func()) {
    sr.onLogout = callback
}

// GetCurrentRoute 取得當前路由
func (sr *SidebarRouter) GetCurrentRoute() string {
    return sr.currentRoute
}

// Cleanup 清理資源
func (sr *SidebarRouter) Cleanup() {
    if sr.homeView != nil {
        sr.homeView.StopClock()
    }
}
```

### 5.2 應用路由器 `router/app_router.go`

```go
package router

import (
    "fmt"
    "fyne.io/fyne/v2"
    "fyne.io/fyne/v2/container"
    "sidebar-navigation-app/models"
    "sidebar-navigation-app/views"
)

// AppState 應用程式狀態
type AppState int

const (
    StateLogin AppState = iota
    StateMain
)

// AppRouter 應用程式路由器
type AppRouter struct {
    window      fyne.Window
    userService *models.UserService

    // 視圖
    loginView *views.LoginView

    // 路由器
    sidebarRouter *SidebarRouter

    // 狀態
    currentState AppState
    currentUser  *models.User

    // 容器
    contentStack *container.Stack
}

// NewAppRouter 建立新的應用路由器
func NewAppRouter(window fyne.Window) *AppRouter {
    router := &AppRouter{
        window:       window,
        userService:  models.NewUserService(),
        currentState: StateLogin,
    }

    router.setupViews()
    router.setupRoutes()

    return router
}

// setupViews 設置所有視圖
func (ar *AppRouter) setupViews() {
    ar.loginView = views.NewLoginView(ar.userService)
    ar.loginView.SetOnLoginSuccess(ar.handleLoginSuccess)

    ar.contentStack = container.NewStack()
}

// setupRoutes 設置路由
func (ar *AppRouter) setupRoutes() {
    ar.showLogin()
}

// handleLoginSuccess 處理登入成功
func (ar *AppRouter) handleLoginSuccess(user *models.User) {
    ar.currentUser = user
    ar.showMain()
}

// handleLogout 處理登出
func (ar *AppRouter) handleLogout() {
    // 清理資源
    if ar.sidebarRouter != nil {
        ar.sidebarRouter.Cleanup()
        ar.sidebarRouter = nil
    }

    ar.currentUser = nil
    ar.showLogin()
}

// showLogin 顯示登入頁面
func (ar *AppRouter) showLogin() {
    ar.currentState = StateLogin
    ar.window.SetTitle("用戶登入 - 側邊欄導航範例")

    ar.loginView.ClearForm()

    ar.contentStack.RemoveAll()
    ar.contentStack.Add(ar.loginView.Render())
    ar.contentStack.Refresh()
}

// showMain 顯示主應用
func (ar *AppRouter) showMain() {
    ar.currentState = StateMain
    ar.window.SetTitle(fmt.Sprintf("主應用 - %s - 側邊欄導航範例", ar.currentUser.Username))

    // 建立側邊欄路由器
    ar.sidebarRouter = NewSidebarRouter(ar.userService, ar.currentUser)
    ar.sidebarRouter.SetOnLogout(ar.handleLogout)

    // 建立頂部欄位
    topBar := container.NewBorder(
        nil, nil,
        container.NewWithoutLayout(
            container.NewHBox(
                container.NewPadded(
                    container.NewVBox(
                        container.NewWithoutLayout(),
                    ),
                ),
            ),
        ),
        container.NewHBox(
            container.NewPadded(
                container.NewHBox(
                    container.NewVBox(
                        container.NewWithoutLayout(
                            container.NewHBox(
                                container.NewVBox(
                                    container.NewPadded(
                                        container.NewVBox(
                                            container.NewHBox(
                                                container.NewWithoutLayout(),
                                            ),
                                        ),
                                    ),
                                ),
                            ),
                        ),
                    ),
                ),
            ),
        ),
    )

    // 建立主內容
    mainContent := container.NewBorder(
        topBar,
        nil,
        nil,
        nil,
        ar.sidebarRouter.Render(),
    )

    ar.contentStack.RemoveAll()
    ar.contentStack.Add(mainContent)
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
func (ar *AppRouter) GetCurrentUser() *models.User {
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
    "sidebar-navigation-app/router"
)

func main() {
    // 建立應用程式
    myApp := app.New()

    // 建立主視窗
    myWindow := myApp.NewWindow("側邊欄導航範例")
    myWindow.Resize(fyne.NewSize(1000, 700))
    myWindow.CenterOnScreen()

    // 建立應用路由器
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

### 1. 登入測試
- 使用測試帳號：`admin/admin123`、`user/user123`、`demo/demo123`
- 測試登入驗證功能

### 2. 側邊欄導航測試
- 測試首頁導航
- 測試設定頁面導航
- 測試子路由（會員設定、系統設定）

### 3. 子路由測試
- 從設定首頁導航到會員設定
- 從設定首頁導航到系統設定
- 測試側邊欄中的直接導航

### 4. 功能測試
- 測試會員設定的儲存功能
- 測試系統設定的配置功能
- 測試登出功能

## 程式碼重點說明

### 1. 雙層路由架構
- **第一層**：應用狀態路由（登入 ↔ 主應用）
- **第二層**：側邊欄導航路由（首頁、設定、子設定）

### 2. 側邊欄設計
- 支援層級化導航結構
- 支援展開/收合子項目
- 動態反映當前選中狀態

### 3. 狀態管理
- 用戶狀態集中管理
- 導航狀態自動同步
- 資源清理機制

### 4. 組件化設計
- 可重複使用的側邊欄組件
- 獨立的頁面視圖組件
- 清晰的職責分離

## 擴展建議

1. **麵包屑導航**：添加麵包屑顯示當前位置
2. **權限控制**：根據用戶角色顯示不同的導航項目
3. **搜尋功能**：添加側邊欄搜尋功能
4. **書籤功能**：支援常用頁面書籤
5. **響應式設計**：支援側邊欄收合/展開
6. **快捷鍵**：支援鍵盤快捷鍵導航

## 總結

這個範例展示了如何使用 Fyne 建立一個具有完整側邊欄導航系統的應用程式。透過雙層路由設計、組件化架構和清晰的狀態管理，程式碼具有良好的可維護性和擴展性。初學者可以在此基礎上學習複雜應用的架構設計原則。