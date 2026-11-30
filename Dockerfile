FROM docker.io/golang:1.27.4-bookworm@sha256:ce59b41415e2524ae99926fe1f37ce48ba8c194dcbd2a56a65436cdcefa2bd34 AS build
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
ARG LDFLAGS="-s -w"
RUN CGO_ENABLED=0 GOOS=linux go build -ldflags="${LDFLAGS}" -o /glovebox .

FROM gcr.io/distroless/static-debian12:nonroot
COPY --from=build /glovebox /glovebox
COPY configs/default-config.json /etc/glovebox/config.json
COPY configs/default-rules.json /etc/glovebox/rules.json
USER nonroot:nonroot
ENTRYPOINT ["/glovebox"]
CMD ["--config", "/etc/glovebox/config.json"]
