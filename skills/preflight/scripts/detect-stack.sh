#!/usr/bin/env bash
# detect-stack.sh — Auto-detect language, framework, and tooling for a repo
# Usage: bash detect-stack.sh /path/to/repo
# Output: KEY=VALUE pairs to stdout

set -euo pipefail

REPO_DIR="${1:-.}"

if [ ! -d "$REPO_DIR" ]; then
  echo "ERROR: Directory not found: $REPO_DIR" >&2
  exit 1
fi

cd "$REPO_DIR"

# --- Defaults ---
LANGUAGE="unknown"
FRAMEWORK="unknown"
FRAMEWORK_VERSION="unknown"
ROUTER="unknown"
PACKAGE_MANAGER="unknown"
BUILD_CMD="unknown"
TEST_CMD="unknown"
LINT_CMD="unknown"
ENTRY_PATTERN="unknown"

# --- Language Detection ---

if [ -f "package.json" ]; then
  # Check for TypeScript
  if [ -f "tsconfig.json" ] || grep -q '"typescript"' package.json 2>/dev/null; then
    LANGUAGE="typescript"
  else
    LANGUAGE="javascript"
  fi

  # Package manager
  if [ -f "pnpm-lock.yaml" ]; then
    PACKAGE_MANAGER="pnpm"
  elif [ -f "yarn.lock" ]; then
    PACKAGE_MANAGER="yarn"
  elif [ -f "bun.lockb" ] || [ -f "bun.lock" ]; then
    PACKAGE_MANAGER="bun"
  elif [ -f "package-lock.json" ]; then
    PACKAGE_MANAGER="npm"
  else
    PACKAGE_MANAGER="npm"
  fi

  # Framework detection from dependencies
  DEPS=$(cat package.json)

  if echo "$DEPS" | grep -q '"next"'; then
    FRAMEWORK="nextjs"
    FRAMEWORK_VERSION=$(echo "$DEPS" | grep -o '"next": *"[^"]*"' | grep -o '[0-9][^"]*' | head -1)

    # Router detection
    if [ -d "app" ] && find app -name "page.*" -print -quit 2>/dev/null | grep -q .; then
      ROUTER="app-router"
      ENTRY_PATTERN="app/**/page.{ts,tsx,js,jsx}"
    elif [ -d "pages" ]; then
      ROUTER="pages-router"
      ENTRY_PATTERN="pages/**/*.{ts,tsx,js,jsx}"
    elif [ -d "src/app" ] && find src/app -name "page.*" -print -quit 2>/dev/null | grep -q .; then
      ROUTER="app-router"
      ENTRY_PATTERN="src/app/**/page.{ts,tsx,js,jsx}"
    elif [ -d "src/pages" ]; then
      ROUTER="pages-router"
      ENTRY_PATTERN="src/pages/**/*.{ts,tsx,js,jsx}"
    fi

  elif echo "$DEPS" | grep -q '"react"' && ! echo "$DEPS" | grep -q '"next"'; then
    # React without Next.js (CRA, Vite, etc.)
    if echo "$DEPS" | grep -q '"vite"'; then
      FRAMEWORK="react-vite"
    else
      FRAMEWORK="react"
    fi
    FRAMEWORK_VERSION=$(echo "$DEPS" | grep -o '"react": *"[^"]*"' | grep -o '[0-9][^"]*' | head -1)
    ENTRY_PATTERN="src/**/*.{ts,tsx,js,jsx}"

  elif echo "$DEPS" | grep -q '"vue"'; then
    FRAMEWORK="vue"
    FRAMEWORK_VERSION=$(echo "$DEPS" | grep -o '"vue": *"[^"]*"' | grep -o '[0-9][^"]*' | head -1)
    ENTRY_PATTERN="src/**/*.vue"

  elif echo "$DEPS" | grep -q '"svelte"'; then
    FRAMEWORK="svelte"
    FRAMEWORK_VERSION=$(echo "$DEPS" | grep -o '"svelte": *"[^"]*"' | grep -o '[0-9][^"]*' | head -1)
    ENTRY_PATTERN="src/**/*.svelte"

  elif echo "$DEPS" | grep -q '"express"'; then
    FRAMEWORK="express"
    FRAMEWORK_VERSION=$(echo "$DEPS" | grep -o '"express": *"[^"]*"' | grep -o '[0-9][^"]*' | head -1)
    ENTRY_PATTERN="src/**/*.{ts,js}"

  elif echo "$DEPS" | grep -q '"fastify"'; then
    FRAMEWORK="fastify"
    FRAMEWORK_VERSION=$(echo "$DEPS" | grep -o '"fastify": *"[^"]*"' | grep -o '[0-9][^"]*' | head -1)
    ENTRY_PATTERN="src/**/*.{ts,js}"

  elif echo "$DEPS" | grep -q '"hono"'; then
    FRAMEWORK="hono"
    FRAMEWORK_VERSION=$(echo "$DEPS" | grep -o '"hono": *"[^"]*"' | grep -o '[0-9][^"]*' | head -1)
    ENTRY_PATTERN="src/**/*.{ts,js}"
  fi

  # Build/test/lint commands from scripts
  if echo "$DEPS" | grep -q '"build"'; then
    BUILD_CMD="${PACKAGE_MANAGER} run build"
  fi
  if echo "$DEPS" | grep -q '"test"'; then
    TEST_CMD="${PACKAGE_MANAGER} run test"
  elif echo "$DEPS" | grep -q '"vitest"'; then
    TEST_CMD="${PACKAGE_MANAGER} run test"
  fi
  if echo "$DEPS" | grep -q '"lint"'; then
    LINT_CMD="${PACKAGE_MANAGER} run lint"
  fi

  # Test runner detection
  if echo "$DEPS" | grep -q '"vitest"'; then
    TEST_RUNNER="vitest"
  elif echo "$DEPS" | grep -q '"jest"'; then
    TEST_RUNNER="jest"
  elif echo "$DEPS" | grep -q '"mocha"'; then
    TEST_RUNNER="mocha"
  else
    TEST_RUNNER="unknown"
  fi

