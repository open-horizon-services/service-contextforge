# Dockerfile template for Open Horizon services
# Replace with your preferred base image and dependencies

FROM alpine:latest

# Install any required packages
# RUN apk add --no-cache <package-name>

# Copy your application files
# COPY ./your-app /app

# Set working directory
WORKDIR /app

# Expose any required ports
# EXPOSE 8080

# Define the command to run your service
CMD ["echo", "Replace this with your service command"]
