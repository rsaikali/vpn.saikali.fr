.PHONY: up down logs deploy peer

up:
	docker compose up -d

down:
	docker compose down

logs:
	docker compose logs -f

deploy:
	git pull origin main
	docker compose pull
	docker compose up -d

# Show QR code for a peer: make peer PEER=phone
peer:
	docker compose exec wireguard /app/show-peer $(or $(PEER),phone)
