# Quick Reference Card

## Common Commands

### Starting/Stopping Your Blog

```bash
# Start everything (first time)
docker-compose up -d

# Stop everything
docker-compose down

# Restart everything
docker-compose restart

# View what's running
docker-compose ps
```

### Publishing New Content

```bash
# After writing a post in the CMS, build your site
./build.sh

# Or if you edited files directly
cd hugo-site
docker run --rm -v $(pwd):/src klakegg/hugo:0.111.3-ext
cd ..
```

### Checking Logs

```bash
# See all logs
docker-compose logs -f

# See specific service logs
docker-compose logs -f nginx
docker-compose logs -f plausible

# See last 50 lines
docker-compose logs --tail=50
```

### Updating

```bash
# Update Docker images
docker-compose pull

# Restart with new images
docker-compose up -d

# Update Hugo theme
cd hugo-site/themes/PaperMod
git pull
cd ../../..
```

### Backup

```bash
# Backup your content (blog posts)
tar -czf blog-backup-$(date +%Y%m%d).tar.gz hugo-site/content

# Backup Plausible database
docker-compose exec plausible_db pg_dump -U postgres plausible_db > plausible-backup-$(date +%Y%m%d).sql
```

### Troubleshooting

```bash
# Check if containers are healthy
docker-compose ps

# Restart a specific service
docker-compose restart nginx

# View container stats (CPU, memory)
docker stats

# Access container shell (for debugging)
docker-compose exec nginx sh
docker-compose exec plausible sh

# Remove everything and start fresh (⚠️ destructive!)
docker-compose down -v
```

## URLs to Remember

- **Your blog:** http://your-server-ip/
- **Admin CMS:** http://your-server-ip/admin
- **Analytics:** http://your-server-ip/analytics

## File Locations

- **Blog posts:** `hugo-site/content/posts/`
- **Pages:** `hugo-site/content/pages/`
- **Images:** `hugo-site/static/images/`
- **Config:** `hugo-site/hugo.toml`
- **Generated site:** `hugo-site/public/`

## Writing Posts

### Option 1: CMS (Easy Way)
1. Go to `/admin`
2. Click "New Blog Post"
3. Write and publish
4. Run `./build.sh`

### Option 2: Direct Edit (Power User)
1. Create file: `hugo-site/content/posts/my-post.md`
2. Add front matter:
   ```yaml
   ---
   title: "My Post Title"
   date: 2024-02-14
   draft: false
   tags: ["tag1", "tag2"]
   ---
   
   Your content here...
   ```
3. Run `./build.sh`

## Emergency Procedures

### Site is Down
```bash
# Check what's running
docker-compose ps

# Look at logs for errors
docker-compose logs -f

# Try restarting
docker-compose restart
```

### Out of Disk Space
```bash
# Clean up unused Docker images
docker system prune -a

# Check disk usage
df -h
du -sh *
```

### Corrupted Database
```bash
# Stop everything
docker-compose down

# Remove database volumes (⚠️ loses analytics data)
docker volume rm blog-setup_plausible-db-data
docker volume rm blog-setup_plausible-event-data

# Start fresh
docker-compose up -d
```

## Performance Tips

- Images should be < 500KB for best performance
- Use JPG for photos, PNG for graphics
- Optimize images before uploading: https://squoosh.app/
- Keep posts under 10,000 words for fast loading

## Security Checklist

- [ ] Set up HTTPS (see HTTPS-GUIDE.md)
- [ ] Change default Plausible admin password
- [ ] Set `DISABLE_REGISTRATION: invite_only` in docker-compose.yml
- [ ] Keep Docker images updated
- [ ] Regular backups of content
- [ ] Use strong passwords
- [ ] Enable UFW firewall on server

## Getting Help

- Hugo: https://gohugo.io/documentation/
- Decap CMS: https://decapcms.org/docs/
- Plausible: https://plausible.io/docs/self-hosting
- Docker: https://docs.docker.com/

---

**Pro Tip:** Bookmark this file! It has everything you need for day-to-day blog management.
