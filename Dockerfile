# --- Stage 1: Build Stage ---
FROM golang:1.21-alpine AS builder

# Set the working directory inside the container
WORKDIR /app

# Copy go mod and sum files to download dependencies
COPY go.mod go.sum* ./
RUN if [ -f go.sum ]; then go mod download; fi 

# Copy the rest of the application source code
COPY . .

# Build the Go application as a statically linked binary
RUN CGO_ENABLED=0 GOOS=linux go build -o main .

# --- Stage 2: Final Production Stage ---
FROM alpine:latest  

# Install security certificates (required for HTTPS / external API calls)
RUN apk --no-cache add ca-certificates

WORKDIR /root/

# Copy only the compiled binary from the builder stage
COPY --from=builder /app/main .

# Expose the application port (matching your ALB Target Group port)
EXPOSE 8080

# Run the backend binary
CMD ["./main"]