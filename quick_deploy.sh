#!/bin/bash

echo "🚀 Starting Railway Deployment Process"
echo "===================================="
echo ""

# Check if logged in
if railway whoami > /dev/null 2>&1; then
    echo "✓ Already logged in to Railway"
else
    echo "📋 You need to login first:"
    echo "   Opening browser for login..."
    railway login
fi

echo ""
echo "📦 Initializing Railway project..."
echo ""

# Create project
railway init -n hello-world-app-$(date +%s)

echo ""
echo "🔨 Deploying your app..."
echo ""

# Deploy
railway up

echo ""
echo "🌐 Getting your public URL..."
echo ""

# Get URL
railway status

echo ""
echo "✅ Deployment complete!"
echo ""
echo "To open your app in browser:"
echo "   railway open"
echo ""
echo "Your app is now accessible from ANY device worldwide!"