# Shinokute Web Style Guide

Status: canonical style guide for Shinokute web pages.

Last audited: 2026-07-10.

Live references:

- `https://play.shinokute.com/`
- `https://asset.shinokute.com/`

Local evidence:

- `output/playwright/shinokute-style/play-home-desktop.png`
- `output/playwright/shinokute-style/play-home-mobile.png`
- `output/playwright/shinokute-style/bloxchain-desktop.png`
- `output/playwright/shinokute-style/glyph-arrows-desktop.png`
- `output/playwright/shinokute-style-live/play-home-desktop.png`
- `output/playwright/shinokute-style-live/play-home-mobile.png`
- `output/playwright/shinokute-style-live/asset-home-desktop.png`
- `output/playwright/shinokute-style-live/asset-home-mobile.png`
- `output/playwright/shinokute-style-live/play-home-desktop.json`
- `output/playwright/shinokute-style-live/asset-home-desktop.json`

GitHub check:

- Local `C:\Users\Admin\Desktop\Lasthope1508` does not exist.
- Public GitHub user `Lasthope1508` has repos `Godot-Casual-Games`, `bloxchain`, `shinokute-ecom-backend`, and `ShinokuteGameCore`.
- No dedicated web style guide was found in public `Lasthope1508` repos during this audit.
- Local `Doc/shinokute-web-style-guide.md` is the canonical web style source.

## Core Direction

Shinokute web is a premium dark arcade studio system:

- dark sci-fi base.
- neon cyan and purple identity.
- thick display typography.
- real game or asset imagery as the main visual signal.
- dense but clean data surfaces for admin/catalog pages.
- minimal navigation.
- no marketing fluff.

Use this tone:

- premium indie studio.
- direct web game portal.
- high-polish game release surface.
- operational catalog when page is data-heavy.

Do not use:

- beige, pastel, flat SaaS, or generic corporate landing style.
- large decorative orb backgrounds beyond the established subtle radial gradients.
- stock abstract hero images.
- card inside card.
- long marketing blocks.
- too many accent colors.
- default Firebase 404 page in production routes.

## Design Tokens

Use these tokens as the default for every Shinokute web page:

```css
:root {
  --bg-dark: #080a13;
  --bg-deep: #06070d;
  --bg-card: rgba(17, 21, 37, 0.7);
  --bg-card-soft: rgba(17, 21, 37, 0.4);
  --border-subtle: rgba(255, 255, 255, 0.05);
  --border-glow: rgba(139, 92, 246, 0.2);
  --border-glow-hover: rgba(6, 182, 212, 0.5);
  --accent-purple: #8b5cf6;
  --accent-cyan: #06b6d4;
  --accent-green: #10b981;
  --accent-gold: #f59e0b;
  --text-main: #ffffff;
  --text-muted: rgba(255, 255, 255, 0.7);
  --text-dim: rgba(255, 255, 255, 0.45);
  --font-display: 'Outfit', sans-serif;
  --font-body: 'Inter', sans-serif;
  --transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
}
```

Body background:

```css
body {
  background-color: var(--bg-dark);
  background-image:
    radial-gradient(circle at 10% 20%, rgba(139, 92, 246, 0.1) 0%, transparent 50%),
    radial-gradient(circle at 90% 80%, rgba(6, 182, 212, 0.08) 0%, transparent 50%);
  color: var(--text-main);
  font-family: var(--font-body);
  line-height: 1.6;
}
```

Use these gradients:

```css
--brand-gradient: linear-gradient(135deg, var(--accent-purple), var(--accent-cyan));
--title-gradient: linear-gradient(135deg, #ffffff 20%, var(--text-muted) 80%);
--cta-gradient: linear-gradient(135deg, var(--accent-purple) 20%, var(--accent-cyan) 80%);
```

## Typography

Font import:

```html
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&family=Outfit:wght@600;700;800;900&display=swap" rel="stylesheet">
```

Rules:

- Display font: `Outfit`, for logo, hero title, section headings, card titles, badges, and CTA labels.
- Body font: `Inter`, for nav, paragraphs, metadata, filters, forms, footer.
- Logo: `1.5rem`, `900`, uppercase, `letter-spacing: 0.05em`.
- Main H1 desktop: `3.5rem`, `900`, `line-height: 1.1`, `letter-spacing: -0.02em`, white-to-muted gradient.
- Eyebrow: `0.85rem` to `1.35rem`, `700-800`, uppercase, `letter-spacing: 0.1em-0.12em`, cyan.
- Hero copy: `1.18rem-1.25rem`, max width `600-680px`, muted.
- Section H2: `2.25rem`, `900`, `Outfit`.
- Game card title: `1.45rem-1.65rem`, `800-900`.
- Asset card title: `1rem`, `800`, min-height when grid must align.
- Metadata: `0.72rem-0.8rem`, `700-800`, uppercase, `letter-spacing: 0.05em-0.1em`.
- Asset IDs may use monospace and gold accent.

