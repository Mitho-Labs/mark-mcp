---
name: mark-stamp
description: "Timestamp a finished file and put it on record with Mark (makemark.io) when the user asks to mark, stamp, timestamp, or verify a file."
---

# Mark — Timestamp & Provenance for Finished Files

Use Mark (`https://makemark.io`) to timestamp a **finished, shareable file** directly from
your agent so anyone can later verify its exact bytes, signing time, and optional verified
identity from a permanent public URL (`https://makemark.io/p/{id}`).

Compute the SHA-256 fingerprint **locally** on the user's machine and send only the
fingerprint plus the record details they choose—the file bytes are never uploaded to Mark.
Checking a file is free, for anyone, with no account. The MIT-licensed offline verifier can check a downloaded record without Mark.

## When to stamp (and when not to)

Stamp when the user is FINALIZING something they'll publish or hand off - and either asks
for it, or clearly wants a provenance/authenticity record:

- A blog post, article, essay, or newsletter draft that's done.
- A report, spec, or research deliverable being handed off.
- AI-generated text the user wants labeled as such (e.g. EU AI Act Article 50 style).
- A released asset (an image, a PDF, a data file) whose provenance matters.

Do NOT stamp:

- Work in progress, scratch files, or intermediate steps. Stamp the FINAL bytes.
- Code the user is actively editing (unless they explicitly want to stamp a release).
- Anything the user hasn't asked to stamp AND that doesn't obviously call for it - offer
  first, don't stamp silently.

## Be honest about what a stamp asserts

This is the most important rule. **Never over-claim.** A mark shows **which account submitted a fingerprint
and when Mark signed it** - provenance from a signer. It doesn't verify who is behind the
account, and it does NOT prove authorship, originality, or that the content is true.

- Say: "provenance record", "you stamped this", "sealed", "here's the verify link".
- Do NOT say: "proves you wrote it", "proves it's original", "certifies the content".
- **Platform boundary.** A stamp covers the exact bytes you stamped, at stamp time. It is
  NOT live tracking of a web page - if the content later changes on Medium/Notion/etc., the
  stamp still refers only to the snapshot that was hashed. State this if the user expects
  live monitoring.
- **Claimed vs proven time.** The receipt is signed instantly (claimed time). Independent
  on-chain anchoring happens in a daily batch (proven time), so a brand-new stamp shows
  status `SIGNED` and is not yet anchored - that's expected, not an error.

Keep the language plain with the user - "stamp", "sealed", "share the proof link". Leave
"hash", "Merkle", "Ed25519", "Arweave" out unless they ask how it works.

## How to stamp

### Step 1 - Hash the exact final bytes, locally

Compute the SHA-256 of the file the user is publishing. Use whatever is available:

```bash
shasum -a 256 path/to/final-post.md | cut -d' ' -f1
```

(`sha256sum` on Linux; on any platform Node works: `node -e "const c=require('crypto'),f=require('fs');console.log(c.createHash('sha256').update(f.readFileSync(process.argv[1])).digest('hex'))" path/to/file`.)

For content that isn't a file yet (pasted text), write it to the exact bytes you'll publish
first, then hash that - the stamp only ever refers to what you hashed.

### Step 2 - Create the stamp

**Preferred: the MCP tool.** If the Mark MCP server is configured (endpoint
`https://makemark.io/mcp`, Streamable HTTP; server card at `https://makemark.io/mcp/server-card`),
use:

- `create_account` - provision a free self-serve API key (`pk_...`) if none is configured
- `create_proof` - `{ contentHash, contentType?, title?, visibility?, previousProofId?, madeBy?, aiDisclosure?, usageNote?, location?, validFrom?, expiresAt?, publicText?, externalRef?, issuer?, cosign? }`
- `verify_proof` - `{ contentHash }` (free, no auth) - returns every mark (and registered stamped copy) for a hash
- `get_proof` / `get_bundle` - inspect status, standing, Arweave anchor, or offline verification bundle
- `search_proofs` / `list_proofs` - find public marks or your own marks (including lookup by `externalRef`)
- `get_balance` / `buy_stamps` - check balance without creating a mark, or get a Stripe Checkout link
- `set_visibility` - switch a record between `private` (unlisted) and `public`
- `correct_statement` / `revoke_proof` - update a creator statement, or revoke a mark forward-only with a `reason` (withdrawn, issued_in_error, no_longer_valid, superseded, key_compromise)
- `set_validity` - set or change a record's valid dates (`validFrom`, `expiresAt`)
- `check_quote` - check a quote word by word against a public record's published text (free)
- `register_stamped_copy` - register the hash of a stamped PDF or watermarked image so checks on the copy find the record
- `wallet_key_challenge` / `create_wallet_key` - exchange a signed EIP-191 wallet challenge for an API key tied to a paying wallet
- `list_identities` / `create_identity` / `verify_identity` - browse verified publishers, start a domain/website/GitHub claim, or verify its published token

To add the MCP server to a Claude Code / Cursor / Windsurf config, point it at
`https://makemark.io/mcp` and pass the user's Mark API key (if they have one)
as an `Authorization: Bearer pk_…` header. Show the user this config snippet; do not invent
a key for them.

**Fallback: one HTTP call.** If MCP isn't wired up, POST the hash directly:

```bash
curl -sS -X POST https://makemark.io/proof \
  -H 'content-type: application/json' \
  -H "authorization: Bearer $MARK_API_KEY" \
  -d '{"contentHash":"<64-hex>","contentType":"text/markdown","title":"<short title>"}'
```

- Creating a mark from an agent or script uses a Bearer API key (`pk_…`) or an x402 USDC
  payment ($0.50/mark). Signed-in human accounts at `https://makemark.io/account` include
  **3 free marks a month**; a self-serve API key gets **one free mark per network**;
  prepaid packs start at 5 for $0.50 and don't expire while your account is open. If the call returns **503** or
  **402**, follow its machine-readable `next` and `alternatives` fields. Do NOT retry
  blindly.
- **Verification is always free and unauthenticated** - `POST /verify` with just a hash
  needs no key.

### Step 3 - Give the user the verify URL and the byline

The response includes `shareUrl` (falling back to `verifyUrl`) and a ready-to-paste `byline` / `bylineHtml`. Return the
link alongside the finished content, e.g.:

> Stamped. Anyone can verify it here: https://makemark.io/m/…
> Paste this under your post if you want the credit line: `On record with Mark · <shareUrl or verifyUrl>`

The verify URL is permanent and works with no login - sharing it is how a reader confirms
the provenance for themselves.

## Versions

If the user updates already-stamped content, stamp the NEW bytes and pass the prior stamp's
id as `previousProofId`. Verification then shows the old stamp as "older version, superseded"
while it stays valid for its own bytes. Never rewrite a stamp - provenance is forward-only.
