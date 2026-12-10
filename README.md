Run docker
docker compose up -d
cd backend
migrate -path db/migrations -database "postgres://pos:pos123@localhost:5433/pos?sslmode=disable" up
cd backend
go run ./cmd/server
cd web
npm run dev