Use no more than four visual type levels on one page:

1. page title.
2. section title.
3. card title.
4. body/metadata.

Do not use:

- serif fonts.
- thin display weights.
- negative tracking except large H1 `-0.02em`.
- viewport-width font scaling.

## Layout

Container:

```css
.container {
  width: 100%;
  max-width: 1200px;
  margin: 0 auto;
  padding: 0 2rem;
}
```

Page rhythm:

- Header padding: `1.5rem 0`.
- Portal main padding: `5rem 0`.
- Asset/data hero padding: `5rem 0 3.5rem`.
- Game landing sections: `6rem 0`.
- Portal hero margin bottom: `4.5rem`.
- Content/data shell top: `4rem`.
- Footer padding: `3rem 0`.

Grid:

- Portal game grid: `repeat(3, 1fr)`, gap `2.5rem`.
- Asset collection grid: `repeat(3, minmax(0, 1fr))`, gap `2rem`.
- Asset item grid: `repeat(4, minmax(0, 1fr))`, gap `1.35rem`.
- Stats grid: `repeat(4, minmax(0, 1fr))`, max width `860px`, gap `1rem`.

Responsive:

- Below `968px`: use two columns; reduce H1 to `2.75rem`.
- Below `640px`: use one column; container padding `1.25rem`; H1 `2.35rem`; header padding `1rem 0`.
- Mobile header logo may wrap. Hide or shorten secondary nav if cramped.

Do not place a whole page section in a floating card. Use cards only for repeated items, modals, and framed tools.

## Header

Header is sticky, blurred, and low-height:

```css
header,
.site-header {
  position: sticky;
  top: 0;
  z-index: 100;
  padding: 1.5rem 0;
  background: rgba(8, 10, 19, 0.8);
  border-bottom: 1px solid rgba(255, 255, 255, 0.05);
  backdrop-filter: blur(12px);
  -webkit-backdrop-filter: blur(12px);
}
```

Logo pattern:

- Text reads `SHINOKUTE STUDIO`.
- `SHINOKUTE` uses purple/cyan gradient.
- `STUDIO` is white.
- Small badge identifies surface: `PRO`, `ASSET`, `LASTHOPE`, etc.
- Badge uses cyan text, purple translucent fill, subtle purple border, radius `4px`.

Nav pattern:

- One to three links max.
- Muted text.
- Hover: white text, subtle white background.
- Radius `6px`.
- Font weight `500-600`.

## Portal Page Pattern

Use for `play.shinokute.com` and future public game hubs.

Hero:

- centered.
- no card around hero text.
- H1: `SHINOKUTE PORTAL`.
- eyebrow/subtitle: `PLAY PREMIUM HTML5 GAMES`.
- copy: one sentence, 1-2 lines.
- hero has generous vertical space.

Game cards:

```css
.game-card {
  background: rgba(17, 21, 37, 0.4);
  border: 1px solid rgba(255, 255, 255, 0.05);
  border-radius: 24px;
  overflow: hidden;
  display: flex;
  flex-direction: column;
  transition: var(--transition);
  text-decoration: none;
  color: var(--text-main);
  position: relative;
}

.game-card:hover {
  transform: translateY(-8px);
  border-color: rgba(139, 92, 246, 0.35);
  background: rgba(17, 21, 37, 0.7);
  box-shadow: 0 20px 40px rgba(0, 0, 0, 0.4);
}
```

Card banner:

- height `240px` desktop.
- `object-fit: cover`.
- real game art.
- hover image scale `1.05`.
- bottom border subtle.

Card body:

- padding `2rem`.
- tag line cyan, uppercase.
- title white and bold.
- description muted, 3-5 lines.
- footer padding `0 2rem 2rem`.
- text action `Launch Game ->`, cyan, hover white and move right.

Status pill:

- position top right.
- radius `20px`.
- `PLAY NOW`: green translucent fill, green border/text.
- `COMING SOON`: dim translucent fill, muted border/text.

Locked card:

- opacity around `0.6`.
- no lift hover.
- action text `Locked`.

## Game Landing Page Pattern

Use for game-specific routes such as Bloxchain, Glyph Arrows, and future Lasthope public page.

Structure:

- same header.
- hero split two columns on desktop.
- text on left, game art/key visual on right.
- dark purple/deep navy hero band.
- badges before title.
- title uses purple/cyan gradient and `Outfit 900`.
- subheadline is white/muted.
- primary CTA is large gradient pill.

CTA:

- pill radius `50px`.
- large padding.
- gradient purple/cyan.
- white bold text.
- icon plus text when useful.
- hover lift/glow, not excessive.

