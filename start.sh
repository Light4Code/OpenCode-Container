#!/usr/bin/env bash
# DevKit — CLI launcher for OpenCode Local (Ollama + Qwen3.6)
# Validates host Ollama, pulls missing models, provisions auth, builds + launches container.
# Usage: ./start.sh [OPTIONS] [SOURCE_DIR]
set -euo pipefail

BASE_IMAGE_NAME="devkit-opencode"
IMAGE_NAME=""
CONTAINER_NAME=""
CONTAINER_NAME_OVERRIDE=""
WORKSPACE_DIR="/workspaces/project"
SOURCE_DIR=""
EXTRA_ENVS=()
BUILD_ONLY=false
SKIP_MODEL_PULL=false

# Qwen3.6 model to ensure is available
REQUIRED_MODELS=("qwen3.6:35b")
PRIMARY_MODEL="qwen3.6:35b"

# Ollama host endpoint
OLLAMA_HOST="${OLLAMA_HOST:-http://localhost:11434}"

usage() {
	cat <<EOF
DevKit — OpenCode Local (Ollama + Qwen3.6)

Usage:
  ./start.sh [OPTIONS] [SOURCE_DIR]

Arguments:
  SOURCE_DIR    Path to your source code directory to mount (default: current directory)

Options:
  -e KEY=VAL    Pass extra environment variables to the container (repeatable)
  -b, --build   Build the image only, don't start a container
  -n, --name    Override the container name (default: devkit-opencode-<project>)
  -s, --skip-pull  Skip model pull check (faster start if models already downloaded)
  -h, --help    Show this help message

Prerequisites:
  - Podman 5.0+
  - Ollama running on macOS host (brew install ollama && ollama serve)

Examples:
  ./start.sh                   # mount current directory
  ./start.sh ~/my-project      # mount a specific project
  ./start.sh --skip-pull       # skip model validation (faster)
  ./start.sh --build           # build image only
EOF
}

# --- Argument parsing ---
while [[ $# -gt 0 ]]; do
	case "$1" in
	-h | --help)
		usage
		exit 0
		;;
	-e)
		EXTRA_ENVS+=("-e" "$2")
		shift 2
		;;
	-b | --build)
		BUILD_ONLY=true
		shift
		;;
	-n | --name)
		CONTAINER_NAME_OVERRIDE="$2"
		shift 2
		;;
	-s | --skip-pull)
		SKIP_MODEL_PULL=true
		shift
		;;
	-*)
		echo "Unknown option: $1" >&2
		usage
		exit 1
		;;
	*)
		SOURCE_DIR="$1"
		shift
		;;
	esac
done

# Default to current directory
if [[ -z "$SOURCE_DIR" ]]; then
	SOURCE_DIR="$(pwd)"
fi

# --- Step 1: Validate Ollama on host ---
echo "🔍 Checking Ollama on host..."

if ! curl -sf "${OLLAMA_HOST}/api/tags" >/dev/null 2>&1; then
	echo ""
	echo "❌ Ollama is not running at ${OLLAMA_HOST}"
	echo ""
	echo "   To install and start Ollama:"
	echo "     brew install ollama"
	echo "     ollama serve"
	echo ""
	echo "   Or if already installed, just start it:"
	echo "     ollama serve"
	echo ""
	echo "   To use a custom Ollama host:"
	echo "     OLLAMA_HOST=http://192.168.1.100:11434 ./opencode-local/start.sh"
	echo ""
	exit 1
fi
echo "   ✅ Ollama is running at ${OLLAMA_HOST}"

# --- Step 2: Pull Qwen3.6 model ---
if [[ "$SKIP_MODEL_PULL" == false ]]; then
	echo ""
	echo "📦 Checking Qwen3.6 model..."

	AVAILABLE_MODELS=$(curl -sf "${OLLAMA_HOST}/api/tags" | jq -r '.models[].name' 2>/dev/null || echo "")

	for model in "${REQUIRED_MODELS[@]}"; do
		# Check for exact match or match without tag suffix
		if echo "$AVAILABLE_MODELS" | grep -qE "^${model}$|^${model}:"; then
			echo "   ✅ ${model} — already pulled"
		else
			echo "   ⬇️  ${model} — pulling (this may take a while on first run)..."
			ollama pull "$model"
			echo "   ✅ ${model} — ready"
		fi
	done
else
	echo "   ⏭️  Skipping model pull check (--skip-pull)"
fi

# --- Step 3: Provision auth ---
OPENCODE_DATA_DIR="${XDG_DATA_HOME:-${HOME}/.local/share}/opencode-devkit"
AUTH_FILE="${OPENCODE_DATA_DIR}/auth.json"
mkdir -p "${OPENCODE_DATA_DIR}"

if [[ ! -f "$AUTH_FILE" ]]; then
	echo ""
	echo "🔑 Provisioning OpenCode auth for Ollama..."
	cat > "$AUTH_FILE" <<'AUTHEOF'
{
  "ollama": {
    "type": "api",
    "key": "ollama"
  }
}
AUTHEOF
	echo "   ✅ Created ${AUTH_FILE}"
fi

