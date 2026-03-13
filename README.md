# Headless Adobe DNG Converter 16.5

Docker image that runs Adobe DNG Converter 16.5 headlessly via Wine + Xvfb on Linux. Converts camera RAW files (NEF, CR2, ARW, etc.) to DNG format without a GUI.

**Image size:** ~5.6 GB | **Camera Raw compatibility:** 16.0 | **Base:** Debian bookworm-slim + Wine 11

> **Disclaimer:** Adobe DNG Converter is proprietary software owned by Adobe Inc. This project only automates the installation process inside a Docker container. By building and using this image, you accept Adobe's license terms. Use at your own risk.

## Build

```bash
docker build -t adobe-dng .
```

## Usage

```bash
docker run --rm \
  -v "/path/to/photos:/work" \
  adobe-dng \
  -d /work /work/photo.nef
```

### Common flags

| Flag | Description |
|------|-------------|
| `-d /work` | Output directory |
| `-lossy` | Lossy JPEG compression (smaller files) |
| `-fl` | Embed fast load data |
| `-p1` | Medium size JPEG preview |
| `-cr16.0` | Camera Raw 16.0 compatibility |
| `-c` | Lossless compressed |

### Example: lossy conversion with fast load data

```bash
docker run --rm \
  -v "$(pwd)/photos:/work" \
  adobe-dng \
  -lossy -fl -p1 -cr16.0 -d /work /work/photo.nef
```

### Windows (Git Bash)

Prefix with `MSYS_NO_PATHCONV=1` to prevent path mangling:

```bash
MSYS_NO_PATHCONV=1 docker run --rm \
  -v "$(pwd)/photos:/work" \
  adobe-dng \
  -lossy -fl -p1 -cr16.0 -d /work /work/photo.nef
```
