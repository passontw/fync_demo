package main

import (
	"context"
	"embed"
	"fmt"
	"time"

	"github.com/wailsapp/wails/v2"
	"github.com/wailsapp/wails/v2/pkg/options"
	"github.com/wailsapp/wails/v2/pkg/options/assetserver"
)

//go:embed all:frontend
var assets embed.FS

// App struct
type App struct {
	ctx context.Context
}

// NewApp creates a new App application struct
func NewApp() *App {
	return &App{}
}

// OnStartup is called when the app starts up, you can use this to
// initialize your application
func (a *App) OnStartup(ctx context.Context) {
	a.ctx = ctx
	fmt.Println("Wails Hello World application started!")
}

// Greet returns a greeting for the given name
func (a *App) Greet(name string) string {
	return fmt.Sprintf("Hello %s, It's show time!", name)
}

// GetTime returns the current time
func (a *App) GetTime() string {
	return time.Now().Format("2006-01-02 15:04:05")
}

// GetMessage returns a welcome message
func (a *App) GetMessage() string {
	return "歡迎使用 Wails + Go + HTML 混合應用程式！"
}

// Calculate performs a simple calculation
func (a *App) Calculate(a1, a2 int, operation string) int {
	switch operation {
	case "+":
		return a1 + a2
	case "-":
		return a1 - a2
	case "*":
		return a1 * a2
	case "/":
		if a2 != 0 {
			return a1 / a2
		}
		return 0
	default:
		return 0
	}
}

func main() {
	// Create an instance of the app structure
	app := NewApp()

	// Create application with options
	err := wails.Run(&options.App{
		Title:  "Fyne Demo - Wails Hello World",
		Width:  1024,
		Height: 768,
		AssetServer: &assetserver.Options{
			Assets: assets,
		},
		BackgroundColour: &options.RGBA{R: 27, G: 38, B: 54, A: 1},
		OnStartup:        app.OnStartup,
	})

	if err != nil {
		println("Error:", err.Error())
	}
}