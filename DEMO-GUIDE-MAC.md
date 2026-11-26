# Trivy Demo Guide – macOS

Use the **Terminal** app for every command (press `Cmd` + `Space`, type "Terminal").

Total demo time: about **5.5 minutes**.

| Demo | What we show | Who | Time |
|---|---|---|---|
| 1 | Scan the code: old library + leaked key | A | 1.5 min |
| 2 | Scan the Docker image: old vs. new | B | 1.5 min |
| 3 | Scan the config files: Dockerfile + Kubernetes | C | 1 min |
| 4 | Security gate: fail → fix → pass | C | 1.5 min |

---

## Part 0 – One person only: put the repo on GitHub

1. Create a new **public** repo on GitHub called `trivy-demo` (no README).
2. Unzip `trivy-demo.zip`. In Terminal, go into that folder (`cd` + drag the folder into the window) and run:

```bash
git init
git add .
git commit -m "Demo app with security problems on purpose"
git branch -M main
git remote add origin https://github.com/YOUR-NAME/trivy-demo.git
git push -u origin main
```

> If GitHub blocks the push because it found an AWS key: the key is fake.
> Open the link in the error message, choose the "false positive" / "used in tests" option, then push again.

3. Add your two teammates as collaborators (repo → Settings → Collaborators).

---

## Part 1 – Install (one time, on the laptop we will present with)

### 1. Check what you already have

```bash
docker --version
git --version
node --version
npm --version
```

If one is missing:
- Docker: install **Docker Desktop**
- Git: run `xcode-select --install`
- Node.js: install the **LTS** version from nodejs.org

### 2. Install Trivy

