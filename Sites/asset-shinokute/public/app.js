const state = {
  manifest: null,
  search: "",
  source: "all",
  status: "all",
  format: "all",
  category: "all",
};

const els = {
  stats: document.querySelector("#stats"),
  search: document.querySelector("#searchInput"),
  source: document.querySelector("#sourceFilter"),
  status: document.querySelector("#statusFilter"),
  format: document.querySelector("#formatFilter"),
  category: document.querySelector("#categoryFilter"),
  collectionGrid: document.querySelector("#collectionGrid"),
  assetGrid: document.querySelector("#assetGrid"),
  empty: document.querySelector("#emptyState"),
  title: document.querySelector("#viewTitle"),
  back: document.querySelector("#backButton"),
  dialog: document.querySelector("#assetDialog"),
  dialogClose: document.querySelector("#dialogClose"),
  dialogImage: document.querySelector("#dialogImage"),
  dialogTitle: document.querySelector("#dialogTitle"),
  dialogSource: document.querySelector("#dialogSource"),
  dialogMeta: document.querySelector("#dialogMeta"),
};

function escapeHtml(value) {
  return String(value ?? "")
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;");
}

function textMatch(value, query) {
  return String(value || "").toLowerCase().includes(query);
}

function itemHaystack(item) {
  return [
    item.name,
    item.catalogId,
    item.id,
    item.publicAssetId,
    item.ssotId,
    item.readiness,
    item.approval,
    item.category,
    item.collection,
    item.source,
    item.sourceType,
    item.license,
    item.status,
    item.modelPath,
    ...(item.formats || []),
    ...(item.tags || []),
  ].join(" ");
}

function categoryOrder() {
  return (state.manifest.totals.categories || []).map((entry) => entry.name);
}

function categorySortKey(name) {
  const order = categoryOrder();
  const index = order.indexOf(name);
  return index === -1 ? 999 : index;
}

function passesFiltersForItem(item) {
  const query = state.search.trim().toLowerCase();
  if (query && !textMatch(itemHaystack(item), query)) return false;
  if (state.source !== "all" && item.source !== state.source) return false;
  if (state.status !== "all" && item.status !== state.status) return false;
  if (state.format !== "all" && !(item.formats || []).includes(state.format)) return false;
  if (state.category !== "all" && item.category !== state.category) return false;
  return true;
}

function formatList(values) {
  if (!values || values.length === 0) return `<span>PNG</span>`;
  return values.map((value) => `<span>${escapeHtml(value)}</span>`).join("");
}

function renderStats() {
  const totals = state.manifest.totals;
  els.stats.innerHTML = [
    ["Collections", totals.collections],
    ["Public Items", totals.items],
    ["Categories", (totals.categories || []).length],
    ["PNG Thumbs", totals.pngThumbnails],
  ]
    .map(([label, value]) => `<div class="stat"><strong>${value}</strong><span>${label}</span></div>`)
    .join("");
}

function addOptions(select, values) {
  for (const value of values) {
    select.insertAdjacentHTML("beforeend", `<option value="${escapeHtml(value)}">${escapeHtml(value)}</option>`);
  }
}

function populateFilters() {
  const items = state.manifest.items;
  addOptions(els.source, [...new Set(items.map((item) => item.source))].sort());
  addOptions(els.status, [...new Set(items.map((item) => item.status))].sort());
  addOptions(els.format, state.manifest.totals.formats || []);
  addOptions(els.category, (state.manifest.totals.categories || []).map((entry) => entry.name));
}

function groupAssetsByCategory(items) {
  const groups = new Map();
  for (const item of items) {
    const category = item.category || "Uncategorized";
    if (!groups.has(category)) groups.set(category, []);
    groups.get(category).push(item);
  }

  return [...groups.entries()]
    .sort(([left], [right]) => categorySortKey(left) - categorySortKey(right) || left.localeCompare(right))
    .map(([category, assets]) => ({
      category,
      assets: assets.sort(
        (left, right) =>
          left.collection.localeCompare(right.collection) ||
          left.name.localeCompare(right.name)
      ),
    }));
}

function filteredAssets() {
  return state.manifest.items.filter(passesFiltersForItem);
}

