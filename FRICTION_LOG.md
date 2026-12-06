# Gemara Newcomer Friction Log (Dec 6–7, 2026)

Environment tested on a clean setup:
- macOS (`darwin/arm64`), Go `1.26.1`, `cue v0.18.0`, Node `v22+`, Python `3.14`
- Packages tested: `github.com/gemaraproj/gemara@v1.6.0`, `go-gemara@v0.12.0` & `v0.13.0`, `gemara-python@0.1.0`, `@gemara/react@0.2.2`, `gemara-mcp@v0.6.0`

*(Already-tracked items I skipped to avoid duplicating open issues/PRs: `GOBIN` lookup in `website#75`, OSCAL walkthrough install in `website#77`, `cue@latest` needing Go 1.26 in `website#79`, and `metadata.cue` formatting under `cue v0.18.0` in `gemara#666`.)*

---

## Ranked Friction Summary

| ID | Area / Page | What docs implied / I expected | What actually happened | Severity (1–5) | Suggested fix |
| :--- | :--- | :--- | :--- | :---: | :--- |
| **F-01** | `how-to/publish-bundle/` | "Before you start" asks for an artifact that passes `cue vet` **and** says `metadata.mapping-references.url` can be `file://`, `http://`, `https://`, **"or a plain path"**. | Used `./02-capability-catalog.yaml` while building a local chain. Both `cue vet` (`v1.6.0`, `#URL` regex) and `gemara-python` (`0.1.0`) **rejected** the bare path. Even though `go-gemara`'s `fetcher.URI` opens bare paths in Go, an artifact with a plain path cannot pass `cue vet`. | **4** | Update `how-to/publish-bundle/` to require URI schemes (`file://` or `https://`) in `mapping-references.url` so artifacts remain schema-valid. |
| **F-02** | `sdk/go-sdk.md` | Page says to install via `go get github.com/gemaraproj/go-gemara`, then shows OSCAL and SARIF snippets importing `gemaraconv`. | On a fresh `go mod init` (`go-gemara v0.13.0`), `go run .` fails with three `missing go.sum entry` errors for `github.com/defenseunicorns/go-oscal/...` unless you explicitly `go get github.com/gemaraproj/go-gemara/gemaraconv` (or `go mod tidy`). | **4** | Add `go get github.com/gemaraproj/go-gemara/gemaraconv` alongside the conversion sections on `sdk/go-sdk.md` (matching `website#77` on `export-oscal`). |
| **F-03** | `sdk/react-sdk.md` | Server Component example writes `if (!isControlCatalog(parsed)) { throw new Error('Invalid ControlCatalog document'); }` with no validation caveat. | Tested `@gemara/react@0.2.2`: `isControlCatalog({ metadata: { type: "ControlCatalog" } })` returns `true` (missing `title`, `id`, `author`, `groups`), and also returns `true` on the First Tutorial's broken Step 3 YAML (`group: EXAMPLE.WEB.ACESS`). It only checks `metadata.type`. | **4** | Add a short *Validation vs. Type Guards* note on `sdk/react-sdk.md` (similar to `sdk/python-sdk.md`), clarifying that `is*` helpers only narrow `metadata.type` and don't replace `cue vet`. |
| **F-04** | Cross-SDK & MCP versions (`sdk/index.md`) | Tutorials teach `gemara-version: "1.6.0"`, so a newcomer expects first-party tools/SDKs to accept valid v1 minor additions. | `go-gemara v0.13.0` (`v1.5.0`), `gemara-python 0.1.0` (`v1.5.0`), `@gemara/react 0.2.2` (`v1.3.0`), and `gemara-mcp v0.6.0` (`go-gemara v0.10.0` + `cuelang.org/go v0.17.1`) all sit on older versions. Passing a newer minor `EntityType` (`author.type: Group`) into `gemara-python 0.1.0` throws a `ValidationError`. | **3** | Tracked for Go in `go-gemara#130` and docs in `website#78`; `gemara-python` will need the same unknown-enum reader tolerance alongside its v1.6.0 sync (`gemara-python#33`). |
| **F-05** | `gemara-mcp/.github/*.yaml` | Looked at `gemara-mcp/.github/{capabilities,controls,threats}.yaml` as an example of Gemara dogfooding itself. | All three files target `v1.2.0`, all three reuse the exact same `metadata.id: GEMARAPROJ.GEMARA.MCP`, and `threats.yaml` has a `mapping-references` item with no `url` (fails v1.6.0 `#ThreatCatalog`). | **3** | Migrate those three files to `1.6.0` with distinct catalog IDs (`...MCP.CAP`, `...MCP.THR`, `...MCP.CTL`) as part of the dogfooding work. |
| **F-06** | `how-to/publish-bundle/` | Expected version alignment with `sdk/index.md` (`go-gemara v0.13.0`). | `how-to/publish-bundle/index.md` still pins `go get github.com/gemaraproj/go-gemara@v0.12.0`. (Tested the snippet on `v0.12.0`—it packs cleanly with `0` warnings and `2` resolved imports.) | **2** | Bump the pinned `go get` example to `v0.13.0` when refreshing how-to guides. |
| **F-07** | `website` `.github/workflows/deploy.yml` | Expected CI to validate all published tutorial and `how-to/` YAML files. | `deploy.yml` only runs `cue vet` on `how-to/policy/policy-example.yaml`, skipping the other 6 standalone `how-to/` YAML artifacts. | **2** | Validate all 7 standalone YAML examples in `deploy.yml` (related to open `website#59`). |
| **F-08** | `how-to/risk-catalog/` & `how-to/control-catalog/` | Expected `remarks` on threat/control mappings to explain *why* an imported entry applies, rather than repeating its title (`community#19`). | `risk-catalog-example.yaml` repeated `"Older Resource Versions are Used"` twice and `"Container Image Tampering or Poisoning"` verbatim; `control-catalog.yaml` L68 repeats `Prevent access from untrusted entities`. | **2** | Opened a PR on `gemaraproj/website` fixing `how-to/risk-catalog/` (+ two typos in `index.md`). `control-catalog.yaml` L68 can follow the same pattern. |