Feature section:

- centered title and short muted copy.
- feature cards with `rgba(17,21,37,0.45-0.65)`.
- border subtle.
- radius `16px-20px`.
- icons small and meaningful.
- special callout may use a very soft gradient and glow border.

Lasthope future note:

- `lasthope.shinokute.com` should use the game landing pattern first.
- Data source remains `C:\Users\Admin\Desktop\Mindustry-Lasthope`.
- Web shell lives at `Sites/lasthope-shinokute`.
- Do not reuse Asset Vault dense catalog UI unless the page becomes an internal management dashboard.

## Asset/Admin Catalog Pattern

Use for `asset.shinokute.com` and future management/catalog pages.

Hero:

- centered, same H1 treatment.
- eyebrow identifies tool role, e.g. `3D ASSET INVENTORY`.
- copy is operational, one sentence.
- stats row immediately under hero copy.

Stats:

```css
.stat {
  padding: 1rem;
  background: rgba(17, 21, 37, 0.45);
  border: 1px solid var(--border-subtle);
  border-radius: 16px;
}
```

Stats text:

- number: `Outfit`, `1.55rem`, white.
- label: uppercase, dim, `0.8rem`, `700-800`, tracking `0.08em`.

Toolbar:

- full-width band with top/bottom subtle border.
- background `rgba(6, 7, 13, 0.4)`.
- labels uppercase dim.
- inputs/selects height `46px`.
- background `rgba(17, 21, 37, 0.7)`.
- border subtle.
- radius `12px`.
- focus border cyan and soft cyan focus ring.

Asset cards:

- same surface as game cards.
- radius `24px`.
- thumbnail well background `rgba(8, 10, 19, 0.6)`.
- image object-fit `contain`.
- item grid may be denser than game portal.
- asset ID in gold monospace.
- category/source metadata in cyan uppercase.
- format chips with subtle white translucent fill.

Dialogs:

- background `--bg-deep`.
- border purple glow `rgba(139, 92, 246, 0.35)`.
- radius `24px`.
- shadow `0 30px 70px rgba(0, 0, 0, 0.65)`.
- backdrop `rgba(0, 0, 0, 0.75)`.
- close button is round, top right.

Use the Asset/Admin pattern for dense control surfaces, not for player-facing game marketing.

## Surfaces

Surface scale:

- Page: `#080a13`.
- Deep modal/footer: `#06070d` or `rgba(6,7,13,0.6-0.8)`.
- Header: `rgba(8,10,19,0.8)`.
- Card idle: `rgba(17,21,37,0.4)`.
- Card strong/hover: `rgba(17,21,37,0.7)`.
- Image well: `rgba(8,10,19,0.6)`.
- Toolbar band: `rgba(6,7,13,0.4)`.

Border scale:

- Default: `1px solid rgba(255,255,255,0.05)`.
- Glow subtle: `rgba(139,92,246,0.2)`.
- Hover purple: `rgba(139,92,246,0.35)`.
- Focus cyan: `rgba(6,182,212,0.5)`.
- Green status: `rgba(16,185,129,0.4)`.

Radius scale:

- Badge: `4px`.
- Nav/link/chips: `6px`.
- Inputs: `12px`.
- Stat/feature card: `16px`.
- Normal card/image well: `20px-24px`.
- Dialog/hero image panel: `24px-32px`.
- Pill CTA/status: `20px-50px`.

Shadow scale:

- Card hover: `0 20px 40px rgba(0,0,0,0.4)`.
- Hero art: `0 20px 50px rgba(0,0,0,0.5)`.
- Dialog: `0 30px 70px rgba(0,0,0,0.65)`.
- Focus ring: `0 0 0 3px rgba(6,182,212,0.12)`.

Do not apply glow to every component. Keep glow for CTA, active states, dialogs, and hover emphasis.

## Imagery

Rules:

- Primary page visuals must be actual game art, asset thumbnails, or product visuals.
- Portal cards use high-contrast game key art.
- Asset cards use clean isolated PNG thumbnails.
- Landing heroes use framed game art or full-bleed relevant game scene.
- Avoid abstract stock backgrounds.
- Avoid dark blurred images when user needs to inspect asset/game.

Image sizing:

- Portal card banner: `240px`, cover.
- Asset collection thumb: `230px`, cover for collection image.
- Asset item thumb: square, contain.
- Dialog image: max-height `58vh`, contain.

## Buttons And Links

Primary CTA:

- gradient purple/cyan.
- pill shape.
- icon plus text if action is clear.
- white bold text.
- hover lift plus soft shadow.

Text action:

- cyan.
- arrow at right.
- hover white and `translateX(3px)`.

Nav/secondary:

- muted text.
- subtle hover fill.
- no heavy border unless button-like.

