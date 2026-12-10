# Microsoft 365 Copilot listing (Partner Center)

The package is the plugin of this repo repackaged for Microsoft 365 Copilot: the hosted MCP server (`https://layerz.cc/mcp`) as an `agentConnectors` entry, plus the five skills of `plugins/layerz/skills`. Publisher: ABVentures, publisher ID `layerz`, program "Microsoft 365 and Copilot".

## Files

| File | Role |
|---|---|
| `manifest.json` | App manifest 1.28 (`agentConnectors` + `agentSkills`). Version = the server's MAJOR.MINOR; the patch may run ahead, one bump per resubmission (1.4.1: second submission, after the validation report of ticket #6030183; 1.5.0: the reworked listing, with the server's 1.5.0 surface; checked by the version-check workflow). `referenceId` is a placeholder filled at build time with the production OAuth client registration ID below (kept out of the repository: a long opaque string reads as a credential to directory scanners) |
| `color.png` | 192 x 192, full colour |
| `outline.png` | 32 x 32, white on transparent |
| `layerz-tools.json` | Snapshot of the server's `tools/list` (29 tools, `title` + `readOnlyHint` on each). It sits at the package root: the Developer Portal validator does not resolve a subfolder path. Regenerate it at each MCP bump from `content/docs/generated/mcp-tools.json` in the app repo |
| `screenshots/` | Store listing images, PNG, a caption in each image: `01-list.png`, `02-edit.png`, `03-export.png`; their raw captures (no caption, prod connector, Copilot Chat with the staging connector off) in `screenshots/raw/`: `01-list-clean-source.png` is the source of `01-list.png`, `02-edit-confirm.png` shows the write-confirmation card |

## Building the package

The skills are copied from `plugins/layerz/skills` (one home for them). No script in the repo: the Anthropic plugin directory accepts only text, JSON, YAML and images from this organization.

```bash
v=$(python3 -c 'import json;print(json.load(open("microsoft/manifest.json"))["version"])')
rm -rf dist/m365 && mkdir -p dist/m365/skills
cp microsoft/color.png microsoft/outline.png microsoft/layerz-tools.json dist/m365/
OAUTH_REFERENCE_ID="<registration ID>" python3 -c 'import os,sys;sys.stdout.write(open("microsoft/manifest.json").read().replace("${{OAUTH_REFERENCE_ID}}",os.environ["OAUTH_REFERENCE_ID"]))' > dist/m365/manifest.json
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

The generated "OAuth client registration ID" (Developer Portal > Tools > OAuth client registration > Layerz (Partner Center)) replaces the `${{OAUTH_REFERENCE_ID}}` placeholder of `manifest.json` at build time and the "OAuth reference ID" asked by Partner Center. Production registration: created 02/12/2026, client `lzc_c4ff77fa…` (secret rotated 02/12/2026 20:38 UTC: a new secret means pasting it again here and saving).

## Partner Center offer (Marketplace offers > Microsoft 365 and Copilot > New offer)

Prerequisite: the publisher enrolled in the **Microsoft 365 and Copilot** program (Account settings > Programs > Other programs > Microsoft 365 and Copilot > Get started, then accept the Microsoft Publisher Agreement). On 02/12/2026 the account had only the AI Cloud Partner Program and the Commercial Marketplace.

| Page | Field | Value |
|---|---|---|
| New offer | Name | Layerz (identical to `name.short`) |
| Product setup | Apple Store / Entra SSO / additional purchases / CRM | No / No / No (a free Layerz account works; paid plans are bought on layerz.cc) / No |
| Packages | Package | `dist/layerz-m365-<version>.zip`, unchanged after the Developer Portal validation |
| Properties | Categories (1 to 3) | Finance; Productivity; Data and analytics (pick the closest names the list offers) |
| Properties | Industries (optional, 2 max) | Professional services; Financial services |
| Properties | Legal | EULA link `https://layerz.cc/terms` (not the Standard Contract) |
| Properties | Privacy | `https://layerz.cc/privacy` |
| Properties | Support | `https://layerz.cc/support` (a URL, not an e-mail address; the public page shows contact@layerz.cc, the answer time and the help links) |
| Marketplace listing (English) | Summary | Build, edit and export financial models: budgets, forecasts, business plans. |
| Marketplace listing | Description | the `description.full` of `manifest.json` (it names Microsoft 365 Copilot in full first, then ends with the Sign up, Get started, Help and Contact support links), then: "Plans (AI actions, team workspaces) are on layerz.cc/pricing." |
| Marketplace listing | Keywords | financial model, FP&A, budget, forecast, business plan, cash flow, scenario planning, monthly close, three statement model, Excel model |
| Marketplace listing | Screenshots (captioned, the key features) | `screenshots/01-list.png` (list the models), `screenshots/02-edit.png` (change an assumption, confirm the write, before and after), `screenshots/03-export.png` (Excel export link) |
| Marketplace listing | Website / documentation | `https://layerz.cc`, `https://layerz.cc/docs/mcp/overview` |
| Availability | Schedule | As soon as possible (cannot be changed after the first publish) |
| Notes for certification | Text | the certification notes below, plus the test account (through this field only, never in this repository) |