You need **Homebrew** (https://brew.sh). Then:

```bash
brew install trivy
trivy --version
```

**Do not use version 0.69.4** (it was a malicious release). If you see it, run `brew upgrade trivy`.

---

## Part 2 – Prepare (the day before, at home, with good internet)

### 1. Get the repo

```bash
cd ~/Documents
git clone https://github.com/YOUR-NAME/trivy-demo.git
cd trivy-demo
```

> Do not rename the folder to something with `test` or `example` in it.
> Trivy skips secrets in those folders, so the fake key would not show up.

### 2. Download Trivy's vulnerability database

This is a big download. Do it now, not in class.

```bash
trivy image --download-db-only
```

### 3. Build the two Docker images

Open **Docker Desktop** first and wait until it says it is running.

```bash
docker build -f Dockerfile.old -t demo:old .
docker build -t demo:fixed .
```

`demo:old` is big (about 1 GB). That is normal.

### 4. Do a full practice run

Run **Part 3** from start to end, with a timer.
Take a screenshot of every result. These are our backup if something breaks in class.

### 5. Reset everything

Demo 4 changes two files. Put them back:

```bash
git restore .
git status
```

`git status` should say **"nothing to commit, working tree clean"**.

### 6. Record the GitHub Actions run (backup for slides)

See **Part 5**.

---

## Part 3 – Demo day

### Before we start

1. Open **Docker Desktop** and wait until it is running.
2. Turn on **Focus / Do Not Disturb** (so no pop-ups).
3. Open Terminal. Make the window wide. Press `Cmd` + `+` a few times to make the text bigger.
4. Go to the folder and clear the screen:

```bash
cd ~/Documents/trivy-demo
clear
```

> Bad Wi-Fi in class? Add `--skip-db-update` to every `trivy fs` and `trivy image` command,
> and `--skip-check-update` to the `trivy config` command. Trivy will use what it downloaded at home.

---

### Demo 1 – Scan the code (A, 1.5 min)

```bash
trivy fs --severity HIGH,CRITICAL .
```

**Point at:**
- `package-lock.json` table → **Library**: lodash, **Installed**: 4.17.11, **Fixed Version**, **Severity**, the **CVE** number
- The secrets part → `config.js`, **AWS Access Key ID**, CRITICAL

**Say (short):**
"Our app is very small, but it uses an old library with known problems. Trivy found them just by reading our files. We did not even run the app. It also found a cloud key that someone typed into the code."

---

### Demo 2 – Scan the Docker image (B, 1.5 min)

```bash
clear
trivy image --severity HIGH,CRITICAL --table-mode summary demo:old
```

```bash
trivy image --severity HIGH,CRITICAL --table-mode summary demo:fixed
```

**Point at:** the numbers in the summary table. `demo:old` has a lot of problems. `demo:fixed` has far fewer.

**Say (short):**
"A Docker image is our app plus a mini operating system. Our code is the same in both images. We only changed the first line of the Dockerfile, the base image. That one line removed most of the problems. The few left are from lodash, and we fix that in Demo 4."

> If Trivy says `--table-mode` is unknown, remove `--table-mode summary` and scroll up to the top of the output.

---

### Demo 3 – Scan the config files (C, 1 min)

```bash
clear
trivy config --severity HIGH,CRITICAL .
```

**Point at:**
- `Dockerfile.old` → the image runs as **root** (admin)
- `k8s/deployment.yaml` → `privileged: true`

**Say (short):**
"Trivy also reads setup files, not just code. It tells us our container runs as admin, and our Kubernetes file gives the container full power over the machine."

---

### Demo 4 – Security gate: fail, fix, pass (C, 1.5 min)

**Step 1 – Run Trivy like a pipeline would:**

```bash
clear
trivy fs --severity HIGH,CRITICAL --exit-code 1 .
echo $?
```

The last line shows **1** = **fail**. A pipeline would stop here.

**Say:** "By default Trivy only reports problems. With `--exit-code 1`, a problem means fail, so the pipeline stops and nothing gets deployed."

**Step 2 – Fix both problems:**

```bash
npm install lodash@latest --package-lock-only --ignore-scripts
cp config.fixed.js config.js
```

**Say:** "First line: update lodash to a safe version. Second line: replace the config file with one that reads the key from an environment variable instead of the code."

**Step 3 – Scan again:**

```bash
clear
trivy fs --severity HIGH,CRITICAL --exit-code 1 .
echo $?
```

Now it shows **0** = **pass**.

**Then:** switch back to the slides and show the GitHub Actions screenshots (red X, then green check).

---

### After the presentation

```bash
git restore .
```

---

## Part 4 – If something goes wrong

| Problem | What to do |
|---|---|
| `trivy: command not found` | Run `brew install trivy` again, then open a new Terminal window. |
| `trivy image` error about Docker | Docker Desktop is not running. Start it and wait. |
| It is downloading for a long time | Add `--skip-db-update` (or `--skip-check-update` for `trivy config`). |
| No secret found in Demo 1 | Check the folder name has no `test` or `example` in it. |
| Demo 4 still shows 1 after the fix | Run `trivy fs --severity HIGH,CRITICAL .` without `--exit-code` to see what is left. |
| Anything else / no time | Stop and show the backup screenshots. Keep talking. |

---

## Part 5 – Record GitHub Actions (for the slides)

The class has not learned GitHub Actions, so we show screenshots instead of doing it live.

1. On GitHub, open the repo → **Actions** tab. The run from Part 0 should be a **red X**
   (Trivy found problems). Click it, click the job, open the "Scan the code with Trivy" step.
   **Take a screenshot.**
2. On your laptop, fix the problems and push:

```bash
npm install lodash@latest --package-lock-only --ignore-scripts
cp config.fixed.js config.js
git add .
git commit -m "Fix lodash and remove hardcoded key"
git push
```

3. Wait about 1 minute. The new run should be a **green check**. **Take a screenshot.**
4. Put the problems back so the live demo still works:

```bash
git revert --no-edit HEAD
git push
```

5. Put both screenshots on the "Trivy in a pipeline" slide.
