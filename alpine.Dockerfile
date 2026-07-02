# --- Build stage ---
FROM golang:1.24-alpine AS builder

WORKDIR /app

COPY main.go ./

# Generate go.mod & go.sum otomatis di dalam image, jadi kamu tidak perlu
# install Go di mesin lokal sama sekali. `go mod tidy` akan otomatis mencari
# versi dependency yang kompatibel satu sama lain berdasarkan import di main.go
# (lebih aman daripada pin versi manual yang bisa saling konflik).
ENV GOFLAGS=-mod=mod
ENV GOPROXY=https://proxy.golang.org,direct

RUN go mod init docker-neo4j-sync
RUN go mod tidy -v

RUN CGO_ENABLED=0 GOOS=linux go build -o docker-neo4j-sync .

# --- Runtime stage ---
FROM alpine:3.20

RUN apk add --no-cache ca-certificates

WORKDIR /app
COPY --from=builder /app/docker-neo4j-sync .

ENTRYPOINT ["./docker-neo4j-sync"]