.PHONY: help test proto build-binaries

help:
	@echo "Available targets:"
	@echo "  test           - Run pytest suite"
	@echo "  proto          - Regenerate Python bindings from vendored .proto files"
	@echo "  build-binaries - Build Nuitka onefile binaries (requires nuitka)"
	@echo "  vuln-scan      - Scan uv.lock for known vulnerabilities (requires osv-scanner)"
	@echo "  deps-outdated  - List dependencies behind their latest published version"

test:
	uv run pytest -v

proto:
	./scripts/generate_proto.sh

# Build matrix: linux-x64, linux-arm64, darwin-arm64, windows-x64 (future-ready)
# Requires: pip install nuitka
build-binaries:
	@echo "Building Nuitka onefile binaries..."
	mkdir -p dist
	# linux-x64 (native on Linux x86_64)
	python -m nuitka --standalone --onefile \
		--output-filename=criteria-adapter-sdk-linux-x64 \
		--output-dir=dist \
		src/criteria_adapter_sdk/__main__.py
	# linux-arm64 (cross-compilation or run on arm64 host)
	@echo "linux-arm64: build on an arm64 host or use cross-compilation flags"
	# darwin-arm64 (requires macOS arm64 host)
	@echo "darwin-arm64: build on an Apple Silicon macOS host"
	# windows-x64 (future-ready; requires Windows host or MinGW cross toolchain)
	@echo "windows-x64: future-ready target (requires Windows host or cross toolchain)"

# --- Security (WS49) ----------------------------------------------------------
.PHONY: vuln-scan
vuln-scan: ## Scan for known vulnerabilities (osv-scanner; reads uv.lock). Requires osv-scanner on PATH.
	osv-scanner scan source --config=osv-scanner.toml --lockfile=uv.lock

# --- Dependency freshness (mirrors the non-blocking CI deps-report) -----------
.PHONY: deps-outdated
deps-outdated: ## List outdated dependencies (uv pip list --outdated). Requires uv.
	uv sync --all-extras --dev || true
	uv pip list --outdated
