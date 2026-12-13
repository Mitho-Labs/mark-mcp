# Mark MCP Server (`io.makemark/mark`)

[![Mark MCP connector](https://glama.ai/mcp/connectors/io.makemark/mark/badges/score.svg)](https://glama.ai/mcp/connectors/io.makemark/mark)
[![npm @tatastu/mark](https://img.shields.io/npm/v/@tatastu/mark.svg)](https://www.npmjs.com/package/@tatastu/mark)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](./LICENSE)

**Cryptographic file timestamping and content provenance for humans and AI agents.**

- **Remote Streamable HTTP MCP endpoint:** `https://makemark.io/mcp` (Official MCP Registry ID: `io.makemark/mark`)
- **MCP Server Card:** `https://makemark.io/mcp/server-card` (also `/.well-known/mcp/server-card.json`)
- **REST API base:** `https://makemark.io` (`POST /proof`, `POST /verify`, `POST /keys`)
- **OpenAPI 3.1 (ChatGPT Actions):** `https://makemark.io/.well-known/gpt-actions.json`
- **Offline verifier (MIT):** [`@tatastu/mark`](https://www.npmjs.com/package/@tatastu/mark) (`@tatastu/mark/verify/offline`)
- **Docs & guides:** [makemark.io/docs](https://makemark.io/docs) · [makemark.io/llms.txt](https://makemark.io/llms.txt)

## Key Technical Facts

- **Local hashing & privacy:** Files are hashed locally with SHA-256 (FIPS 180-4). File bytes are never uploaded—only the 64-char hex digest and the record details you choose (title, file type, visibility, optional creator/AI disclosure statement) are sent.
- **Trust anchor:** Every mark receives an instant **Ed25519 (RFC 8032)** signed receipt, then joins a daily **RFC 6962 Merkle batch anchored permanently to Arweave** (Base is an optional additional witness, not currently enabled).
- **Offline verification:** After daily anchoring, download the JSON bundle (`GET /proof/:id/bundle`) and verify the Ed25519 signature and Merkle inclusion path with zero network calls via `@tatastu/mark`.
- **Pricing:** Verification is **free forever** with no account. Signed-in accounts at [makemark.io/account](https://makemark.io/account) include **3 free marks/month**; self-serve agent keys (`POST /keys` / `create_account`) include **1 free mark per network**; non-expiring packs start at **$0.50 for 5**; autonomous agents can pay keyless **$0.10 USDC per mark via x402 on Base** (EIP-3009).

## Connect in 10 Seconds

### Claude.ai with OAuth

1. In [Claude Connectors](https://claude.ai/customize/connectors), choose **Add** → **Add custom connector**. Enter `https://makemark.io/mcp/connect` and click **Continue**.
2. Set **Sign-in method** to **OAuth** even if Claude suggests **No sign-in**. Keep Claude’s OAuth client (CIMD).
3. Open **More options**, turn on **Sign in when needed** and click **Add**.
4. Ask Claude, “Check my Mark balance without creating a record.” If Claude asks for authorization, choose **Reconnect**, sign in to Mark and review the permissions before choosing **Allow**.

You can verify a fingerprint while signed out. Creating a record uses your Mark account balance. To revoke access, open **Connected apps** in [your Mark account](https://makemark.io/account).

See the [connector guide](https://makemark.io/docs#claude-connector) for details. For API keys or x402, keep using `https://makemark.io/mcp`.

### Claude Code

```bash
claude mcp add --transport http mark https://makemark.io/mcp \
  --header "Authorization: Bearer YOUR_MARK_API_KEY"
```

*(Omit the `--header` flag if you only need unauthenticated verification or want the agent to call `create_account` first.)*

### Cursor / Windsurf / VS Code / Claude Desktop

```json
{
  "mcpServers": {
    "mark": {
      "url": "https://makemark.io/mcp",
      "headers": {
        "Authorization": "Bearer YOUR_MARK_API_KEY"
      }
    }
  }
}
```

### Agent Skill (`SKILL.md`)

Install the included [`skills/mark-stamp/SKILL.md`](./skills/mark-stamp/SKILL.md) so your coding or writing agent knows how to hash locally, ask before marking, and attach the resulting verification link.

## MCP Tools ↔ REST Endpoints

| Job | MCP Tool (`https://makemark.io/mcp`) | REST Endpoint (`https://makemark.io`) | Auth |
| --- | --- | --- | --- |
| Stamp a SHA-256 hash | `create_proof` | `POST /proof` | Bearer `pk_…` or x402 ($0.10 USDC) |
| Verify a SHA-256 hash | `verify_proof` | `POST /verify` | None (free forever) |
| Mint a self-serve API key | `create_account` | `POST /keys` | None (1 free mark/network) |
| Fetch proof record | `get_proof` | `GET /proof/:id` | None (public) or owner key |
| Download offline bundle | `get_bundle` | `GET /proof/:id/bundle` | None (public) or owner key |
| Search public marks | `search_proofs` | `GET /search?q=` | None |
| List your own marks | `list_proofs` | `GET /proofs` | Bearer `pk_…` |
| Check mark balance | `get_balance` | `GET /billing` | Bearer `pk_…` |
| Buy prepaid marks | `buy_stamps` | `POST /checkout` | Bearer `pk_…` |
| Change visibility | `set_visibility` | `PATCH /proof/:id/visibility` | Bearer `pk_…` |
| Correct creator statement | `correct_statement` | `POST /proof/:id/statement` | Bearer `pk_…` |
| Revoke a mark | `revoke_proof` | `POST /proof/:id/revoke` | Bearer `pk_…` |
| Wallet key challenge / exchange | `wallet_key_challenge`, `create_wallet_key` | `POST /keys/wallet/challenge`, `POST /keys/wallet` | EIP-191 signature |
| Verified publisher identity | `list_identities`, `create_identity`, `verify_identity` | `GET /identities`, `POST /identities`, `POST /identities/:id/verify` | None / Bearer `pk_…` |

## Fresh-Container Quickstart

Run [`examples/quickstart.sh`](./examples/quickstart.sh) directly or build [`examples/Dockerfile`](./examples/Dockerfile):

```bash
# Verify any file's SHA-256 hash with zero auth
HASH=$(shasum -a 256 README.md | awk '{print $1}')
curl -sS -X POST https://makemark.io/verify \
  -H "content-type: application/json" \
  -d "{\"contentHash\":\"$HASH\"}"

# Stamp a file with your API key
curl -sS -X POST https://makemark.io/proof \
  -H "authorization: Bearer $MARK_API_KEY" \
  -H "content-type: application/json" \
  -d "{\"contentHash\":\"$HASH\",\"title\":\"README.md\",\"visibility\":\"public\"}"
```

## Offline Verification

```bash
npm install @tatastu/mark
node examples/verify-offline.mjs ./my-file.pdf ./bundle.json
```

## What a Mark Proves (and What It Does Not)

A Mark record provides tamper-evident cryptographic timing and optional verified publisher identity for exact file bytes. It is **not** copyright registration, legal notarization, a qualified electronic timestamp under EU eIDAS, proof of authorship, or AI-content detection.

## License

MIT — see [LICENSE](./LICENSE). Built by [Mitho Labs](https://mitho.net).
