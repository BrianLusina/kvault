# Installs dependencies
install:
	pipenv install

lint-pylint: ## runs linting
	poetry run pylint kvault

lint-mypy: ## runs type checking
	poetry run mypy .

lint-flake8: ## Runs formatting with flake8
	poetry run flake8 kvault

lint-black: ## Runs formatting with black
	poetry run black kvault

lint: lint-black lint-flake8 lint-mypy lint-pylint

test: # runs tests
	poetry run pytest

build: # builds and packages the application
	poetry self add "poetry-dynamic-versioning[plugin]"
	poetry build

test-cover: # Runs tests with coverage
	poetry run pytest --cov=kvault tests/

pre-commit-install: # installs pre commit hooks
	poetry run pre-commit install

pre-commit: # runs pre commit hooks
	poetry run pre-commit run --all-files

publish: build # publishes library to PyPI
	poetry run twine upload --verbose -u '__token__' dist/*

start: ## starts server
	python kvault.py

LIKEC4 = npx -y likec4@1.62.0
DIAGRAM_SOURCES = docs/architecture
DIAGRAM_HASH = docs/diagrams/SOURCES.sha256

diagrams: ## exports the LikeC4 views in docs/architecture to PNGs in docs/diagrams
	$(LIKEC4) validate $(DIAGRAM_SOURCES)
	$(LIKEC4) export png $(DIAGRAM_SOURCES) -o docs/diagrams --flat
	@hash=$$(cat $(DIAGRAM_SOURCES)/*.c4 | shasum -a 256 | cut -d' ' -f1) && test -n "$$hash" \
		&& echo "$$hash" > $(DIAGRAM_HASH) \
		|| { echo "could not hash $(DIAGRAM_SOURCES)/*.c4; is shasum installed?"; exit 1; }

diagrams-check: ## fails if the LikeC4 model is invalid or changed since the PNGs were last exported
	$(LIKEC4) validate $(DIAGRAM_SOURCES)
	@test "$$(cat $(DIAGRAM_SOURCES)/*.c4 | shasum -a 256 | cut -d' ' -f1)" = "$$(cat $(DIAGRAM_HASH))" \
		|| (echo "docs/architecture changed since docs/diagrams was exported; run 'make diagrams' and commit the result" && exit 1)
	@for view in $$(sed -nE 's/^[[:space:]]*view[[:space:]]+([A-Za-z0-9_]+).*/\1/p' $(DIAGRAM_SOURCES)/*.c4); do \
		test -f docs/diagrams/$$view.png \
			|| { echo "docs/diagrams/$$view.png is missing; run 'make diagrams' and commit the result"; exit 1; }; \
	done
