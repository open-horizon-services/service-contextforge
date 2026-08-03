#!/usr/bin/env python3
"""
ContextForge MCP Server
A Model Context Protocol server that provides context management capabilities
for AI applications running on Open Horizon edge nodes.
"""

from flask import Flask, jsonify, request
import logging
import os
import sys

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)

app = Flask(__name__)

# Configuration
PORT = int(os.environ.get('PORT', 8080))
HOST = os.environ.get('HOST', '0.0.0.0')

@app.route('/')
def index():
    """Root endpoint providing service information"""
    return jsonify({
        'service': 'ContextForge MCP Server',
        'version': '1.0.0',
        'description': 'Model Context Protocol server for AI context management',
        'status': 'running',
        'endpoints': {
            '/health': 'Health check endpoint',
            '/api/v1/context': 'Context management endpoint',
            '/api/v1/tools': 'Available tools endpoint'
        }
    })

@app.route('/health')
def health():
    """Health check endpoint"""
    return jsonify({
        'status': 'healthy',
        'service': 'contextforge-mcp-server'
    })

@app.route('/api/v1/context', methods=['GET', 'POST'])
def context():
    """Context management endpoint"""
    if request.method == 'GET':
        return jsonify({
            'contexts': [],
            'message': 'Context management endpoint - use POST to add context'
        })
    elif request.method == 'POST':
        data = request.get_json()
        logger.info(f"Received context data: {data}")
        return jsonify({
            'status': 'success',
            'message': 'Context received',
            'data': data
        })

@app.route('/api/v1/tools', methods=['GET'])
def tools():
    """List available MCP tools"""
    return jsonify({
        'tools': [
            {
                'name': 'context_manager',
                'description': 'Manage AI context and memory',
                'version': '1.0.0'
            },
            {
                'name': 'data_connector',
                'description': 'Connect to external data sources',
                'version': '1.0.0'
            }
        ]
    })

def main():
    """Main entry point"""
    logger.info(f"Starting ContextForge MCP Server on {HOST}:{PORT}")
    try:
        app.run(host=HOST, port=PORT, debug=False)
    except Exception as e:
        logger.error(f"Failed to start server: {e}")
        sys.exit(1)

if __name__ == '__main__':
    main()