## Sample prompts (at least 3, with expected responses)

1. **"List my Layerz models."**
   Expected: Copilot calls `layerz_list_models` and answers with the models of the signed-in account (name, workspace, last edit), most recent first.
2. **"Build a 3-year SaaS business plan in Layerz: 50 customers at 200 EUR a month, 5% monthly growth, 3 hires in year 1."**
   Expected: Copilot reads the workspace conventions, builds the model in one pass (`layerz_build_from_blueprint`), then returns the link to the model and the year-1 revenue, EBITDA and cash.
3. **"In my SaaS business plan, make subscribers grow 7% a month and tell me how year-2 revenue changes."**
   Expected: Copilot asks to confirm the write, updates the subscriber series (`layerz_patch`), reads the recomputed figures (`layerz_read`) and gives year-2 revenue before and after.
4. **"Export the business plan to Excel."**
   Expected: Copilot calls `layerz_export` and returns a download link to an .xlsx with live formulas.

## Certification notes (paste into "Notes for certification")

Installation: add the Layerz agent, then in Copilot Chat select Layerz in the sources and choose Connect. The Layerz sign-in page opens: choose "Continue with e-mail", enter the test account address and the six-character code given below (the code is fixed for this account, no mailbox needed), then select Authorize.

What to try: "List my Layerz models." returns three sample models (a SaaS business plan, a SaaS budget and forecast, a monthly close). "In my SaaS business plan, make subscribers grow 7% a month and tell me how year-2 revenue changes." asks to confirm the write, updates the subscriber series, then answers with year-2 revenue before and after. "Export the SaaS business plan to Excel." returns a download link.

Authentication: OAuth 2.0 authorization code with PKCE (S256), confidential client (secret sent in the request body), refresh tokens rotated (90 days), access tokens valid 15 minutes.

Safety: read tools are marked readOnlyHint and never change data. Write tools change only the models of the signed-in account. Layerz moves no money and gives no investment advice.

Response times: reads under 2 s; building a full model from a description can take several seconds.

Test account: [e-mail and code, typed in Partner Center only]

## Before submitting

1. Publisher enrolled in the Microsoft 365 and Copilot program (see above).
2. #1349 live in production, production registration saved with the current secret (done 02/12/2026).
3. End-to-end test in the `layerz.onmicrosoft.com` tenant: package uploaded in the Microsoft 365 admin center (Agents > Add an agent; the Teams admin center upload was greyed out), signed in, `layerz_list_models` answered in Copilot Chat on production (02/12/2026). Copilot in Excel's edit mode does not call agent connectors (no request reached the server), so Excel is not claimed in the listing.
4. Reviewer account `REVIEW_ACCOUNT_EMAIL` entry with sample models (done 02/12/2026).
5. Package rebuilt from this folder and accepted by the Developer Portal validator.
