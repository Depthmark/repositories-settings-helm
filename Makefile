.PHONY: lint lint-ci template unittest ci clean helm-docs helm-docs-check

# Lint chart (strict mode)
lint:
	helm lint charts/hello-world --strict

# Lint chart with all CI value files
lint-ci:
	@for f in charts/hello-world/ci/*.yaml; do \
		echo "=== Linting with $${f} ==="; \
		helm lint charts/hello-world --strict -f "$${f}"; \
	done

# Render templates
template:
	helm template test charts/hello-world

# Run unit tests
unittest:
	helm unittest charts/hello-world

# Run all local checks
ci: lint lint-ci template unittest helm-docs-check

# Generate helm documentation
helm-docs:
	helm-docs

# Check that helm documentation is up to date
helm-docs-check:
	helm-docs
	@git diff --quiet -- charts/*/README.md || (echo "ERROR: README.md is out of date. Run 'make helm-docs' and commit the changes." && exit 1)

# Clean generated artifacts
clean:
	rm -f rendered.yaml
