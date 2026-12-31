#!/usr/bin/env node
// Regenerates Tests/WurdaMapUITests/Fixtures/web-parity-golden.json from a wurda-web checkout.
//
// Usage:
//   node Tests/WurdaMapUITests/Fixtures/generate-golden.mjs /path/to/wurda-web
//
// Requires rolldown from wurda-web/node_modules (installed via npm ci in wurda-web).
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";

const here = path.dirname(fileURLToPath(import.meta.url));
const webRoot = process.argv[2];
if (!webRoot) {
  console.error("Usage: node generate-golden.mjs /path/to/wurda-web");
  process.exit(1);
}

const rolldownUrl = pathToFileURL(path.join(webRoot, "node_modules/rolldown/dist/index.mjs")).href;
const { rolldown } = await import(rolldownUrl);

const tmpDir = fs.mkdtempSync(path.join(os.tmpdir(), "wurda-map-golden-"));
const entryPath = path.join(tmpDir, "entry.ts");
const bundlePath = path.join(tmpDir, "bundle.mjs");
fs.writeFileSync(
  entryPath,
  [
    `export * from ${JSON.stringify(path.join(webRoot, "src/lib/inscriptionsFilter.ts"))};`,
    `export * from ${JSON.stringify(path.join(webRoot, "src/lib/inscriptionsFacets.ts"))};`,
    `export * from ${JSON.stringify(path.join(webRoot, "src/lib/mapProjection.ts"))};`,
  ].join("\n"),
);

const bundle = await rolldown({ input: entryPath, platform: "node" });
await bundle.write({ file: bundlePath, format: "esm" });
await bundle.close();

const lib = await import(pathToFileURL(bundlePath).href);
const existing = JSON.parse(fs.readFileSync(path.join(here, "web-parity-golden.json"), "utf8"));

const projectionPoints = existing.projectionPoints.map((p) => {
  const xy = lib.projectLonLat(p.lon, p.lat);
  return { name: p.name, lon: p.lon, lat: p.lat, x: xy.x, y: xy.y };
});

const rawInscriptions = existing.inscriptions.map((i) => ({
  id: i.id,
  signum: i.signum,
  corpus: i.corpus,
  find_place: {
    place: i.findPlace.place,
    parish: i.findPlace.parish,
    district: i.findPlace.district,
    municipality: i.findPlace.municipality,
    country: i.findPlace.country,
    unknown_provenance: i.findPlace.unknownProvenance,
    coordinates: i.findPlace.coordinates,
  },
  object_type_sv: null,
  object_type_en: i.objectTypeEn,
  dating: { text: "Viking Age", period: "viking_age", year_from: null, year_to: null },
  transliteration: i.transliteration,
  runes: null,
  rune_variant: i.runeVariant,
  attests_count: i.attestsCount,
  title_en: i.titleEn,
  title_de: i.titleDe,
  region_label: i.regionLabel,
}));

const prepared = lib.prepareInscriptions(rawInscriptions, existing.facets, new Set(existing.photoIds));
const wordSet = new Set(existing.wordIds);

const filterCases = existing.filterCases.map((c) => {
  const res = lib.evaluateInscriptionsFilters(prepared, c, c.word ? wordSet : null);
  return {
    name: c.name,
    age: c.age,
    regions: c.regions,
    objects: c.objects,
    materials: c.materials,
    runes: c.runes,
    more: c.more,
    q: c.q,
    word: c.word,
    expectedIds: res.filtered.map((i) => i.id),
    expectedCount: res.filtered.length,
    expectedAgeCounts: res.counts.age,
    expectedRegionCounts: res.counts.region,
    expectedObjectCounts: res.counts.object,
    expectedMaterialCounts: res.counts.material,
    expectedRunesCounts: res.counts.runes,
    expectedMoreCounts: res.counts.more,
  };
});

fs.writeFileSync(
  path.join(here, "web-parity-golden.json"),
  JSON.stringify({ ...existing, projectionPoints, filterCases }, null, 2) + "\n",
);
fs.rmSync(tmpDir, { recursive: true, force: true });
console.log(`Regenerated web-parity-golden.json (${filterCases.length} cases, ${projectionPoints.length} points).`);
