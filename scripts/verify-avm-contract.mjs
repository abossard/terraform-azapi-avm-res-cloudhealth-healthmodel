#!/usr/bin/env node
/**
 * Hardened Cross-AVM Contract & Anti-Preview Regression Guard.
 * Enforces cloudhealth-avm-contract.json (pinned API version, pinned OpenAPI SHA-256,
 * zero preview CloudHealth APIs, zero removed schema fields, zero disabled schema_validation_enabled
 * on CloudHealth resources including via variable indirection, zero modtm, zero empty replace_triggers_refs).
 */
import crypto from "node:crypto";
import fs from "node:fs";
import path from "node:path";

function parseArgs(argv) {
  const args = {};
  for (let i = 2; i < argv.length; i++) {
    if (argv[i].startsWith("--")) {
      args[argv[i].slice(2)] = argv[i + 1];
      i++;
    }
  }
  return args;
}

function walk(dir, exts, out = []) {
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    if (entry.name === ".git" || entry.name === ".terraform" || entry.name === "node_modules") continue;
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) walk(full, exts, out);
    else if (exts.some((e) => entry.name.endsWith(e))) out.push(full);
  }
  return out;
}

function extractHclResourceBlocks(text) {
  const blocks = [];
  const re = /resource\s+"(azapi_resource|azapi_update_resource)"\s+"([^"]+)"\s*\{/g;
  let m;
  while ((m = re.exec(text)) !== null) {
    let depth = 1;
    let i = m.index + m[0].length;
    while (i < text.length && depth > 0) {
      if (text[i] === "{") depth++;
      else if (text[i] === "}") depth--;
      i++;
    }
    blocks.push({ resourceType: m[1], name: m[2], body: text.slice(m.index, i) });
  }
  return blocks;
}

function checkRepo(kind, root, contractPath, schemaPath) {
  const contract = JSON.parse(fs.readFileSync(contractPath, "utf8"));
  const expectedApi = contract.stableApiVersion;
  if (!expectedApi || expectedApi.includes("preview")) {
    throw new Error(`Contract stableApiVersion must be non-preview, got: ${expectedApi}`);
  }
  const violations = [];

  if (schemaPath) {
    const raw = fs.readFileSync(schemaPath);
    const spec = JSON.parse(raw.toString("utf8"));
    if (spec.info?.version !== expectedApi) {
      violations.push({
        file: schemaPath,
        rule: "schema-version-matches-contract",
        detail: `OpenAPI version ${spec.info?.version} != contract ${expectedApi}`,
      });
    }
    if (contract.pinnedSchemaSha256) {
      const sha = crypto.createHash("sha256").update(raw).digest("hex");
      if (sha !== contract.pinnedSchemaSha256) {
        violations.push({
          file: schemaPath,
          rule: "schema-sha256-matches-contract",
          detail: `SHA-256 ${sha} != pinned ${contract.pinnedSchemaSha256}`,
        });
      }
    }
  }

  const exts = kind === "bicep" ? [".bicep"] : [".tf"];
  const files = walk(root, exts);

  for (const file of files) {
    const rel = path.relative(root, file);
    const txt = fs.readFileSync(file, "utf8");

    // 1. Every Microsoft.CloudHealth resource type MUST pin exact stable API version
    for (const m of txt.matchAll(/Microsoft\.CloudHealth\/[a-zA-Z/]+@([0-9]{4}-[0-9]{2}-[0-9]{2}(?:-preview)?)/g)) {
      if (m[1] !== expectedApi) {
        violations.push({
          file: rel,
          rule: "stable-cloudhealth-api",
          detail: `${m[0]} (expected @${expectedApi})`,
        });
      }
    }

    // 2. Forbid removed preview fields
    for (const removed of ["lookBackWindow", "look_back_window"]) {
      if (txt.includes(removed)) {
        violations.push({ file: rel, rule: "removed-schema-field", detail: removed });
      }
    }

    if (kind === "terraform") {
      // 3. Forbid modtm (TFFR3) except inside `removed { from = modtm_telemetry... }` state migration blocks
      const withoutRemoved = txt.replace(/removed\s*\{[\s\S]*?\}/g, "");
      if (/\bmodtm\b/.test(withoutRemoved)) {
        violations.push({ file: rel, rule: "TFFR3-no-modtm", detail: "active modtm reference found outside removed{} migration block" });
      }

      // 4. Forbid empty replace_triggers_refs = [] (TFFR5)
      if (/replace_triggers_refs\s*=\s*\[\s*\]/.test(txt)) {
        violations.push({ file: rel, rule: "TFFR5-omit-empty-replace-triggers", detail: "replace_triggers_refs = []" });
      }

      // 5. Inspect every azapi_resource / azapi_update_resource block directly (catches variable-indirected types too!)
      for (const blk of extractHclResourceBlocks(txt)) {
        const isDiag = /diagnostic_setting|insights_diagnostic_settings|Microsoft\.Insights\/diagnosticSettings/.test(blk.body);
        if (!isDiag && /schema_validation_enabled\s*=\s*false/.test(blk.body)) {
          violations.push({
            file: rel,
            rule: "no-disabled-cloudhealth-schema-validation",
            detail: `${blk.resourceType}.${blk.name} sets schema_validation_enabled = false`,
          });
        }
      }
    }
  }

  if (kind === "terraform") {
    if (!fs.existsSync(path.join(root, "metadata.json"))) {
      violations.push({ file: "metadata.json", rule: "avm-metadata-required", detail: "root metadata.json missing" });
    }
  }
  if (kind === "bicep") {
    const metaPath = path.join(root, "metadata.json");
    if (fs.existsSync(metaPath)) {
      const meta = JSON.parse(fs.readFileSync(metaPath, "utf8"));
      if (!Array.isArray(meta.owners) || meta.owners.length === 0) {
        violations.push({ file: "metadata.json", rule: "bicep-owners-required", detail: "owners array is empty" });
      }
    }
  }

  return {
    kind,
    root,
    expectedApi,
    filesScanned: files.length,
    violationCount: violations.length,
    violations,
  };
}

const args = parseArgs(process.argv);
if (!args.kind || !args.target || !args.contract) {
  console.error("Usage: verify-avm-contract.mjs --kind <bicep|terraform> --target <dir> --contract <contract.json> [--schema <openapi.json>]");
  process.exit(2);
}
const res = checkRepo(args.kind, args.target, args.contract, args.schema);
process.stdout.write(JSON.stringify(res, null, 2) + "\n");
if (res.violationCount > 0) process.exitCode = 1;