Do not use many button colors in one viewport.

## Forms And Filters

Use this for search, select, admin filters, and future management tools:

```css
label span {
  color: var(--text-dim);
  font-size: 0.72rem;
  font-weight: 800;
  letter-spacing: 0.1em;
  text-transform: uppercase;
}

input,
select {
  min-height: 46px;
  color: var(--text-main);
  background: rgba(17, 21, 37, 0.7);
  border: 1px solid var(--border-subtle);
  border-radius: 12px;
  padding: 0 0.9rem;
}

input:focus,
select:focus {
  border-color: var(--border-glow-hover);
  box-shadow: 0 0 0 3px rgba(6, 182, 212, 0.12);
}
```

Toolbar layout:

- Search field can take `minmax(260px, 1fr)`.
- Filter selects use `130px-170px`.
- Collapse to two columns on tablet.
- Collapse to one column on mobile.

## Copy Voice

Use:

- short, premium, technical enough, not verbose.
- words like `premium`, `HTML5`, `Godot 4`, `logic`, `puzzle`, `arcade`, `calibration`, `catalog`, `SSOT-approved`, `game-ready`.
- game descriptions explain mechanic and feel.
- admin copy explains purpose and safety.

Examples:

- `Play premium, high-polish game releases crafted directly for web and desktop platforms by Shinokute Studio.`
- `PNG-only public catalog for browsing SSOT-approved, game-ready 3D assets without exposing model files.`
- `Launch Game`
- `Play Portal`
- `Assets by Category`

Avoid:

- long sales copy.
- jokes in UI.
- emoji-heavy production UI.
- internal implementation details unless page is admin/catalog.

## SEO And Metadata

For public pages:

- title must include `Shinokute Studio` or exact product/page name.
- description must be one clear sentence.
- canonical URL must match deployed URL.
- Open Graph image should be real game/brand art.
- favicon must exist.

For admin/catalog pages:

- public metadata should not expose private source paths or credentials.
- manifest may expose approved metadata only.
- source model files must stay private unless a separate approved architecture says otherwise.

## Implementation Rules

For new pages:

- Start from these tokens.
- Use header/logo/badge exactly.
- Keep hero out of cards.
- Choose one page pattern: portal, game landing, asset/admin catalog, or dense tool.
- Read domain/provider data from SSOT files where relevant.
- Do not hardcode Firebase/Cloudflare/R2 identity in frontend UI.
- Use `docs/shinokute-web-domains-ssot.json` for domain ownership.
- Use `Sites/asset-shinokute/web-runtime-ssot.json` for Asset Vault runtime values.
- Use `Sites/asset-shinokute/asset-vault-ssot.json` for catalog publish decisions.

## Page Checklist

Before shipping a Shinokute web page:

- dark Shinokute base, no pastel/light SaaS drift.
- `Inter` and `Outfit` loaded.
- logo uses gradient `SHINOKUTE`, white `STUDIO`, surface badge.
- sticky blur header.
- H1 uses `Outfit 900` and white-muted gradient.
- cyan eyebrow/metadata.
- cards use dark translucent surface, subtle border, radius `20px-24px`.
- primary CTA uses purple/cyan gradient pill.
- form controls use dark surface and cyan focus.
- hover states lift gently only where useful.
- real game/asset imagery present.
- mobile header does not overlap.
- text fits inside cards and buttons.
- no nested cards.
- no source model files in public hosting output.
- no default Firebase 404 in production route.

## Known Page Mappings

| Domain | Pattern | Canonical site root | Notes |
|---|---|---|---|
| `play.shinokute.com` | Portal + game landing routes | External/current Firebase deploy | Main public game hub style source. |
| `asset.shinokute.com` | Asset/Admin Catalog | `Sites/asset-shinokute` | Dense catalog pattern, SSOT-approved public asset browser. |
| `lasthope.shinokute.com` | Future game landing or admin dashboard | `Sites/lasthope-shinokute` | Reserved. Data source remains `C:\Users\Admin\Desktop\Mindustry-Lasthope`. |

## Audit Commands

Chrome debug session was used for live screenshots and computed styles:

```powershell
http://127.0.0.1:9222/json/new?https%3A%2F%2Fplay.shinokute.com%2F
http://127.0.0.1:9222/json/new?https%3A%2F%2Fasset.shinokute.com%2F
```

GitHub public repo check:

```powershell
Invoke-RestMethod 'https://api.github.com/users/Lasthope1508/repos?per_page=100'
Invoke-RestMethod 'https://api.github.com/repos/Lasthope1508/Godot-Casual-Games/git/trees/main?recursive=1'
Invoke-RestMethod 'https://api.github.com/repos/Lasthope1508/bloxchain/git/trees/block-puzzle-dev?recursive=1'
```
