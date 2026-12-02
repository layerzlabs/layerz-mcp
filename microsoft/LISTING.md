# Microsoft 365 Copilot listing (Partner Center)

The package is the plugin of this repo repackaged for Microsoft 365 Copilot: the hosted MCP server (`https://layerz.cc/mcp`) as an `agentConnectors` entry, plus the five skills of `plugins/layerz/skills`. Publisher: ABVentures, publisher ID `layerz`, program "Microsoft 365 and Copilot".

## Files

| File | Role |
|---|---|
| `manifest.json` | App manifest 1.28 (`agentConnectors` + `agentSkills`). Version = the server version (checked by the version-check workflow). `referenceId` = the production OAuth client registration below |
| `color.png` | 192 x 192, full colour |
| `outline.png` | 32 x 32, white on transparent |
| `layerz-tools.json` | Snapshot of the server's `tools/list` (29 tools, `title` + `readOnlyHint` on each). It sits at the package root: the Developer Portal validator does not resolve a subfolder path. Regenerate it at each MCP bump from `content/docs/generated/mcp-tools.json` in the app repo |
| `screenshots/` | Layerz answering in Copilot Chat (store listing images) |

## Building the package

The skills are copied from `plugins/layerz/skills` (one home for them). No script in the repo: the Anthropic plugin directory accepts only text, JSON, YAML and images from this organization.

```bash
v=$(python3 -c 'import json;print(json.load(open("microsoft/manifest.json"))["version"])')
rm -rf dist/m365 && mkdir -p dist/m365/skills
cp microsoft/manifest.json microsoft/color.png microsoft/outline.png microsoft/layerz-tools.json dist/m365/
cp -R plugins/layerz/skills/. dist/m365/skills/
(cd dist/m365 && zip -qrD "../layerz-m365-$v.zip" .)
```

Check it in the Teams Developer Portal (Apps > Import app): "Accepted" with no error before uploading it anywhere else.

## OAuth registration (Teams Developer Portal > Tools > OAuth client registration)

The client ID and secret come from Layerz: `scripts/oauth/manage-client.ts create --name "Microsoft 365 Copilot (Partner Center)"` in the app repo, run against production. The secret is printed once.

| Field | Value |
|---|---|
| Registration name | Layerz (Partner Center) |
| Base URL | `https://layerz.cc` |
| Restrict usage by org | Any Microsoft 365 organization (My organization only for a tenant test) |
| Restrict usage by app | Any Teams app |
| Client ID | `lzc_…` |
| Client secret | `lzs_…` |
| Authorization endpoint | `https://layerz.cc/oauth/authorize` |
| Token endpoint | `https://layerz.cc/oauth/token` |
| Refresh endpoint | `https://layerz.cc/oauth/token` |
| Scope | `models:read models:write` |

The generated "OAuth client registration ID" is the `referenceId` of `manifest.json` and the "OAuth reference ID" asked by Partner Center. Production registration: created 02/12/2026, client `lzc_c4ff77fa…` (secret rotated 02/12/2026 20:38 UTC: a new secret means pasting it again here and saving).

## Store listing

- **Name**: Layerz
- **Short description** (80 max, 76 used): Build, edit and export financial models: budgets, forecasts, business plans.
- **Long description**: the `description.full` of `manifest.json`.
- **Synonyms** (10 max): financial model, FP&A, budget, forecast, business plan, cash flow, scenario planning, monthly close, three statement model, Excel model
- **Category**: Accounting and finance
- **Website**: https://layerz.cc
- **Documentation**: https://layerz.cc/docs/mcp/overview
- **Privacy**: https://layerz.cc/privacy
- **Terms**: https://layerz.cc/terms
- **Support**: contact@layerz.cc

## Sample prompts (at least 3, with expected responses)

1. **"List my Layerz models."**
   Expected: Copilot calls `layerz_list_models` and answers with the models of the signed-in account (name, workspace, last edit), most recent first.
2. **"Build a 3-year SaaS business plan in Layerz: 50 customers at 200 EUR a month, 5% monthly growth, 3 hires in year 1."**
   Expected: Copilot reads the workspace conventions, builds the model in one pass (`layerz_build_from_blueprint`), then returns the link to the model and the year-1 revenue, EBITDA and cash.
3. **"In my business plan, raise the monthly growth to 7% and tell me how year-2 revenue changes."**
   Expected: Copilot updates the assumption (`layerz_patch`, after confirmation since it is a write tool), reads the recomputed figures (`layerz_read`) and gives year-2 revenue before and after.
4. **"Export the business plan to Excel."**
   Expected: Copilot calls `layerz_export` and returns a download link to an .xlsx with live formulas.

## Certification notes (for the reviewers)

- Installation: add the Layerz connector, then sign in with the test account below on the Layerz consent screen (Google or e-mail code) and select Authorize.
- Authentication: OAuth 2.0 authorization code with PKCE (S256), confidential client, refresh tokens rotated (90 days). Access tokens last 15 minutes.
- Read tools (`readOnlyHint: true`) never change data. Write tools change only the models of the signed-in account; nothing moves money.
- Test account: a dedicated Layerz account with sample models (business plan, budget, 13-week cash). Give its credentials only through the certification channel, never in this file.
- Expected response times: reads under 2 s; building a full model from a blueprint can take several seconds.

## Before submitting

1. #1349 (confidential OAuth clients) live in production.
2. A production static client and its Developer Portal registration ("Any Microsoft 365 organization").
3. An end-to-end test in the `layerz.onmicrosoft.com` tenant: package uploaded in the Microsoft 365 admin center (Agents > Add an agent; the Teams admin center upload was greyed out), signed in, `layerz_list_models` answered in Copilot Chat on production (02/12/2026). Copilot in Excel's edit mode does not call agent connectors: no request reached the server, so Excel is not claimed in the listing.
4. The reviewer test account with sample data.
5. Screenshots of Layerz answering in Copilot Chat (`screenshots/copilot-chat-list-models-prod.jpg`).
