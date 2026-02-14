# Hugo + Decap CMS + Plausible Blog Setup

A complete self-hosted blogging solution with analytics.

## What You're Getting

**Real-world analogy:** 
- **Hugo** = A super-fast printing press that turns your blog posts into web pages
- **Decap CMS** = A friendly admin panel (like WordPress's backend) where you write posts
- **Plausible** = Privacy-friendly analytics that shows who visits your blog
- **Nginx** = The delivery truck that serves your website to visitors

## Prerequisites

✅ Hetzner server with Docker installed (you already have this!)
✅ A domain name pointed to your server (optional but recommended)

## Step-by-Step Setup

### 1️⃣ Create Your Hugo Site

First, let's create your actual blog:

```bash
# Install Hugo locally to generate initial site structure
# This creates your blog's "blueprint"
docker run --rm -v $(pwd):/src klakegg/hugo:0.111.3-ext new site hugo-site

cd hugo-site

# Add a theme (using PaperMod as example - it's clean and fast)
git init
git submodule add https://github.com/adityatelange/hugo-PaperMod.git themes/PaperMod

# Configure Hugo to use the theme
echo 'theme = "PaperMod"' >> hugo.toml
```

### 2️⃣ Generate Plausible Secret Key

```bash
# This creates a unique password for your analytics
openssl rand -base64 64

# Copy the output and paste it into a new file called .env
# Create .env file:
cp .env.example .env
# Then edit .env and replace "your-secret-key-here..." with the generated key
```

### 3️⃣ Update Your Domain

Edit `docker-compose.yml` and change:
```yaml
BASE_URL: http://your-domain.com
```
to your actual domain (or use your server's IP address for testing)

### 4️⃣ Start Everything

```bash
# This starts all the services (Hugo server, Plausible, Nginx)
# Like turning on all the lights in your shop
docker-compose up -d

# Wait about 30 seconds for Plausible to initialize its database
```

### 5️⃣ Set Up Plausible

1. Open your browser and go to: `http://your-server-ip/analytics`
2. Create your admin account (first user gets admin access)
3. Add your website to Plausible
4. Copy the tracking script (we've already configured the proxy)

### 6️⃣ Add Analytics to Your Blog

Edit `hugo-site/hugo.toml` and add:

```toml
[params]
  analytics = true

[params.analytics]
  plausible = true
  plausibleDomain = "your-domain.com"
  plausibleScriptURL = "/js/script.js"
```

### 7️⃣ Build Your Site for the First Time

```bash
# Make the build script executable
chmod +x build.sh

# Run it - this converts your blog into HTML
./build.sh
```

### 8️⃣ Access Your CMS

Go to: `http://your-server-ip/admin`

**First time setup:**
- You'll need to set up authentication
- For a simple setup, you can use Git Gateway with GitHub
- Or use the local file system mode for testing

## Daily Workflow

### Writing a New Post

**Real-world example:** Think of this like using Google Docs, but for your blog.

1. Go to `http://your-server-ip/admin`
2. Click "New Blog Post"
3. Write your post using the visual editor
4. Click "Publish"
5. Run `./build.sh` to rebuild your site
6. Your post is now live!

### Checking Analytics

1. Go to `http://your-server-ip/analytics`
2. Log in
3. See your visitor stats (pages viewed, countries, devices, etc.)

## How It All Works Together

```
Visitor types: your-domain.com
        ↓
    Nginx receives the request
        ↓
    Nginx serves your Hugo HTML pages
        ↓
    Page loads and sends analytics ping
        ↓
    Plausible records the visit
```

## Useful Commands

```bash
# View logs (to see what's happening)
docker-compose logs -f

# Restart everything
docker-compose restart

# Stop everything
docker-compose down

# Rebuild your site after making changes
./build.sh

# Update your blog theme
cd hugo-site/themes/PaperMod
git pull
```

## File Structure

```
blog-setup/
├── docker-compose.yml          # Orchestrates all services
├── .env                        # Your secret keys
├── build.sh                    # Builds your Hugo site
├── nginx/
│   ├── nginx.conf             # Web server config
│   └── admin/                 # Decap CMS admin panel
│       ├── index.html
│       └── config.yml         # CMS configuration
├── plausible/                 # Analytics config
│   ├── clickhouse-config.xml
│   └── clickhouse-user-config.xml
└── hugo-site/                 # Your actual blog!
    ├── content/               # Your blog posts live here
    ├── themes/                # Visual design
    └── public/                # Generated HTML (created by build.sh)
```

## Customizing Your Blog

### Change the Look

Hugo themes: https://themes.gohugo.io/
Download a theme you like and follow its installation instructions.

### Add More Features

Edit `hugo-site/hugo.toml` to customize:
- Site title
- Author info
- Menu items
- Social media links
- And much more!

## Troubleshooting

**Can't access the site?**
- Check if Docker containers are running: `docker-compose ps`
- Check logs: `docker-compose logs nginx`

**Decap CMS not loading?**
- Make sure you've configured the backend in `nginx/admin/config.yml`

**Analytics not tracking?**
- Verify Plausible is running: `docker-compose logs plausible`
- Check the tracking script is loaded in your browser's developer tools

**Changes not showing up?**
- Did you run `./build.sh` after making changes?
- Try a hard refresh (Ctrl+F5 or Cmd+Shift+R)

## Next Steps

1. ✅ Set up HTTPS with Let's Encrypt (highly recommended)
2. ✅ Configure automatic backups of your content
3. ✅ Set up a Git repository for your hugo-site folder
4. ✅ Explore Hugo themes and customize your design

## Support

- Hugo docs: https://gohugo.io/documentation/
- Decap CMS docs: https://decapcms.org/docs/
- Plausible docs: https://plausible.io/docs/self-hosting

---

**Pro tip:** Your blog posts are just text files in `hugo-site/content/posts/`. You can edit them directly with any text editor if you prefer!
