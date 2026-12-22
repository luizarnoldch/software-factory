FROM golang:1.27-alpine AS build
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /out/ ./cmd/...

# Alpine y no distroless: el healthcheck de Compose necesita wget.
FROM alpine:3.25
COPY --from=build /out/ /usr/local/bin/
USER 10001:10001
EXPOSE 8080 9091
# El servicio `migrate` de Compose usa esta misma imagen con el otro binario.
ENTRYPOINT ["/usr/local/bin/api"]
