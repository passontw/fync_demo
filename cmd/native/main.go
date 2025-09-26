package main

import (
	"fyne.io/fyne/v2"
	"fyne.io/fyne/v2/app"
	"fyne.io/fyne/v2/container"
	"fyne.io/fyne/v2/widget"
)

func main() {
	myApp := app.New()
	myWindow := myApp.NewWindow("Hello World")
	myWindow.Resize(fyne.Size{Width: 400, Height: 300})

	hello := widget.NewLabel("Hello Fyne!")
	hello.Alignment = fyne.TextAlignCenter

	content := container.NewCenter(hello)
	myWindow.SetContent(content)

	myWindow.ShowAndRun()
}