.PHONY: up down reset status shell verify lab-juice lab-nodegoat

up:
	docker compose --profile "*" up -d --build

down:
	docker compose --profile "*" down

reset:
	docker compose --profile "*" down
	docker compose --profile "*" up -d --build

status:
	docker compose --profile "*" ps

shell:
	docker compose exec kali /bin/bash

verify:
	./scripts/verify-arch.sh
	./scripts/verify-isolation.sh

lab-juice:
	docker compose --profile juice up -d

lab-nodegoat:
	docker compose --profile nodegoat up -d