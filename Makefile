.PHONY: run build clean

# Run the application without warnings
run:
	@go run cmd/native/main.go 2>&1 | grep -v "ld: warning: ignoring duplicate libraries"

# Build the application
build:
	@go build -o bin/native cmd/native/main.go

# Clean build artifacts
clean:
	@rm -rf bin/

# Install dependencies
deps:
	@go mod tidy