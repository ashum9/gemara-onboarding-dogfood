# Gemara Onboarding & Dogfooding Prototype

While preparing for the OpenSSF Winter–Spring 2027 **Dogfooding Gemara's Onboarding** mentorship, I worked through the Gemara tutorials, SDK guides (`go-gemara`, `gemara-python`, `@gemara/react`), and `gemara-mcp` from scratch as a newcomer to GRC and CUE.

This repository holds two things from that walkthrough:

1. **[`FRICTION_LOG.md`](./FRICTION_LOG.md)** — 8 concrete friction items (ranked by severity, with exact reproduction commands) that I hit while following the docs and running the published packages on a clean setup.
2. **[`dogfood/`](./dogfood/)** — A small, end-to-end **Layer 1 → Layer 2 → Layer 3 Gemara artifact chain modeling Gemara itself**, validated against `github.com/gemaraproj/gemara@v1.6.0` with `cue vet` and `gemara-python`.

---

## Artifact Chain (`dogfood/`)

Rather than modeling a toy web service, these six files capture real design rules, capabilities, failure modes, CI gates, risks, and OSPS Baseline adoption from the `gemaraproj` repositories:

| Layer | File | Schema | What it models for Gemara |
| :---: | :--- | :--- | :--- |
| **1** | [`dogfood/01-guidance-catalog.yaml`](./dogfood/01-guidance-catalog.yaml) | `#GuidanceCatalog` | Core modeling & compatibility rules from `.coderabbit/philosophy.md` (intent-only fields, no minted UUIDs, strict 7-layer directionality, additive minor releases). |
| **2** | [`dogfood/02-capability-catalog.yaml`](./dogfood/02-capability-catalog.yaml) | `#CapabilityCatalog` | Core capabilities across `gemara` (CUE + OpenAPI projection), generated SDKs (`go-gemara`, `gemara-python`, `@gemara/react`), CLI/MCP validators (`grcli`, `gemara-mcp`), and `website`. |
| **2** | [`dogfood/03-threat-catalog.yaml`](./dogfood/03-threat-catalog.yaml) | `#ThreatCatalog` | Concrete drift & onboarding failure modes observed in the repos: unflagged `allOf`/`x-rules` tightenings (`gemara#663`, `#667`), divergent verdicts across `cue vet` / `grcli` / `gemara-mcp` (`enhancements#2`), SDK spec lag, and unvalidated docs snippets. |
| **2** | [`dogfood/04-control-catalog.yaml`](./dogfood/04-control-catalog.yaml) | `#ControlCatalog` | CI self-checks and pre-release gates scoped across `spec-repo`, `sdk-repos`, and `docs-repo` (`cuefmtcheck`, `genopenapi`, `breaking-check`, canonical fixture parity, and `cue vet` across all tutorial YAMLs). |
| **3** | [`dogfood/05-risk-catalog.yaml`](./dogfood/05-risk-catalog.yaml) | `#RiskCatalog` | Project-level risks ranked under `stability` (`appetite: Low`) and `onboarding` (`appetite: Moderate`). |
| **3** | [`dogfood/06-policy.yaml`](./dogfood/06-policy.yaml) | `#Policy` | Draft self-governance policy importing `GEMARA.GD`, `OSPS.Baseline` (`OSPS-AC-03`, `OSPS-LE-01`, `OSPS-QA-04` per `CONTRIBUTING.md`), and `GEMARA.CTL` to mitigate `GEMARA.RSK.01` and `GEMARA.RSK.02`. |

---

## Validate Locally

Requires Go and `cue` (`go install cuelang.org/go/cmd/cue@v0.18.0`):

```bash
./validate.sh
```

Output:
```text
Validating 6 Gemara self-application artifacts against github.com/gemaraproj/gemara@v1.6.0...
  PASS  dogfood/01-guidance-catalog.yaml (#GuidanceCatalog)
  PASS  dogfood/02-capability-catalog.yaml (#CapabilityCatalog)
  PASS  dogfood/03-threat-catalog.yaml (#ThreatCatalog)
  PASS  dogfood/04-control-catalog.yaml (#ControlCatalog)
  PASS  dogfood/05-risk-catalog.yaml (#RiskCatalog)
  PASS  dogfood/06-policy.yaml (#Policy)
All 6 artifacts validated cleanly.
```

---

## Notes from Dogfooding

- Writing a multi-file local chain immediately surfaced **F-01**: `how-to/publish-bundle/` says `metadata.mapping-references.url` accepts a plain path (e.g. `./02-capability-catalog.yaml`), which `go-gemara`'s `fetcher.URI` supports—but `cue vet` (`#URL`) and `gemara-python` both reject plain paths without a URI scheme.
- `cue vet` checks single-file structural and in-file reference rules (`groups`, `applicability-groups`), while cross-file `entry-id` / `reference-id` integrity across the 6 files currently relies on human/SDK resolution (matching the gap discussed in `gemaraproj/gemara#584`).

*AI disclosure: an AI coding assistant helped with the helper script and the first draft of the YAML files. I ran every command, SDK test and `cue vet` check myself and edited the results.*
