# AutoCoder with Google Gemini

This project can be run with Google Gemini models (via [LiteLLM](https://docs.litellm.ai/)) instead of Anthropic Claude.

## Prerequisites

1.  **Claude Code CLI**: This is still required as the framework relies on it for tool execution (MCP, Bash, etc.).
    ```bash
    curl -fsSL https://claude.ai/install.sh | bash
    ```
    *Note: You do NOT need a paid Anthropic subscription. The CLI just needs to be installed.*

2.  **Google Gemini API Key**: You need an API key from Google AI Studio.
    *   Get one here: [https://aistudio.google.com/app/apikey](https://aistudio.google.com/app/apikey)

## How to Run

1.  Set your Gemini API Key:
    ```bash
    export GEMINI_API_KEY=your_api_key_here
    ```

2.  Run the Gemini start script:
    ```bash
    ./start_gemini.sh
    ```

## How It Works

The `start_gemini.sh` script does the following:

1.  Starts a local **LiteLLM Proxy** on port 4000. This proxy acts as an adapter, translating Anthropic API calls to Gemini API calls.
2.  Configures the **Claude Code CLI** to talk to this local proxy instead of Anthropic servers (`ANTHROPIC_BASE_URL=http://localhost:4000`).
3.  Overrides the default models to use `gemini-2.0-flash`.

## Troubleshooting

*   **"Claude CLI not found"**: Make sure you installed the Claude CLI as described in Prerequisites.
*   **Authentication Errors**: The script provides a dummy Anthropic key (`sk-ant-dummy`). If the CLI complains, try running `claude login` once (you don't need to complete the login flow if you don't have an account, just ensuring the config directory exists might be enough).
*   **LiteLLM Errors**: Check the `litellm.log` file generated in the project directory for proxy logs.
