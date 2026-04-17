# Build stage
FROM golang:1.26.2-trixie AS builder

WORKDIR /app

# Copy go.mod and go.sum to the workspace
COPY go.mod go.sum ./

RUN go mod download

# Copy the entire source code to the workspace
COPY . .

# Compile the Go application
RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 \
    go build -ldflags="-w -s" -o /app/server .

# Final stage
FROM scratch

# Copy the compiled binary from the builder stage
COPY --from=builder /app/server /server

# Copy the initial tasks.json file
COPY --from=builder /app/tasks.json /data/tasks.json

# Directory where the server will store data
VOLUME ["/data"]

# Set working directory to /data
WORKDIR /data

# Expose the port the server will run on
EXPOSE 8080

ENTRYPOINT ["/server"]