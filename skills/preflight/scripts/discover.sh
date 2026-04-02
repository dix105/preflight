#!/usr/bin/env bash
# discover.sh — Map a repo's structure, entry points, patterns, and contracts
# Usage: bash discover.sh /path/to/repo [output-file]
# Reads stack info from detect-stack.sh, outputs a structured map

set -euo pipefail

REPO_DIR="${1:-.}"
OUTPUT_FILE="${2:-/dev/stdout}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

if [ ! -d "$REPO_DIR" ]; then
  echo "ERROR: Directory not found: $REPO_DIR" >&2
  exit 1
fi

cd "$REPO_DIR"

# --- Detect stack first ---
STACK_INFO=$("$SCRIPT_DIR/detect-stack.sh" "$REPO_DIR" 2>/dev/null || echo "LANGUAGE=unknown")
eval "$STACK_INFO"

# --- Helper functions ---

find_excluding() {
  # Find files excluding common noise directories
  find . -type f "$@" \
    -not -path "*/node_modules/*" \
    -not -path "*/.git/*" \
    -not -path "*/dist/*" \
    -not -path "*/build/*" \
    -not -path "*/.next/*" \
    -not -path "*/__pycache__/*" \
    -not -path "*/venv/*" \
    -not -path "*/.venv/*" \
    -not -path "*/target/*" \
    -not -path "*/vendor/*" \
    2>/dev/null || true
}

count_files() {
  local ext="$1"
  find_excluding -name "*.$ext" | wc -l
}

# --- Start building the map ---