function renderAssetCard(item) {
  return `
    <button class="asset-card" type="button" data-asset="${escapeHtml(item.id)}">
      <div class="thumb"><img src="${escapeHtml(item.preview)}" alt="${escapeHtml(item.name)}" loading="lazy"></div>
      <div class="card-body">
        <p class="asset-id">${escapeHtml(item.catalogId)}</p>
        <p class="card-meta">${escapeHtml(item.source)} / ${escapeHtml(item.collection)}</p>
        <h3>${escapeHtml(item.name)}</h3>
        <div class="formats">${formatList(item.formats)}</div>
        <p class="muted">${escapeHtml(item.status)}</p>
      </div>
    </button>
  `;
}

function renderCategorySections() {
  const assets = filteredAssets();
  const groups = groupAssetsByCategory(assets);

  els.collectionGrid.hidden = true;
  els.assetGrid.hidden = false;
  els.back.hidden = true;
  els.title.textContent = "Assets by Category";
  els.empty.hidden = assets.length > 0;

  els.assetGrid.innerHTML = groups
    .map(({ category, assets: categoryAssets }) => `
      <section class="category-section">
        <div class="category-head">
          <div>
            <p class="eyebrow">${escapeHtml(category)}</p>
            <h3>${escapeHtml(category)}</h3>
          </div>
          <span>${categoryAssets.length} item${categoryAssets.length === 1 ? "" : "s"}</span>
        </div>
        <div class="category-grid">
          ${categoryAssets.map(renderAssetCard).join("")}
        </div>
      </section>
    `)
    .join("");
}

function showAsset(id) {
  const item = state.manifest.items.find((entry) => entry.id === id);
  if (!item) return;
  els.dialogImage.src = item.preview;
  els.dialogImage.alt = item.name;
  els.dialogTitle.textContent = item.name;
  els.dialogSource.textContent = `${item.category} - ${item.source} - ${item.collection}`;
  els.dialogMeta.innerHTML = [
    ["ID", item.catalogId],
    ["Category", item.category],
    ["SSOT ID", item.ssotId],
    ["Public asset ID", item.publicAssetId],
    ["Readiness", item.readiness],
    ["Approval", item.approval],
    ["Status", item.status],
    ["License", item.license],
    ["Formats", (item.formats || []).join(", ")],
    ["Collection", item.collection],
    ["Local model path", item.modelPath],
  ]
    .map(([key, value]) => `<dt>${escapeHtml(key)}</dt><dd>${escapeHtml(value)}</dd>`)
    .join("");
  els.dialog.showModal();
}

function render() {
  renderCategorySections();
}

function getManifestUrl() {
  return document.querySelector("[data-manifest]")?.dataset.manifest || "assets-manifest.json";
}

function normalizeManifest(manifest) {
  if (!Array.isArray(manifest.collections) || !Array.isArray(manifest.items)) {
    throw new Error("Manifest missing required collections/items arrays.");
  }
  return {
    ...manifest,
    collections: manifest.collections,
    items: manifest.items,
    totals: manifest.totals || {},
  };
}

async function init() {
  const response = await fetch(getManifestUrl(), { cache: "no-store" });
  if (!response.ok) throw new Error(`Unable to load manifest: ${response.status}`);
  state.manifest = normalizeManifest(await response.json());
  renderStats();
  populateFilters();
  render();
}

els.search.addEventListener("input", (event) => {
  state.search = event.target.value;
  render();
});

els.source.addEventListener("change", (event) => {
  state.source = event.target.value;
  render();
});

els.status.addEventListener("change", (event) => {
  state.status = event.target.value;
  render();
});

els.format.addEventListener("change", (event) => {
  state.format = event.target.value;
  render();
});

els.category.addEventListener("change", (event) => {
  state.category = event.target.value;
  render();
});

els.assetGrid.addEventListener("click", (event) => {
  const card = event.target.closest("[data-asset]");
  if (!card) return;
  showAsset(card.dataset.asset);
});

els.dialogClose.addEventListener("click", () => els.dialog.close());

init().catch((error) => {
  console.error(error);
  els.empty.hidden = false;
  els.empty.textContent = "Asset manifest failed to load.";
});