---

## Quick Reproduction Snippets (Top 3 Unfiled Items)

### F-01: Plain path in `mapping-references.url` fails `cue vet`
```sh
cat << 'EOF' > /tmp/plain-path-threat.yaml
title: Demo
metadata:
  id: DEMO.THR
  type: ThreatCatalog
  gemara-version: "1.6.0"
  description: Demo threat catalog
  author: { id: dev, name: Dev, type: Human }
  mapping-references:
    - id: DEMO.CAP
      title: Demo Capabilities
      version: "0.1.0"
      url: ./capabilities.yaml
EOF

cue vet -c -d '#ThreatCatalog' github.com/gemaraproj/gemara@v1.6.0 /tmp/plain-path-threat.yaml
# metadata."mapping-references".0.url: invalid value "./capabilities.yaml"
# (out of bound =~"^[a-zA-Z][a-zA-Z0-9+.-]*:[^\\s]+$")
```

### F-02: `sdk/go-sdk.md` install command misses `gemaraconv` transitive `go.sum` entries
```sh
mkdir /tmp/gosdk-repro && cd /tmp/gosdk-repro
go mod init gosdk-repro
go get github.com/gemaraproj/go-gemara
# Importing github.com/gemaraproj/go-gemara/gemaraconv (as shown in Converting to OSCAL / SARIF) fails:
# missing go.sum entry for module providing package github.com/defenseunicorns/go-oscal/src/pkg/uuid
```

### F-03: `@gemara/react` `isControlCatalog` accepts empty/broken catalogs
```sh
node --input-type=module -e '
import { isControlCatalog } from "@gemara/react";
console.log(isControlCatalog({ metadata: { type: "ControlCatalog" } })); // prints true
'
```
