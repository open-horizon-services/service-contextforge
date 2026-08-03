FROM python:3.11-slim

# Update pip to use latest version
RUN pip3 install --upgrade pip

# Install MCP SDK and required dependencies
RUN pip3 install mcp anthropic-mcp flask requests

# Dev tools (can be removed for production)
# RUN apt-get -y update && apt-get -y install vim curl jq

# Copy in the source file
COPY ./contextforge-server.py /

WORKDIR /
CMD python3 contextforge-server.py
