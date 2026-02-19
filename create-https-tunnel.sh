#!/bin/bash
# Quick HTTPS tunnel using localhost.run (no account needed)
# Run this to create an HTTPS tunnel to your Vite dev server

echo "🔐 Creating HTTPS tunnel with localhost.run..."
echo "Visit the URL below on your iPhone to test camera:"
echo ""

# Create SSH tunnel
ssh -R 80:localhost:5173 serveo.net

echo ""
echo "✅ Tunnel created! Share this URL with your iPhone"