{
  echo "# Preflight Discovery Map"
  echo ""
  echo "**Repo:** $(basename "$(pwd)")"
  echo "**Generated:** $(date -u '+%Y-%m-%d %H:%M UTC')"
  echo ""

  # --- Stack ---
  echo "## Stack"
  echo "- **Language:** $LANGUAGE"
  echo "- **Framework:** $FRAMEWORK (v$FRAMEWORK_VERSION)"
  [ "$ROUTER" != "unknown" ] && echo "- **Router:** $ROUTER"
  echo "- **Package Manager:** $PACKAGE_MANAGER"
  echo "- **Build:** \`$BUILD_CMD\`"
  echo "- **Test:** \`$TEST_CMD\`"
  echo "- **Lint:** \`$LINT_CMD\`"
  echo ""

  # --- Existing Documentation ---
  echo "## Existing Documentation"
  if [ -f "README.md" ]; then
    echo "- ✅ README.md exists ($(wc -l < README.md) lines)"
  else
    echo "- ❌ No README.md"
  fi
  if [ -f "docs/ARCHITECTURE.md" ]; then
    echo "- ✅ docs/ARCHITECTURE.md exists ($(wc -l < docs/ARCHITECTURE.md) lines)"
  elif [ -f "ARCHITECTURE.md" ]; then
    echo "- ✅ ARCHITECTURE.md exists ($(wc -l < ARCHITECTURE.md) lines)"
  else
    echo "- ❌ No ARCHITECTURE.md"
  fi
  echo ""

  # --- Directory Structure ---
  echo "## Directory Structure (top 2 levels)"
  echo '```'
  find . -maxdepth 2 -type d \
    -not -path "*/node_modules*" \
    -not -path "*/.git*" \
    -not -path "*/dist*" \
    -not -path "*/.next*" \
    -not -path "*/__pycache__*" \
    -not -path "*/venv*" \
    -not -path "*/.venv*" \
    -not -path "*/target*" \
    -not -path "*/vendor*" \
    2>/dev/null | sort | head -60
  echo '```'
  echo ""

  # --- File Stats ---
  echo "## File Stats"
  case "$LANGUAGE" in
    typescript|javascript)
      echo "- TypeScript: $(count_files ts) .ts + $(count_files tsx) .tsx"
      echo "- JavaScript: $(count_files js) .js + $(count_files jsx) .jsx"
      echo "- CSS/SCSS: $(count_files css) .css + $(count_files scss) .scss"
      echo "- JSON: $(count_files json) .json"
      ;;
    python)
      echo "- Python: $(count_files py) .py"
      echo "- Templates: $(count_files html) .html"
      ;;
    go)
      echo "- Go: $(count_files go) .go"
      ;;
    rust)
      echo "- Rust: $(count_files rs) .rs"
      ;;
    ruby)
      echo "- Ruby: $(count_files rb) .rb"
      echo "- ERB: $(count_files erb) .erb"
      ;;
    php)
      echo "- PHP: $(count_files php) .php"
      echo "- Blade: $(find_excluding -name "*.blade.php" | wc -l) .blade.php"
      ;;
  esac
  echo ""

  # --- Entry Points ---
  echo "## Entry Points"
  case "$FRAMEWORK" in
    nextjs)
      echo "### Pages (App Router)" 
      find_excluding \( -name "page.tsx" -o -name "page.ts" -o -name "page.jsx" -o -name "page.js" \) | sort | head -40
      echo ""
      echo "### API Routes"
      find_excluding \( -name "route.tsx" -o -name "route.ts" -o -name "route.js" \) | sort | head -30
      echo ""
      echo "### Layouts"
      find_excluding \( -name "layout.tsx" -o -name "layout.ts" \) | sort | head -15
      ;;
    react|react-vite)
      echo "### Components"
      find_excluding -name "*.tsx" -o -name "*.jsx" | grep -iE "(page|view|screen|app)\." | sort | head -30
      ;;
    express|fastify|hono)
      echo "### Route Files"
      find_excluding \( -name "*route*" -o -name "*router*" -o -name "*controller*" \) | sort | head -30
      ;;
    django)
      echo "### URL Configs"
      find_excluding -name "urls.py" | sort | head -20
      echo ""
      echo "### Views"
      find_excluding -name "views.py" | sort | head -20
      echo ""
      echo "### Models"
      find_excluding -name "models.py" | sort | head -20
      ;;
    fastapi|flask)
      echo "### Route Files"
      find_excluding \( -name "main.py" -o -name "routes*.py" -o -name "router*.py" -o -name "app.py" \) | sort | head -20
      ;;
    rails)
      echo "### Routes"
      [ -f "config/routes.rb" ] && echo "config/routes.rb"
      echo ""
      echo "### Controllers"
      find_excluding -path "*/controllers/*" -name "*.rb" | sort | head -20
      ;;
    go|rust)
      echo "### Main / Entry"
      find_excluding -name "main.go" -o -name "main.rs" | sort | head -10
      echo ""
      echo "### Handlers"
      find_excluding \( -name "*handler*" -o -name "*route*" -o -name "*controller*" \) | sort | head -20
      ;;
    *)
      echo "### All source files (top 30)"
      find_excluding \( -name "*.ts" -o -name "*.js" -o -name "*.py" -o -name "*.go" -o -name "*.rs" -o -name "*.rb" -o -name "*.php" \) | sort | head -30
      ;;
  esac
  echo ""

  # --- Shared Patterns (REUSE THESE) ---
  echo "## Shared Patterns (REUSE THESE)"
  
  case "$LANGUAGE" in
    typescript|javascript)
      echo "### Hooks"
      find_excluding \( -name "use*.ts" -o -name "use*.tsx" -o -name "use*.js" \) | sort | head -20
      echo ""
      echo "### Utilities / Helpers"
      find_excluding -path "*/utils/*" -o -path "*/helpers/*" -o -path "*/lib/*" | \
        grep -vE "node_modules|\.git|dist|\.next" | sort | head -20
      echo ""
      echo "### Services / API Clients"
      find_excluding \( -name "*service*" -o -name "*client*" -o -name "*api*" \) | \
        grep -vE "node_modules" | sort | head -20
      ;;
    python)
      echo "### Utilities"
      find_excluding \( -path "*/utils/*" -o -path "*/helpers/*" -o -name "utils.py" -o -name "helpers.py" \) | sort | head -20
      echo ""
      echo "### Services"
      find_excluding \( -name "*service*" -o -name "*client*" \) | sort | head -20
      ;;
    *)
      echo "### Shared Code"
      find_excluding -type d \( -name "utils" -o -name "helpers" -o -name "lib" -o -name "shared" -o -name "common" \) | sort | head -15
      ;;
  esac
  echo ""

  # --- API Contracts / Types ---
  echo "## API Contracts / Types"
  case "$LANGUAGE" in
    typescript|javascript)
      find_excluding \( -name "*.types.*" -o -name "*.dto.*" -o -name "*.schema.*" -o -name "*.interface.*" \) | sort | head -20
      echo ""
      echo "### Type directories"
      find . -type d \( -name "types" -o -name "interfaces" -o -name "schemas" -o -name "dto" \) \
        -not -path "*/node_modules/*" -not -path "*/.git/*" 2>/dev/null | sort | head -10
      ;;
    python)
      find_excluding \( -name "schemas.py" -o -name "serializers.py" -o -name "types.py" -o -name "models.py" \) | sort | head -20
      ;;
    go)
      find_excluding \( -name "types.go" -o -name "models.go" -o -name "dto.go" \) | sort | head -20
      ;;
    rust)
      find_excluding \( -name "types.rs" -o -name "models.rs" \) | sort | head -20
      ;;
    *)
      echo "(no type detection for $LANGUAGE)"
      ;;
  esac
  echo ""

  # --- Config / Environment ---
  echo "## Config / Environment"
  for f in .env.example .env.local.example .env.development .env.production; do
    [ -f "$f" ] && echo "- $f"
  done
  [ -f ".env" ] && echo "- ⚠️ .env exists (DO NOT commit secrets)"
  [ -f "docker-compose.yml" ] || [ -f "docker-compose.yaml" ] && echo "- docker-compose found"
  [ -f "Dockerfile" ] && echo "- Dockerfile found"
  [ -f ".github/workflows" ] && echo "- GitHub Actions found"
  find . -maxdepth 2 -name "*.config.*" -not -path "*/node_modules/*" 2>/dev/null | sort | head -10
  echo ""

  # --- Tests ---
  echo "## Test Coverage"
  case "$LANGUAGE" in
    typescript|javascript)
      TEST_FILES=$(find_excluding \( -name "*.test.*" -o -name "*.spec.*" -o -path "*/__tests__/*" \) | wc -l)
      echo "- Test files found: $TEST_FILES"
      find_excluding \( -name "*.test.*" -o -name "*.spec.*" \) | sort | head -20
      ;;
    python)
      TEST_FILES=$(find_excluding \( -name "test_*.py" -o -name "*_test.py" -o -path "*/tests/*" \) | wc -l)
      echo "- Test files found: $TEST_FILES"
      find_excluding \( -name "test_*.py" -o -name "*_test.py" \) | sort | head -20
      ;;
    go)
      TEST_FILES=$(find_excluding -name "*_test.go" | wc -l)
      echo "- Test files found: $TEST_FILES"
      ;;
    rust)
      TEST_FILES=$(grep -rl "#\[cfg(test)\]\|#\[test\]" --include="*.rs" . 2>/dev/null | wc -l)
      echo "- Files with tests: $TEST_FILES"
      ;;
    *)
      echo "- (no test detection for $LANGUAGE)"
      ;;
  esac
  echo ""

  # --- Potential Dead Files ---
  echo "## ⚠️ Potential Dead Files"
  echo "(Files with 'old', 'backup', 'deprecated', 'unused' in name)"
  find_excluding \( -iname "*old*" -o -iname "*backup*" -o -iname "*deprecated*" -o -iname "*unused*" -o -iname "*.bak" \) | sort | head -15
  echo ""

  echo "---"
  echo "*Map complete. Use this to guide your implementation.*"

} > "$OUTPUT_FILE"

if [ "$OUTPUT_FILE" != "/dev/stdout" ]; then
  echo "Discovery map written to: $OUTPUT_FILE" >&2
fi