elif [ -f "pyproject.toml" ] || [ -f "requirements.txt" ] || [ -f "setup.py" ] || [ -f "Pipfile" ]; then
  LANGUAGE="python"

  # Package manager
  if [ -f "poetry.lock" ]; then
    PACKAGE_MANAGER="poetry"
  elif [ -f "Pipfile.lock" ]; then
    PACKAGE_MANAGER="pipenv"
  elif [ -f "uv.lock" ]; then
    PACKAGE_MANAGER="uv"
  else
    PACKAGE_MANAGER="pip"
  fi

  # Framework detection
  ALL_DEPS=""
  [ -f "requirements.txt" ] && ALL_DEPS=$(cat requirements.txt 2>/dev/null)
  [ -f "pyproject.toml" ] && ALL_DEPS="$ALL_DEPS $(cat pyproject.toml 2>/dev/null)"

  if echo "$ALL_DEPS" | grep -qi "django"; then
    FRAMEWORK="django"
    ENTRY_PATTERN="**/urls.py **/views.py **/models.py"
    BUILD_CMD="python manage.py check"
    TEST_CMD="python manage.py test"
  elif echo "$ALL_DEPS" | grep -qi "fastapi"; then
    FRAMEWORK="fastapi"
    ENTRY_PATTERN="**/main.py **/routes*.py **/router*.py"
    BUILD_CMD="python -m py_compile"
    TEST_CMD="pytest"
  elif echo "$ALL_DEPS" | grep -qi "flask"; then
    FRAMEWORK="flask"
    ENTRY_PATTERN="**/app.py **/routes*.py"
    BUILD_CMD="python -m py_compile"
    TEST_CMD="pytest"
  else
    FRAMEWORK="python-generic"
    ENTRY_PATTERN="**/main.py **/__main__.py"
    BUILD_CMD="python -m py_compile"
    TEST_CMD="pytest"
  fi

  LINT_CMD="ruff check ."
  TEST_RUNNER="pytest"

elif [ -f "Cargo.toml" ]; then
  LANGUAGE="rust"
  FRAMEWORK="rust"
  PACKAGE_MANAGER="cargo"
  BUILD_CMD="cargo build"
  TEST_CMD="cargo test"
  LINT_CMD="cargo clippy"
  ENTRY_PATTERN="src/main.rs src/lib.rs"
  TEST_RUNNER="cargo-test"

elif [ -f "go.mod" ]; then
  LANGUAGE="go"
  FRAMEWORK="go"
  PACKAGE_MANAGER="go"
  BUILD_CMD="go build ./..."
  TEST_CMD="go test ./..."
  LINT_CMD="go vet ./..."
  ENTRY_PATTERN="**/main.go **/*handler*.go **/*route*.go"
  TEST_RUNNER="go-test"

elif [ -f "Gemfile" ]; then
  LANGUAGE="ruby"
  PACKAGE_MANAGER="bundler"

  if grep -q "rails" Gemfile 2>/dev/null; then
    FRAMEWORK="rails"
    BUILD_CMD="bundle exec rails db:migrate:status"
    TEST_CMD="bundle exec rspec"
    LINT_CMD="bundle exec rubocop"
    ENTRY_PATTERN="app/controllers/**/*.rb app/models/**/*.rb config/routes.rb"
  else
    FRAMEWORK="ruby-generic"
    BUILD_CMD="ruby -c"
    TEST_CMD="bundle exec rspec"
    LINT_CMD="bundle exec rubocop"
    ENTRY_PATTERN="lib/**/*.rb"
  fi
  TEST_RUNNER="rspec"

elif [ -f "composer.json" ]; then
  LANGUAGE="php"
  PACKAGE_MANAGER="composer"

  if grep -q "laravel" composer.json 2>/dev/null; then
    FRAMEWORK="laravel"
    BUILD_CMD="php artisan config:cache"
    TEST_CMD="php artisan test"
    ENTRY_PATTERN="routes/**/*.php app/Http/Controllers/**/*.php"
  else
    FRAMEWORK="php-generic"
    BUILD_CMD="php -l"
    TEST_CMD="vendor/bin/phpunit"
    ENTRY_PATTERN="src/**/*.php"
  fi
  LINT_CMD="vendor/bin/phpstan analyse"
  TEST_RUNNER="phpunit"
fi

# --- Output ---
echo "LANGUAGE=$LANGUAGE"
echo "FRAMEWORK=$FRAMEWORK"
echo "FRAMEWORK_VERSION=$FRAMEWORK_VERSION"
echo "ROUTER=$ROUTER"
echo "PACKAGE_MANAGER=$PACKAGE_MANAGER"
echo "BUILD_CMD=$BUILD_CMD"
echo "TEST_CMD=$TEST_CMD"
echo "LINT_CMD=$LINT_CMD"
echo "ENTRY_PATTERN=$ENTRY_PATTERN"
[ -n "${TEST_RUNNER:-}" ] && echo "TEST_RUNNER=$TEST_RUNNER"
