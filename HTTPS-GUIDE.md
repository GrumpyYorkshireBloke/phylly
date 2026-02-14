# Adding HTTPS with Let's Encrypt

Once your blog is running, you'll want to add HTTPS (the padlock in the browser).

## Real-World Analogy
Think of HTTPS as putting your mail in a locked envelope instead of sending postcards. It keeps your visitors' data private.

## Option 1: Using Certbot (Recommended)

### Step 1: Install Certbot

```bash
# On your Hetzner server
sudo apt update
sudo apt install certbot python3-certbot-nginx -y
```

### Step 2: Get SSL Certificate

```bash
# Replace with your actual domain
sudo certbot --nginx -d yourdomain.com -d www.yourdomain.com
```

Certbot will:
1. Verify you own the domain
2. Get a free SSL certificate
3. Automatically update your nginx config
4. Set up auto-renewal

### Step 3: Test Auto-Renewal

```bash
sudo certbot renew --dry-run
```

## Option 2: Manual with Docker

If you want everything in Docker, use this updated docker-compose.yml:

```yaml
version: '3.8'

services:
  nginx:
    image: nginx:alpine
    container_name: blog-nginx
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./hugo-site/public:/usr/share/nginx/html:ro
      - ./nginx/nginx-ssl.conf:/etc/nginx/nginx.conf:ro
      - ./nginx/admin:/usr/share/nginx/html/admin:ro
      - ./certbot/conf:/etc/letsencrypt:ro
      - ./certbot/www:/var/www/certbot:ro
    depends_on:
      - plausible
    restart: unless-stopped
    networks:
      - blog-network

  certbot:
    image: certbot/certbot
    container_name: certbot
    volumes:
      - ./certbot/conf:/etc/letsencrypt
      - ./certbot/www:/var/www/certbot
    entrypoint: "/bin/sh -c 'trap exit TERM; while :; do certbot renew; sleep 12h & wait $${!}; done;'"
    networks:
      - blog-network

  # ... rest of your services ...
```

Then run:

```bash
# Get initial certificate
docker-compose run --rm certbot certonly --webroot --webroot-path /var/www/certbot \
  --email your-email@example.com \
  --agree-tos \
  --no-eff-email \
  -d yourdomain.com -d www.yourdomain.com

# Restart nginx to use the new certificates
docker-compose restart nginx
```

## Updated Nginx Config for HTTPS

Create `nginx/nginx-ssl.conf`:

```nginx
events {
    worker_connections 1024;
}

http {
    include /etc/nginx/mime.types;
    default_type application/octet-stream;

    # Redirect HTTP to HTTPS
    server {
        listen 80;
        server_name yourdomain.com www.yourdomain.com;
        
        location /.well-known/acme-challenge/ {
            root /var/www/certbot;
        }
        
        location / {
            return 301 https://$host$request_uri;
        }
    }

    # HTTPS Server
    server {
        listen 443 ssl http2;
        server_name yourdomain.com www.yourdomain.com;
        
        ssl_certificate /etc/letsencrypt/live/yourdomain.com/fullchain.pem;
        ssl_certificate_key /etc/letsencrypt/live/yourdomain.com/privkey.pem;
        
        ssl_protocols TLSv1.2 TLSv1.3;
        ssl_ciphers HIGH:!aNULL:!MD5;
        ssl_prefer_server_ciphers on;
        
        root /usr/share/nginx/html;
        index index.html;

        # Main blog
        location / {
            try_files $uri $uri/ =404;
        }

        # CMS Admin
        location /admin {
            alias /usr/share/nginx/html/admin;
            try_files $uri $uri/ /admin/index.html;
        }

        # Plausible proxy
        location /analytics/ {
            proxy_pass http://plausible:8000/;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
        }

        location = /js/script.js {
            proxy_pass http://plausible:8000/js/script.js;
            proxy_set_header Host $host;
        }

        location = /api/event {
            proxy_pass http://plausible:8000/api/event;
            proxy_set_header Host $host;
            proxy_buffering on;
        }
    }
}
```

## Verification

After setting up HTTPS, test your site:

1. Go to: https://yourdomain.com
2. Check for the padlock icon in your browser
3. Test your SSL setup: https://www.ssllabs.com/ssltest/

## Troubleshooting

**Certificate errors?**
- Make sure your domain DNS is pointing to your server
- Wait a few minutes for DNS to propagate
- Check certbot logs: `sudo certbot certificates`

**Mixed content warnings?**
- Update your Hugo baseURL to use https:// instead of http://
- Rebuild your site: `./build.sh`

---

**Remember:** Let's Encrypt certificates last 90 days but renew automatically. Certbot sets up a cron job to handle this.
