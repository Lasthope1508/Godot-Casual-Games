# Asset Vault Canonical Data Design

Date: 2026-07-10

## Context

`https://asset-shinokute.web.app/` is hosted by Firebase project `shinokute-studio`, site `asset-shinokute`. The live channel currently serves release `1783612770055000`, version `6075a94a3b591c42`, created at `2026-07-09T15:59:22.876848Z`, with 1815 files and 301,906,008 bytes.

The live public manifest and local `Sites/asset-shinokute/public/assets-manifest.json` contain the same catalog data after ignoring `generatedAt`: 22 collections, 1800 public items, 25 withheld items, and 16 categories. The only browser console error seen during takeover audit is missing `favicon.ico`.

## Goal

Move asset web management into the `Godot Casual Games` repo with a canonical, abstract data layer. The build should no longer require editing Python when source roots, source policies, category taxonomy, pack metadata, or public output paths change.

## Non-Goals

- Do not expose model/source files through Firebase Hosting.
- Do not change the visual design beyond small fixes needed for management metadata and missing favicon.
- Do not change the owner-approved catalog IDs unless the canonical validation proves a real conflict.
- Do not move the live site out of Firebase Hosting in this pass.

## Canonical Files

Create a managed config directory:

```text
Sites/asset-shinokute/config
+-- asset-vault.canonical.json
+-- asset-vault.schema.json
`-- README.md
```

`asset-vault.canonical.json` owns build-time configuration:

- site identity: title, description, public URL, Firebase project, Firebase site.
- output paths: public dir, manifest path, thumbnail dirs.
- public safety rules: forbidden public extensions and forbidden path markers.
- taxonomy: category order and category keyword rules.
- source adapters: Kenney, KayKit, Poly Haven, Quaternius, and internal Shinokute sources.
- source pack metadata: pack slug, title, source URL, download URL, root path, model glob, preview rules, category defaults.
- render config: Blender executable env var, fallback path, camera/render policy.
- manifest projection config: fields exposed to public UI and fields kept private.

`asset-vault-ssot.json` remains the owner-approved publishing source of truth:

- `ssotId`
- `schemaVersion`
- `owner`
- `publishPolicy`
- `sourceDefaults`
- `assetOverrides`
- `catalogIdTable`

The split is intentional: canonical config describes how to scan and project data; SSOT decides what is approved for public publishing.

## Generator Architecture

Refactor `tools/build_asset_catalog.py` into config-driven stages:

1. Load canonical config and SSOT.
2. Validate both documents before scanning.
3. Resolve all configured paths relative to repo root unless absolute.
4. Run source adapters declared in config, not hardcoded function calls.
5. Produce raw candidate items with stable `publicAssetId`.
6. Apply SSOT gate.
7. Assign catalog IDs from SSOT.
8. Render or reuse thumbnails.
9. Assert public payload safety.
10. Write public manifest.

Adapters may still be Python functions because each source family has different folder conventions. The key change is that adapter selection, roots, pack lists, and metadata come from canonical config.

## Public Manifest Contract

`public/assets-manifest.json` remains generated output and must not be hand edited. It should include:

- `generatedAt`
- `title`
- `description`
- `ssot`
- `build`
- `totals`
- `collections`
- `items`

Add `build` metadata:

```json
{
  "canonicalConfigId": "shinokute_asset_vault_canonical",
  "canonicalConfigVersion": 1,
  "firebaseProject": "shinokute-studio",
  "firebaseSite": "asset-shinokute",
  "sourceRepoRoot": "Godot Casual Games"
}
```

Do not include secrets, access tokens, local user profiles, or private source payloads in public manifest.

## UI Architecture

Keep the web app static. Add a tiny client-side data access layer in `public/app.js`:

- `loadManifest()` reads manifest URL from a `data-manifest` attribute on the app root, falling back to `assets-manifest.json`.
- `normalizeManifest()` provides defaults for optional fields and rejects missing required arrays.
- render functions consume normalized view models instead of raw manifest objects directly.

This keeps Firebase Hosting simple while allowing the manifest path or future admin projection to change without editing search/render code.

## Firebase Ownership

The repo owns Firebase config for this site:

- `.firebaserc` project: `shinokute-studio`
- `firebase.json` hosting site: `asset-shinokute`
- public dir: `public`
- no-store cache for HTML/CSS/JS/JSON
- one-day cache for PNG thumbnails

Deploy stays:

```powershell
cd "C:\Users\Admin\Desktop\Godot Casual Games\Sites\asset-shinokute"
firebase deploy --only hosting:asset-shinokute --project shinokute-studio
```

Before deploy, build and verification must pass locally.

## Validation

Add a validation mode to the generator:

```powershell
python .\tools\build_asset_catalog.py --validate-only
```

Validation must fail when:

- canonical config is missing required keys.
- configured source ID has no SSOT default or explicit override path.
- category referenced by an item is not declared in taxonomy.
- duplicate `catalogId` exists.
- public item has no catalog ID.
- public output contains forbidden extension or marker.
- generated manifest omits required fields.
- live-safe Firebase config is missing no-store JSON/JS/CSS headers.

## Testing And Verification

Required checks for the implementation pass:

```powershell
python .\tools\build_asset_catalog.py --validate-only
python .\tools\build_asset_catalog.py
Get-ChildItem -LiteralPath ".\Sites\asset-shinokute\public" -Recurse -File |
  Where-Object { $_.Extension -match '\.(glb|gltf|bin|fbx|obj|zip|blend|mtl)$' }
```

The forbidden-file scan must return no rows.

Browser verification:

- Serve `Sites/asset-shinokute/public` locally.
- Open desktop and mobile viewports.
- Confirm totals render.
- Confirm search/filter still works.
- Confirm asset dialog still opens.
- Confirm console has no errors, including favicon.

Firebase verification:

- `firebase hosting:channel:list --site asset-shinokute --project shinokute-studio`
- Deploy only after local verification.
- Check live `assets-manifest.json` and compare normalized content to local generated manifest.

## Migration Plan

1. Add canonical config and schema from current hardcoded values.
2. Update generator to read config while preserving current output.
3. Add `--validate-only`.
4. Add favicon and UI manifest abstraction.
5. Run build and compare normalized manifest against current local output.
6. Serve locally and run browser smoke.
7. Deploy to Firebase after verification.
8. Update `Asset management` docs to point to repo-owned canonical config.

## Git Policy

Codex may manage web-related Git changes in this repo. It must stage only files it creates or edits for this takeover and must not stage or revert pre-existing dirty worktree changes in game code, art, audio, or submodules.
