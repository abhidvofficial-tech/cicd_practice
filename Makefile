.PHONY: test lint run

test:
	python3 -m pytest

lint:
	./scripts/lint.sh

run:
	./scripts/run_local.sh
