.PHONY: lint lint-ci template unittest ci clean helm-docs helm-docs-check docs-check act act-lint act-unittest

# Lint chart (strict mode)
lint:
	helm lint charts/repo-settings --strict

# Lint chart with all CI value files
lint-ci:
	@for f in charts/repo-settings/ci/*.yaml; do \
		echo "=== Linting with $${f} ==="; \
		helm lint charts/repo-settings --strict -f "$${f}"; \
	done

# Render templates with each CI values file. The chart requires credentials
# (or config.allowUnauthenticated) to render, so a bare `helm template` with
# no values is expected to fail — see ci/ for the renderable configurations.
template:
	@for f in charts/repo-settings/ci/*.yaml; do \
		echo "=== Rendering with $${f} ==="; \
		helm template test charts/repo-settings -f "$${f}" > /dev/null; \
	done

# Run unit tests
unittest:
	helm unittest charts/repo-settings

# Run all local checks
ci: lint lint-ci template unittest helm-docs-check docs-check

# Generate helm documentation
helm-docs:
	helm-docs

# Check that helm documentation is up to date
helm-docs-check:
	helm-docs
	@git diff --quiet -- charts/*/README.md || (echo "ERROR: README.md is out of date. Run 'make helm-docs' and commit the changes." && exit 1)

# Check that docs/content matches the chart: every value and template is
# documented in English and French. Runs helm-docs first, because the check
# reads the generated README as the list of public chart values. The pages
# render only inside the repositories-settings site, which checks their links.
docs-check: helm-docs
	node docs/scripts/check-docs.js

# Clean generated artifacts
clean:
	rm -f rendered.yaml

# Run all CI jobs locally with act
act:
	act pull_request --workflows .github/workflows/ci.yml

# Run individual CI jobs locally with act
act-lint:
	act pull_request --workflows .github/workflows/ci.yml --job helm-lint

act-unittest:
	act pull_request --workflows .github/workflows/ci.yml --job helm-unittest
