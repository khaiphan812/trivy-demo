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
git clone https://github.com/khaiphan812/trivy-demo.git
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
- The **Report Summary** table at the top first: 4 vulnerabilities, 1 secret
- Then scroll down to the `package-lock.json` table → **Library**: lodash, **Installed**: 4.17.11, **Fixed Version**, **Severity**, the **CVE** number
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
npm install lodash@4.18.1 --package-lock-only --ignore-scripts --prefer-offline
cp config.fixed.js config.js
```

**Say:** "First line: update lodash to 4.18.1, which fixes all four CVEs. Second line: replace the config file with one that reads the key from an environment variable instead of the code."

**Step 3 – Scan again:**

```bash
clear
trivy fs --severity HIGH,CRITICAL --exit-code 1 .
echo $?
```

Now it shows **0** = **pass**. The Report Summary shows **0** for both files.

**Then:** switch back to the slides and show the GitHub Actions screenshots (failed, then passed).

---

### After the presentation

```bash
git restore .
```
