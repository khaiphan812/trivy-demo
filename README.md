# Trivy Demo – COMP 4964

A tiny Node.js app with problems added **on purpose**, so Trivy has something to find.

> Everything "bad" in this repo is fake or old on purpose. Do not deploy it.

## What is inside

| File | The problem we put in | Which Trivy command finds it |
|---|---|---|
| `package-lock.json` | Old `lodash` 4.17.11 with known CVEs | `trivy fs .` |
| `config.js` | A fake AWS key written in the code | `trivy fs .` |
| `Dockerfile.old` | Old base image (`node:14`) and runs as root | `trivy image` and `trivy config .` |
| `Dockerfile` | The **fixed** version (`node:24-alpine`, normal user) | `trivy image` |
| `k8s/deployment.yaml` | Container runs with `privileged: true` | `trivy config .` |
| `config.fixed.js` | The **fixed** config (key comes from an environment variable) | used in Demo 4 |
| `.github/workflows/trivy.yml` | Runs Trivy on GitHub every time we push | GitHub Actions |

## Running the demo (macOS)

One-time setup: install Docker Desktop and Trivy (`brew install trivy`, never v0.69.4), then:

```bash
trivy image --download-db-only
docker build -f Dockerfile.old -t demo:old .
docker build -t demo:fixed .
```

Demo day:

```bash
./demo.sh check
./demo.sh 1
./demo.sh 2
./demo.sh 3
./demo.sh 4
./demo.sh reset
```

Each command is shown first and runs when you press Enter.

## Important notes

- **Do not rename this folder** to anything with `test` or `example` in it (like `trivy-test`).
  Trivy skips secrets in paths like that, so the fake key would not show up.
- **Do not put `trivy.exe` inside this folder.** Trivy would scan itself and add noise.
- **Trivy v0.69.4 was a malicious release** (supply chain attack, March 2026). Never use it.
  Check with `trivy --version`.