# --- Resolve paths and names ---
# Reads git config in priority order: local repo → global → system.
GIT_USER_NAME="${GIT_AUTHOR_NAME:-$(git -C "$SOURCE_DIR" config user.name 2>/dev/null || true)}"
GIT_USER_EMAIL="${GIT_AUTHOR_EMAIL:-$(git -C "$SOURCE_DIR" config user.email 2>/dev/null || true)}"

if [[ -z "$GIT_USER_NAME" || -z "$GIT_USER_EMAIL" ]]; then
	echo ""
	echo "⚠️  Git identity not found. Commits will use default identity."
	echo "   Fix: git config user.name \"Your Name\"        # local repo (preferred)"
	echo "         git config user.email \"you@example.com\" # local repo (preferred)"
	echo "   or globally: git config --global user.name / user.email"
fi

SOURCE_DIR="$(cd "$SOURCE_DIR" && pwd)"
PROJECT_NAME="$(basename "$SOURCE_DIR" | tr '[:upper:]' '[:lower:]')"
WORKSPACE_DIR="/workspaces/${PROJECT_NAME}"

IMAGE_NAME="${BASE_IMAGE_NAME}-${PROJECT_NAME}"
CONTAINER_NAME="${CONTAINER_NAME_OVERRIDE:-${BASE_IMAGE_NAME}-${PROJECT_NAME}}"
NPM_CACHE_VOLUME="${BASE_IMAGE_NAME}-${PROJECT_NAME}-npm-cache"
NODE_MODULES_VOLUME="${BASE_IMAGE_NAME}-${PROJECT_NAME}-node-modules"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

echo ""
echo "🔧 DevKit — OpenCode Local (Ollama + Qwen3.6)"
echo "   Project:   ${PROJECT_NAME}"
echo "   Source:    ${SOURCE_DIR}"
echo "   Workspace: ${WORKSPACE_DIR}"
echo "   Image:     ${IMAGE_NAME}"
echo "   Ollama:    ${OLLAMA_HOST}"
echo "   Model:     ${PRIMARY_MODEL}"
echo ""

# --- Step 7: Build container ---
echo "📦 Building container image: ${IMAGE_NAME}..."
podman build \
	-t "${IMAGE_NAME}" \
	--build-arg USER_UID="$(id -u)" \
	--build-arg USER_GID="$(id -g)" \
	-f "${SCRIPT_DIR}/Container/Dockerfile" \
	"${SCRIPT_DIR}/Container"

if [[ "$BUILD_ONLY" == true ]]; then
	echo "✅ Image built successfully: ${IMAGE_NAME}"
	exit 0
fi

# Remove existing container
podman rm -f "${CONTAINER_NAME}" 2>/dev/null || true

# --- Step 8: Launch container ---
echo ""
echo "🚀 Starting container: ${CONTAINER_NAME}..."
exec podman run -it --rm \
	--name "${CONTAINER_NAME}" \
	--userns=keep-id \
	--security-opt=label=disable \
	--tmpfs /tmp:rw,size=1G,mode=1777 \
	-v "${SOURCE_DIR}:${WORKSPACE_DIR}" \
	-v "${OPENCODE_DATA_DIR}:/home/vscode/.local/share/opencode" \
	-v "${NPM_CACHE_VOLUME}:/home/vscode/.npm" \
	-v "${NODE_MODULES_VOLUME}:${WORKSPACE_DIR}/node_modules" \
	-e "HOME=/home/vscode" \
	-e "GIT_AUTHOR_NAME=${GIT_USER_NAME:-}" \
	-e "GIT_AUTHOR_EMAIL=${GIT_USER_EMAIL:-}" \
	-e "GIT_COMMITTER_NAME=${GIT_USER_NAME:-}" \
	-e "GIT_COMMITTER_EMAIL=${GIT_USER_EMAIL:-}" \
	"${EXTRA_ENVS[@]+"${EXTRA_ENVS[@]}"}" \
	-w "${WORKSPACE_DIR}" \
	"${IMAGE_NAME}" \
	bash -c "if [ -n \"\$GIT_AUTHOR_NAME\" ]; then git config --global user.name \"\$GIT_AUTHOR_NAME\"; fi; if [ -n \"\$GIT_AUTHOR_EMAIL\" ]; then git config --global user.email \"\$GIT_AUTHOR_EMAIL\"; fi; if git -C \"\$PWD\" rev-parse --git-dir >/dev/null 2>&1; then git -C \"\$PWD\" config core.fsmonitor false 2>/dev/null || true; fi; echo ''; echo '✅ OpenCode Local ready!'; echo '   Run: opencode'; echo '   Model: ${PRIMARY_MODEL} (Qwen3.6 35B via Ollama)'; echo '   Switch models in OpenCode TUI: /models'; if [ -n \"\$GIT_AUTHOR_NAME\" ] && [ -n \"\$GIT_AUTHOR_EMAIL\" ]; then echo \"   Git: \$GIT_AUTHOR_NAME <\$GIT_AUTHOR_EMAIL>\"; else echo '   Git: ⚠️  no identity configured'; fi; echo ''; exec bash"
