#!/bin/bash

# Run the Fyne application without showing linker warnings
echo "Running Fyne application..."
go run cmd/native/main.go 2> >(grep -v "ld: warning: ignoring duplicate libraries" >&2)