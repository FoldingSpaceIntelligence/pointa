# pointa website

Static bilingual project website. The page defaults to Simplified Chinese and stores the English/Chinese preference in `localStorage`.

## Local preview

```bash
cd website
python3 -m http.server 4173
```

Open `http://127.0.0.1:4173/`.

## Container

```bash
docker build -t pointat-website .
docker run --rm -p 8081:80 pointat-website
```

The production deployment exposes port `80` to Dokploy, where TLS is terminated by Traefik.

The default base image is the Huawei Cloud SWR mirror used by the Guangzhou deployment. Override it if your environment can reach Docker Hub directly:

```bash
docker build --build-arg NGINX_IMAGE=nginx:1.27-alpine -t pointat-website .
```

## Content rules

- Do not add production signaling domains, TURN credentials, or private APK links.
- Keep iOS marked as research until a physical-device proof of concept exists.
- Use real product screenshots rather than synthetic device mockups.
- Check Chinese and English at 375px, 768px, and desktop widths.

## Launch additions

- `index.html#demo`: embedded two-phone interactive prototype
- `prototype/`: standalone full-screen interactive prototype
- `index.html#download`: public self-host build + build-from-source cards
- `press.html`: media kit with facts, screenshots, logo, social cards
- `brand.html`: icon, lockup, color, spacing, and download guidance
- `particles.js`: lightweight hero particle field with reduced-motion support
- `assets/og-launch.png` (1200×630) and `assets/x-header.png` (1500×500)

Regenerate the social cards after copy changes:

```bash
./scripts/social-assets.sh
```

Requires Chrome/Edge. In a sandboxed environment the script uses `--no-sandbox --use-mock-keychain` and a temporary profile; this is only for local rendering.

After adding the launch video, put it at `assets/demo.mp4` and follow `docs/LAUNCH.md` §9.
