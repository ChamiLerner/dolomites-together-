# Google Photos MCP

Connect Google Photos to Claude (and other MCP clients) using the third-party
[`savethepolarbears/google-photos-mcp`](https://github.com/savethepolarbears/google-photos-mcp)
server. There is no official Google Photos connector, and this one is the best
maintained option: it uses the **Google Photos Picker API**, so it keeps working
after Google's March 31, 2025 Library API scope deprecation.

This repo doesn't vendor the server's source — `scripts/setup.sh` clones and
builds it into `vendor/` (gitignored). Committed here are the wrapper scripts,
the MCP config (`.mcp.json`), and the credential template (`.env.example`).

## Important: where the login happens

The login is a Google OAuth flow that redirects to
`http://localhost:3000/auth/callback`. That only works when **your browser and
the server run on the same machine**. So run this on your **own computer** —
not in a Claude Code cloud/web session, where the container is ephemeral and its
`localhost` isn't reachable from your browser. Once you've authorized on your
machine, the saved token is reused automatically; you don't log in again unless
it's revoked.

## What you can do after connecting

19 tools, including:

- **Pick from your whole library** — `create_picker_session` / `poll_picker_session`
  give a link to choose existing photos (the post-2025 way to reach your full library).
- **Search** app-created media — `search_photos`, `search_photos_by_location`,
  `search_media_by_filter`, `list_media_items`, `get_photo`.
- **Albums** — `list_albums`, `get_album`, `create_album`, `list_album_photos`,
  `add_media_to_album`, `set_album_cover`, `add_album_enrichment`, `create_album_with_media`.
- **Upload** — `upload_media`.
- **Auth** — `auth_status`, `start_auth`.

> Google's 2025 change means direct search/list only sees media this app created
> or uploaded. To work with photos already in your library, use the Picker tools.

## Setup

### 1. Create Google OAuth credentials (one time, ~5 min)

1. Open the [Google Cloud Console](https://console.cloud.google.com/) and create
   (or pick) a project.
2. **APIs & Services → Library**: enable both
   **Photos Library API** and **Photos Picker API**.
3. **APIs & Services → OAuth consent screen**: configure it (External is fine),
   and under **Audience** add your own Google account as a **Test user**.
4. **APIs & Services → Credentials → Create credentials → OAuth client ID**:
   - Application type: **Web application**
   - Authorized redirect URI: `http://localhost:3000/auth/callback`
   - Create, then copy the **Client ID** and **Client secret**.

### 2. Configure this repo

```bash
cp .env.example .env
# edit .env and paste your Client ID and Client secret
```

### 3. Build the server

```bash
bash scripts/setup.sh
```

Requires Node.js 22.22+.

### 4. Log in to Google Photos (one time)

```bash
bash scripts/login.sh
```

Open <http://localhost:3000/auth> in your browser, approve the consent screen
(click through the "unverified app" warning — it's your own OAuth client), and
wait for the success page. The token is saved to
`vendor/google-photos-mcp/tokens.db`. Press `Ctrl-C` to stop the login server.

### 5. Use it in your MCP client

`.mcp.json` already registers the server for **Claude Code** — open this folder
with the Claude Code CLI and approve the `google-photos` server when prompted.
Verify with the `auth_status` tool; then try `create_picker_session`.

For **Claude Desktop**, add this to `claude_desktop_config.json` (use the
absolute path to this repo):

```json
{
  "mcpServers": {
    "google-photos": {
      "command": "bash",
      "args": ["/absolute/path/to/this/repo/scripts/serve-stdio.sh"]
    }
  }
}
```

## Troubleshooting

- **`server not built`** — run `scripts/setup.sh`.
- **`GOOGLE_CLIENT_ID is not set`** — you're missing `.env` or its values.
- **`redirect_uri_mismatch`** — the redirect URI in Google Cloud must be exactly
  `http://localhost:3000/auth/callback` (and match `GOOGLE_REDIRECT_URI` in `.env`).
- **403 on search/list** — expected for pre-existing library photos post-2025;
  use the Picker tools instead.
- **Port 3000 busy** — set `PORT` in `.env` and update both the redirect URI in
  `.env` and in Google Cloud to match.

## Security

`.env` (your secret) and `tokens.db` (your Google access token) are gitignored.
Never commit them.
