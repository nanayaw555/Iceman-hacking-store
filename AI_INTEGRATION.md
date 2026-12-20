# AI assistant integration

The app includes an AI assistant entry point but does not call an AI provider yet.
Add a server endpoint such as `POST /api/assistant/chat`. The server should call your chosen AI provider using a secret environment variable.
Never embed an AI API key in Flutter or the public admin website. Apply rate limits, usage limits, prompt safety, and avoid sending payment secrets or unnecessary personal information.
