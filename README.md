# Vite + React (TypeScript) — Dockerized + CI sample

This repository started as a minimal Vite + React + TypeScript app. I then dockerized it and added a GitHub Actions workflow to practice basic DevOps steps. This README documents what was changed and how to run the app locally, in Docker (development), and how to publish the image.

Summary of what I did
- Created the app with Vite (React + TypeScript template).
  npm create vite@latest <app-name>
- Added `--host` to the `dev` script in `package.json` so Vite listens on all interfaces for Docker usage:

  "dev": "vite --host"

- Updated `vite.config.ts` to make HMR work reliably with Docker volume mounts by enabling polling and exposing the host:

Added this server in vite.config.ts
```ts
server: {
  // This helps Vite detect file changes from Docker-mounted volumes
  watch: { usePolling: true },
  // Allow the dev server to be reachable from the network/docker host
  host: true,
}
```

- Initialized Docker for the project using 'docker init' command (created `Dockerfile`, `.dockerignore`, and `compose.yaml`).
- Modified `compose.yaml` to mount the project directory into the container and preserve `node_modules` with a separate volume so local edits are reflected in the container.
- Brought the app up with `docker compose up`. If you see permission-denied errors when Docker tries to access files, resolve them by ensuring the user has permissions (for example chown files inside the container or run the first build step as root then chown, or run the docker daemon with appropriate permissions). The Dockerfile included in this repo uses a non-root `app` user and applies `chown` to `/app` to avoid runtime permission problems.
- Verified that the Vite dev server came up inside the container and was reachable on the mapped port (default 5173).
- Added a GitHub Actions workflow to run `npm ci`, lint, and build on push/pull requests to `main` (CI uses Node 20 and caches npm installs).

How to run locally (native)
1. Install Node (recommend v20) and npm.
2. Install deps and run dev server:

```powershell
npm ci --prefer-offline --no-audit --progress=false
npm run dev
# Visit: http://localhost:5173
```

How to run in Docker (development, with live reload)
1. Ensure Docker Desktop is running (or your Docker daemon / WSL2 on Windows).
2. Start the dev environment:

```powershell
docker compose up
```

3. The Vite dev server should be reachable at http://localhost:5173. If file changes don't appear in the container:
- Make sure `vite.config.ts` has `watch.usePolling: true` (this repo already does).
- If you get permission denied errors during mounting or npm install, try:
  - Running `docker compose up --build` from an elevated terminal, or
  - Fix host file permissions (e.g., adjust file ownership) or ensure the Dockerfile's chown steps are applied.

Publishing the image to a registry (Docker Hub example)
1. Build the image locally (optional):

```powershell
docker build -t myapp .
```

2. Login to Docker Hub and push:

```powershell
docker login
docker tag myapp <dockerhub-username>/myapp
docker push <dockerhub-username>/myapp
```

CI (GitHub Actions)
- The workflow included in `.github/workflows/pipeline.yaml` does the following:
  - Runs on push/pull_request for `main`.
  - Uses Node 20 and caches npm installs.
  - Runs `npm ci`, then `npm run lint`, then `npm run build`.



