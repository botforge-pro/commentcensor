.DEFAULT_GOAL := build

.PHONY: install install-pages pages format lint comments test-build test build

install:
	python -m pip install -e ".[dev]"

install-pages:
	python -m pip install -e ".[pages]"

pages:
	mkdir -p build/pages
	python -m markdown -x fenced_code -x toc MANIFESTO.md -f build/manifesto.html
	cat pages/header.html build/manifesto.html pages/footer.html > build/pages/index.html
	cp pages/manifesto.css build/pages/

format:
	python -m ruff check --fix src tests
	python -m ruff format src tests

comments:
	commentcensor .

lint: comments
	python -m ruff check src tests
	python -m ruff format --check src tests

test-build:
	python -m compileall -q src tests

test:
	python -m pytest -q

build: lint test-build test
	python -m build
