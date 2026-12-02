# Trivy Demo Guide – Windows

Use **PowerShell** or the **VS Code terminal** for every command.
(VS Code: open this repo folder, then press `` Ctrl + ` ``. You are already in the repo, so skip every `cd` line.)

Total demo time: about **4.5 minutes**. Two people do the demo.

| Demo | What we show | Who | Time |
|---|---|---|---|
| 1 | Scan the code: old library + leaked key | B | 1:15 |
| 2 | Scan the Docker image: old vs. new | C | 1:15 |
| 3 | Scan the config files: Dockerfile + Kubernetes | C | 0:45 |
| 4 | Security gate: fail → fix → pass | C | 1:30 |

B starts the demo from the "Live Demo" slide. After Demo 4, C switches back to the slides and A continues with the GitHub Actions slide.

---

## Part 1 – Install (one time, on the laptop we will present with)

### 1. Check what you already have

```powershell
docker --version
git --version
node --version
npm --version
```

If one is missing:
- Docker: install **Docker Desktop**
- Git: install **Git for Windows**
- Node.js: install the **LTS** version from nodejs.org

### 2. Install Trivy

1. Go to the Trivy releases page: https://github.com/aquasecurity/trivy/releases
2. Download the newest `trivy_X.XX.X_windows-64bit.zip`.
   **Do not use version 0.69.4** (it was a malicious release).
3. Make a folder `C:\trivy` and unzip `trivy.exe` into it.
4. Add `C:\trivy` to your PATH:
   Start menu → type "environment variables" → **Edit environment variables for your account** →
   select **Path** → **Edit** → **New** → type `C:\trivy` → **OK**.
5. Close PowerShell, open a new one, and check:

```powershell
trivy --version
```

---

## Part 2 – Prepare (the day before, at home, with good internet)

### 1. Get the repo

```powershell
cd $HOME\Documents
git clone https://github.com/khaiphan812/trivy-demo.git
cd trivy-demo
```

> Do not rename the folder to something with `test` or `example` in it.
> Trivy skips secrets in those folders, so the fake key would not show up.

### 2. Download Trivy's vulnerability database

This is a big download (about 140 MB). Do it now, not in class.

```powershell
trivy image --download-db-only
```

### 3. Build the two Docker images

Open **Docker Desktop** first and wait until it says it is running.

```powershell
docker build -f Dockerfile.old -t demo:old .
docker build -t demo:fixed .
```

`demo:old` is big (about 1.3 GB). That is normal.

### 4. Do a full practice run

Run **Part 3** from start to end, with a timer.
This also fills Trivy's cache and npm's cache, so the real demo is fast and works offline.
Take a screenshot of every result. These are our backup if something breaks in class.

### 5. Reset everything

Do **Part 4** (Reset). Always reset after a practice run.

---

## Part 3 – Demo day

### Before we start (5 minutes before)

1. Open **Docker Desktop** and wait until it is running.
2. Turn on **Do not disturb** (so no pop-ups). In VS Code, also click the bell icon (bottom right) → **Do Not Disturb**.
3. Make the terminal big:
   - PowerShell: make the window wide, press `Ctrl` + `+` a few times.
   - VS Code: right-click the terminal tab bar → **Maximize Panel Size**, press `Ctrl` + `B` to hide the sidebar, press `Ctrl` + `+` a few times.
4. Check that everything is ready:

```powershell
cd $HOME\Documents\trivy-demo
git status
docker images demo
cls
```

`git status` must say **"nothing to commit, working tree clean"**. `docker images demo` must show `demo:old` and `demo:fixed`.

> Bad Wi-Fi in class? Add `--skip-db-update` to every `trivy fs` and `trivy image` command,
> and `--skip-check-update` to the `trivy config` command. Trivy will use what it downloaded at home.

---

### Demo 1 – Scan the code (B, 1:15)

```powershell
trivy fs --severity HIGH,CRITICAL .
```

**What you will see:**
- **Report Summary** at the top: `package-lock.json` has 4 vulnerabilities, `config.js` has 1 secret
- The `package-lock.json` table: **Library** lodash, **Installed** 4.17.11, **Fixed Version**, **Severity** (1 CRITICAL, 3 HIGH), the **CVE** number
- The secrets part: `config.js`, **AWS Access Key ID**, CRITICAL

The numbers can change a little when Trivy's database updates. Do not promise an exact number.

**Say (short):**
"Our app is tiny, but it uses an old library with known holes. Trivy found them just by reading our files. We did not even run the app. It also found a cloud key that someone typed into the code. Now [C] will scan the Docker image."

---

### Demo 2 – Scan the Docker image (C, 1:15)

```powershell
cls
trivy image --severity HIGH,CRITICAL --table-mode summary --pkg-types os demo:old
```

```powershell
trivy image --severity HIGH,CRITICAL --table-mode summary --pkg-types os demo:fixed
```

**What you will see:** `demo:old (debian 10.13)` has about **562** problems. `demo:fixed (alpine)` has about **4**.

**Say (short):**
"A Docker image is our app plus a mini operating system. Here we only look at the operating system part, the part that comes from the base image. Our code is the same in both images. We only changed the first line of the Dockerfile, from Node 14 to Node 24 Alpine. That one line removed almost all of the problems."

> Keep `--pkg-types os`. Without it, the summary lists every npm package inside the image (more than 1,000 lines).

---

### Demo 3 – Scan the config files (C, 0:45)

```powershell
cls
trivy config --severity HIGH,CRITICAL .
```

**What you will see:** the summary shows `Dockerfile` **0**, `Dockerfile.old` **1**, `k8s/deployment.yaml` **3**.

**Point at:**
- `Dockerfile.old` → DS-0002: no `USER` line, so the image runs as **root** (admin)
- `k8s/deployment.yaml` → KSV-0017: `privileged: true`

There are 2 other Kubernetes findings. You do not need to explain them.

**Say (short):**
"Trivy also reads setup files, not just code. Our new Dockerfile is clean. The old one runs as admin, and our Kubernetes file gives the container full power over the machine."

---

### Demo 4 – Security gate: fail, fix, pass (C, 1:30)

**Step 1 – Run Trivy like a pipeline would:**

```powershell
cls
trivy fs --severity HIGH,CRITICAL --exit-code 1 .
$LASTEXITCODE
```

The last line shows **1** = **fail**. A pipeline would stop here.

**Say:** "By default Trivy only reports problems. With `--exit-code 1`, a problem means fail, so the pipeline stops and nothing gets deployed."

**Step 2 – Fix both problems:**

```powershell
npm install lodash@4.18.1 --package-lock-only --ignore-scripts --prefer-offline
Copy-Item config.fixed.js config.js -Force
```

**Say:** "First line: update lodash to 4.18.1, which fixes all four CVEs. Second line: replace the config file with one that reads the key from an environment variable instead of the code."

> If the `npm` line fails (no internet, empty cache), use this instead. It needs no internet:
> ```powershell
> git checkout 16e86b7 -- package.json package-lock.json config.js
> ```

**Step 3 – Scan again:**

```powershell
cls
trivy fs --severity HIGH,CRITICAL --exit-code 1 .
$LASTEXITCODE
```

Now it shows **0** = **pass**. The Report Summary shows `package-lock.json` with **0**, and `config.js` is gone from the report because the secret is gone.

**Optional (VS Code):** open **Source Control** (`Ctrl` + `Shift` + `G`) to show what changed: lodash 4.17.11 → 4.18.1, and the key removed from `config.js`.

**Say:** "Zero means pass, so the deploy can go on. [A] will show how this runs automatically on GitHub."

**Then:** switch back to the slides. A continues with the GitHub Actions slide.

---

## Part 4 – Reset (after every practice run and after the presentation)

```powershell
cd $HOME\Documents\trivy-demo
git restore --source=HEAD --staged --worktree .
Remove-Item node_modules -Recurse -Force -ErrorAction SilentlyContinue
git status
```

- The `git restore` line puts the "bad" files back. Use this full line, not just `git restore .`:
  the backup fix (`git checkout 16e86b7 -- ...`) stages the files, and plain `git restore .` does not undo that.
- The `Remove-Item` line is only needed if someone ran a full `npm install`. It is safe to run anyway.
- `git status` must say **"nothing to commit, working tree clean"**.

Check that the demo is "broken" again:

```powershell
trivy fs --severity HIGH,CRITICAL --exit-code 1 . > $null; $LASTEXITCODE
```

It must print **1**. Then you are ready to demo again.

Do **not** delete the Docker images or Trivy's cache. Keeping them makes the next demo fast.
