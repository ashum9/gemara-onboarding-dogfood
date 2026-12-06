#!/usr/bin/env bash
set -euo pipefail

export PATH="$PATH:$(go env GOPATH)/bin:$(go env GOBIN)"
SPEC="${GEMARA_SPEC_REF:-github.com/gemaraproj/gemara@v1.6.0}"

checks=(
  "#GuidanceCatalog:dogfood/01-guidance-catalog.yaml"
  "#CapabilityCatalog:dogfood/02-capability-catalog.yaml"
  "#ThreatCatalog:dogfood/03-threat-catalog.yaml"
  "#ControlCatalog:dogfood/04-control-catalog.yaml"
  "#RiskCatalog:dogfood/05-risk-catalog.yaml"
  "#Policy:dogfood/06-policy.yaml"
)

echo "Validating 6 Gemara self-application artifacts against ${SPEC}..."
for entry in "${checks[@]}"; do
  def="${entry%%:*}"
  file="${entry#*:}"
  cue vet -c -d "${def}" "${SPEC}" "${file}"
  echo "  PASS  ${file} (${def})"
done

echo "All 6 artifacts validated cleanly."
