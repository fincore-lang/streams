FINC ?= finc

.PHONY: build test bench mem up down logs consume-alerts

build:
	mkdir -p bin
	$(FINC) build -o bin/finc-streams .

test: build
	./bin/finc-streams --test
	$(FINC) test ./topology
	$(FINC) test ./kafka

bench: build
	./bin/finc-streams --bench

mem:
	$(FINC) mem .

up: build
	docker compose up -d --build

down:
	docker compose down -v

logs:
	docker compose logs -f finc-streams

consume-alerts:
	docker compose exec redpanda rpk topic consume fraud-alerts --brokers 172.28.0.10:9092 -o start
