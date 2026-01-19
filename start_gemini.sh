#!/bin/bash
cd "$(dirname "$0")"

echo ""
echo "========================================"
echo "  Autonomous Coding Agent (Gemini Mode)"
echo "========================================"
echo ""

# Check for GEMINI_API_KEY
if [ -z "$GEMINI_API_KEY" ]; then
    echo "[ERROR] GEMINI_API_KEY environment variable not set"
    echo ""
    echo "Please set your Gemini API key:"
    echo "  export GEMINI_API_KEY=your_key_here"
    echo ""
    echo "You can get a key from: https://aistudio.google.com/app/apikey"
    echo ""
    exit 1
fi

# Check if Claude CLI is installed
if ! command -v claude &> /dev/null; then
    echo "[ERROR] Claude CLI not found"
    echo ""
    echo "Please install Claude CLI (required for tool execution):"
    echo "  curl -fsSL https://claude.ai/install.sh | bash"
    echo ""
    echo "Then run this script again."
    exit 1
fi

echo "[OK] Claude CLI found"
echo "[OK] GEMINI_API_KEY found"

# Setup virtual environment
if [ ! -f "venv/bin/activate" ]; then
    echo "Creating virtual environment..."
    python3 -m venv venv
    if [ $? -ne 0 ]; then
        echo "[ERROR] Failed to create virtual environment"
        echo "Please ensure python3-venv is installed."
        exit 1
    fi
fi

source venv/bin/activate

# Install dependencies
echo "Installing dependencies..."
pip install -r requirements.txt --quiet

# Check if litellm is installed
if ! command -v litellm &> /dev/null; then
    echo "[ERROR] litellm not found in venv. Installation failed?"
    exit 1
fi

# Start LiteLLM proxy in background
echo "Starting LiteLLM proxy..."
# We run on port 4000
nohup litellm --port 4000 > litellm.log 2>&1 &
LITELLM_PID=$!

echo "LiteLLM Proxy started (PID: $LITELLM_PID)"

# Trap to kill LiteLLM on exit
cleanup() {
    echo ""
    echo "Stopping LiteLLM proxy..."
    if [ -n "$LITELLM_PID" ]; then
        kill $LITELLM_PID 2>/dev/null
    fi
}
trap cleanup EXIT INT TERM

# Wait a moment for proxy to start
sleep 3

# Configure environment for Claude CLI to use the proxy
export ANTHROPIC_BASE_URL=http://localhost:4000
export ANTHROPIC_API_KEY=sk-ant-dummy

# Use Gemini 2.0 Flash as the model
# You can change this to gemini/gemini-pro or other models supported by LiteLLM
GEMINI_MODEL="gemini/gemini-2.0-flash"

export AGENT_MODEL=$GEMINI_MODEL

# Override default models for Claude CLI
# This ensures that even if the CLI tries to request a specific Claude model,
# it will be redirected to our Gemini model
export ANTHROPIC_DEFAULT_SONNET_MODEL=$GEMINI_MODEL
export ANTHROPIC_DEFAULT_OPUS_MODEL=$GEMINI_MODEL
export ANTHROPIC_DEFAULT_HAIKU_MODEL=$GEMINI_MODEL

echo "Environment configured for Gemini ($GEMINI_MODEL)."
echo "Running agent..."

# Run the app
python start.py
