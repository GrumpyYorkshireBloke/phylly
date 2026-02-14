#!/bin/bash

# This script builds your Hugo site
# Think of it as your "publish" button - it takes your blog posts and turns them into a website

echo "🏗️  Building your Hugo site..."

# Navigate to Hugo site directory
cd hugo-site

# Run Hugo build
# This is like pressing "Export" - it converts all your markdown posts into HTML pages
docker run --rm -v $(pwd):/src klakegg/hugo:0.111.3-ext

echo "✅ Build complete! Your site is ready in hugo-site/public/"
echo "🔄 Nginx will automatically serve the new version"
