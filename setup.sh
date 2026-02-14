#!/bin/bash

# Quick Start Script for Hugo Blog Setup
# This automates the initial setup process

echo "🚀 Starting Hugo Blog Setup..."
echo ""

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "❌ Docker is not installed. Please install Docker first."
    exit 1
fi

echo "✅ Docker is installed"
echo ""

# Create Hugo site if it doesn't exist
if [ ! -d "hugo-site" ]; then
    echo "📝 Creating Hugo site..."
    docker run --rm -v $(pwd):/src klakegg/hugo:0.111.3-ext new site hugo-site
    
    cd hugo-site
    
    # Initialize git and add theme
    echo "🎨 Adding PaperMod theme..."
    git init
    git submodule add --depth=1 https://github.com/adityatelange/hugo-PaperMod.git themes/PaperMod
    
    # Configure theme in config file
    if [ -f "hugo.toml" ]; then
        echo "theme = 'PaperMod'" >> hugo.toml
        echo "baseURL = 'http://localhost/'" >> hugo.toml
        echo "" >> hugo.toml
        echo "[params]" >> hugo.toml
        echo "  ShowShareButtons = true" >> hugo.toml
        echo "  ShowReadingTime = true" >> hugo.toml
        echo "  ShowPostNavLinks = true" >> hugo.toml
    fi
    
    cd ..
    echo "✅ Hugo site created with PaperMod theme"
else
    echo "✅ Hugo site already exists"
fi

echo ""

# Generate secret key if .env doesn't exist
if [ ! -f ".env" ]; then
    echo "🔑 Generating Plausible secret key..."
    SECRET=$(openssl rand -base64 64 | tr -d '\n')
    echo "SECRET_KEY_BASE=$SECRET" > .env
    echo "✅ Secret key generated and saved to .env"
else
    echo "✅ .env file already exists"
fi

echo ""

# Make build script executable
chmod +x build.sh

# Create initial content directories
mkdir -p hugo-site/content/posts
mkdir -p hugo-site/content/pages
mkdir -p hugo-site/static/images

# Create a sample blog post
if [ ! -f "hugo-site/content/posts/welcome.md" ]; then
    cat > hugo-site/content/posts/welcome.md << 'EOF'
---
title: "Welcome to My Blog"
date: 2024-02-14T12:00:00Z
draft: false
tags: ["welcome", "first-post"]
description: "My first blog post!"
---

# Welcome!

This is your first blog post. You can edit this post or create new ones using the admin panel at `/admin`.

## Getting Started

- Access the CMS at: `/admin`
- View analytics at: `/analytics`
- Read the README.md for complete documentation

Happy blogging! 🎉
EOF
    echo "✅ Created sample blog post"
fi

echo ""
echo "🏗️  Building your Hugo site..."
cd hugo-site
docker run --rm -v $(pwd):/src klakegg/hugo:0.111.3-ext
cd ..

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✅ Setup Complete!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "📋 Next Steps:"
echo ""
echo "1. Edit docker-compose.yml and change:"
echo "   BASE_URL: http://your-domain.com"
echo "   (to your actual domain or server IP)"
echo ""
echo "2. Start all services:"
echo "   docker-compose up -d"
echo ""
echo "3. Wait 30 seconds, then access:"
echo "   • Your blog: http://your-server-ip/"
echo "   • Admin CMS: http://your-server-ip/admin"
echo "   • Analytics: http://your-server-ip/analytics"
echo ""
echo "4. Set up Plausible:"
echo "   • Go to /analytics"
echo "   • Create your admin account"
echo "   • Add your website"
echo ""
echo "📖 Read README.md for detailed instructions!"
echo ""
