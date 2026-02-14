# Installation Instructions

## What You've Got

I've created a complete blog setup with:
- **Hugo** - Ultra-fast static site generator
- **Decap CMS** - User-friendly admin panel for writing posts
- **Plausible** - Privacy-focused analytics
- **Nginx** - Web server to deliver everything

All configured and ready to go!

## Transfer to Your Hetzner Server

### Option 1: Direct Upload (Easiest)

1. Download the `blog-setup` folder
2. Use SFTP (FileZilla, Cyberduck, or similar) to upload to your server
3. Upload to `/home/yourusername/` or any location you prefer

### Option 2: Git (Recommended for Updates)

```bash
# On your local machine, in the blog-setup folder:
git init
git add .
git commit -m "Initial blog setup"

# Create a private GitHub repo and push
git remote add origin your-repo-url
git push -u origin main

# Then on your Hetzner server:
git clone your-repo-url
cd blog-setup
```

### Option 3: SCP Command

```bash
# From your local machine:
scp -r blog-setup/* user@your-server-ip:/home/user/blog-setup/
```

## On Your Hetzner Server

Once files are uploaded, SSH into your server and run:

```bash
cd blog-setup

# Run the automated setup
chmod +x setup.sh
./setup.sh

# Edit the docker-compose.yml to add your domain
nano docker-compose.yml
# Change: BASE_URL: http://your-domain.com

# Start everything
docker-compose up -d

# Wait 30 seconds for Plausible to initialize

# Check that everything is running
docker-compose ps
```

## First Visit Checklist

1. **Visit your blog:**
   - Go to: `http://your-server-ip/`
   - You should see a welcome post

2. **Set up Plausible:**
   - Go to: `http://your-server-ip/analytics`
   - Create your admin account (first user)
   - Add your website
   - Copy the tracking code (already configured)

3. **Access the CMS:**
   - Go to: `http://your-server-ip/admin`
   - Configure Git Gateway or use local mode for testing

4. **Write your first post:**
   - Use the CMS at `/admin`
   - Or edit files in `hugo-site/content/posts/`
   - Run `./build.sh` to publish

## Important Next Steps

1. **Add HTTPS** (highly recommended)
   - See `HTTPS-GUIDE.md` for instructions
   - Takes about 5 minutes with Let's Encrypt

2. **Customize your blog**
   - Edit `hugo-site/hugo.toml`
   - Change site title, author, description
   - Explore theme options

3. **Set up backups**
   - Back up the `hugo-site/content` folder regularly
   - This contains all your blog posts
   - See `QUICK-REFERENCE.md` for backup commands

## File Structure Explained

```
blog-setup/
├── README.md              ← Complete documentation
├── QUICK-REFERENCE.md     ← Common commands cheat sheet
├── HTTPS-GUIDE.md         ← Adding SSL/HTTPS
├── docker-compose.yml     ← Main orchestration file
├── setup.sh              ← Automated setup script
├── build.sh              ← Rebuilds your blog
├── .env.example          ← Environment variables template
├── nginx/                ← Web server config
│   ├── nginx.conf
│   └── admin/           ← CMS files
├── plausible/           ← Analytics config
└── hugo-site/           ← Created by setup.sh
    ├── content/         ← YOUR BLOG POSTS HERE
    ├── themes/          ← Visual design
    └── public/          ← Generated HTML
```

## Troubleshooting

**Port 80 already in use?**
```bash
# See what's using port 80
sudo lsof -i :80
# Stop conflicting service
sudo systemctl stop apache2  # or nginx, or whatever is running
```

**Docker permission denied?**
```bash
# Add your user to docker group
sudo usermod -aG docker $USER
# Log out and back in
```

**Can't access from outside?**
```bash
# Check firewall
sudo ufw status
# Allow ports
sudo ufw allow 80
sudo ufw allow 443
```

## Need Help?

Read these files in order:
1. `README.md` - Complete guide
2. `QUICK-REFERENCE.md` - Common commands
3. `HTTPS-GUIDE.md` - Adding HTTPS

## What Makes This Setup Great

**Real-world comparison:**

Traditional blog (WordPress):
- Slow (needs PHP + MySQL for every page view)
- Security risks (constantly needs updates)
- Expensive (needs more server resources)

Your setup (Hugo + Static):
- Lightning fast (just HTML files, no database)
- Super secure (nothing to hack, no login page)
- Cheap (runs on a tiny server)
- Privacy-friendly analytics (no Google tracking)

You're getting a professional setup that many companies pay thousands for!

---

**Ready to start blogging!** 🚀

Run `./setup.sh` on your server and you'll be live in 2 minutes.
