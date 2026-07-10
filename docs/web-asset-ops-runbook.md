# Web Asset Ops Runbook

Date: 2026-07-10

This document owns day-to-day web operations for `asset-shinokute`.
Canonical runtime data lives in `Sites/asset-shinokute/web-runtime-ssot.json`.
Catalog publish policy lives in `Sites/asset-shinokute/asset-vault-ssot.json`.
All Shinokute subdomains are registered in `docs/shinokute-web-domains-ssot.json`.

## Ownership

| Area | Canonical source |
|---|---|
| Large cross-game data | `C:\Users\Admin\Desktop\Mindustry-Lasthope` |
| Casual Godot games | `C:\Users\Admin\Desktop\Godot Casual Games` |
| BloxChain | `C:\Users\Admin\Desktop\Game` |
| Asset Vault web | `C:\Users\Admin\Desktop\Godot Casual Games\Sites\asset-shinokute` |
| Last Hope future web | `C:\Users\Admin\Desktop\Godot Casual Games\Sites\lasthope-shinokute` |

## Firebase Hosting

Firebase project: read `firebase.projectId` from `web-runtime-ssot.json`.
Firebase site: read `firebase.siteId` from `web-runtime-ssot.json`.

Deploy:

```powershell
cd "C:\Users\Admin\Desktop\Godot Casual Games\Sites\asset-shinokute"
firebase deploy --only hosting:asset-shinokute --project shinokute-studio
```

Verify:

```powershell
firebase hosting:channel:list --site asset-shinokute --project shinokute-studio
Invoke-WebRequest "https://asset-shinokute.web.app/assets-manifest.json" -UseBasicParsing
Invoke-WebRequest "https://asset.shinokute.com/assets-manifest.json" -UseBasicParsing
```

Rules:

- `public/assets-manifest.json` is generated output. Do not hand edit.
- `firebase.json` must block model/source formats from hosting output.
- HTML, CSS, JS, and JSON use no-store cache headers.
- PNG previews may be cached.

## Cloudflare DNS

GoDaddy is registrar only for `shinokute.com`.
Authoritative DNS is Cloudflare:

- `memphis.ns.cloudflare.com`
- `nora.ns.cloudflare.com`

Current Firebase custom domain records:

| Type | Name | Content | Proxy |
|---|---|---|---|
| CNAME | `asset` | `asset-shinokute.web.app` | DNS only |
| TXT | `_acme-challenge.asset` | `leq7k2UfIdHIGYstk5_OM9wCGTE4Xsoe_7k0Jca5c-o` | DNS only |

Verify DNS:

```powershell
Resolve-DnsName asset.shinokute.com -Type CNAME -Server 1.1.1.1
Resolve-DnsName _acme-challenge.asset.shinokute.com -Type TXT -Server 1.1.1.1
Resolve-DnsName asset.shinokute.com -Type CNAME -Server 8.8.8.8
Resolve-DnsName _acme-challenge.asset.shinokute.com -Type TXT -Server 8.8.8.8
```

Session rule:

- For Cloudflare, GoDaddy, Firebase Console, ad dashboards, or other logged-in admin tasks, use the user's Chrome remote debugging session first.
- Do not use the in-app browser for session-dependent admin work unless user explicitly says so.

## Firebase Custom Domain Check

Use Firebase CLI auth through local `firebase-tools`; do not print tokens.

```powershell
@'
const auth=require('C:/Users/Admin/AppData/Roaming/npm/node_modules/firebase-tools/lib/auth');
const apiv2=require('C:/Users/Admin/AppData/Roaming/npm/node_modules/firebase-tools/lib/apiv2');
const acc=auth.getGlobalDefaultAccount();
apiv2.setRefreshToken(acc.tokens.refresh_token);
const c=new apiv2.Client({urlPrefix:'https://firebasehosting.googleapis.com', apiVersion:'v1beta1'});
(async()=>{
  const res = await c.get('/projects/shinokute-studio/sites/asset-shinokute/customDomains/asset.shinokute.com');
  console.log(JSON.stringify(res.body,null,2));
})();
'@ | node
```

Expected after DNS propagation:

- `ownershipState` no longer `OWNERSHIP_MISSING`.
- `hostState` no longer `HOST_UNHOSTED`.
- certificate state moves past `CERT_VALIDATING`.

Firebase can lag after public DNS is already correct. Trust public DNS checks first, then poll Firebase.

## Cloudflare R2 Upload

R2 is not configured in this repo yet. Before first use, set these fields in `web-runtime-ssot.json`:

- `r2.canonicalBucketName`
- `r2.publicBaseUrl`
- `r2.uploadPrefix`

Do not commit R2 credentials. Use local login or environment secrets.

Wrangler login:

```powershell
wrangler login
wrangler whoami
```

Upload one file after `canonicalBucketName` is set:

```powershell
$ssot = Get-Content "C:\Users\Admin\Desktop\Godot Casual Games\Sites\asset-shinokute\web-runtime-ssot.json" | ConvertFrom-Json
$bucket = $ssot.r2.canonicalBucketName
$prefix = $ssot.r2.uploadPrefix
wrangler r2 object put "$bucket/$prefix/path/in/r2.png" --file "C:\absolute\path\local.png"
```

Bulk upload pattern:

```powershell
$ssot = Get-Content "C:\Users\Admin\Desktop\Godot Casual Games\Sites\asset-shinokute\web-runtime-ssot.json" | ConvertFrom-Json
$bucket = $ssot.r2.canonicalBucketName
$prefix = $ssot.r2.uploadPrefix.TrimEnd("/")
Get-ChildItem -LiteralPath "C:\absolute\local\folder" -Recurse -File | ForEach-Object {
  $relative = $_.FullName.Substring("C:\absolute\local\folder".Length).TrimStart("\").Replace("\", "/")
  wrangler r2 object put "$bucket/$prefix/$relative" --file $_.FullName
}
```

R2 should store large binary/source payloads only when owner approves. Firebase public site should keep serving safe static UI and PNG previews unless architecture changes.

## No Hardcode Rule

- Web identity, provider IDs, DNS records, manifest path, and future R2 fields belong in `web-runtime-ssot.json`.
- Catalog gate, approval, source policy, and catalog IDs belong in `asset-vault-ssot.json`.
- Frontend reads manifest URL from `data-manifest`; do not bake alternate manifest paths into JS.
- New scripts must load JSON SSOT first, then derive paths and provider values.
