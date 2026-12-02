# Trivy Demo Guide – macOS

Use the **Terminal** app or the **VS Code terminal** for every command.
(VS Code: open this repo folder, then press `` Ctrl + ` ``. You are already in the repo, so skip every `cd` line.)

Total demo time: about **4.5 minutes**. Two people do the demo.

| Demo | What we show | Who | Time |
|---|---|---|---|
| 1 | Scan the code: old library + leaked key | B | 1:15 |
| 2 | Scan the Docker image: old vs. new | C | 1:15 |
| 3 | Scan the config files: Dockerfile + Kubernetes | C | 0:45 |
| 4 | Security gate: fail → fix → pass | C | 1:30 |

B starts the demo from the "Live Demo" slide. After Demo 4, C switches back to the slides and A continues with the GitHub Actions slide.

We run the demo with **`./demo.sh`**. It shows each command on the screen and runs it when you press **Enter**,
so there is no typing and no copy-paste. Talk first, then press Enter.
The plain commands are in [COMMANDS.md](COMMANDS.md), as a backup.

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

This is a big download (about 140 MB). Do it now, not in class.

```bash
trivy image --download-db-only
```

### 3. Build the two Docker images

Open **Docker Desktop** first and wait until it says it is running.

```bash
docker build -f Dockerfile.old -t demo:old .
docker build -t demo:fixed .
```

`demo:old` is big (about 1.3 GB). That is normal.

### 4. Do a full practice run

Run **Part 3** from start to end, with a timer, using `./demo.sh`.
This also fills Trivy's cache and npm's cache, so the real demo is fast and works offline.
Take a screenshot of every result. These are our backup if something breaks in class.

### 5. Reset everything

```bash
./demo.sh reset
```

Always reset after a practice run. See **Part 4**.

---

## Part 3 – Demo day

### Before we start (5 minutes before)

1. Open **Docker Desktop** and wait until it is running.
2. Turn on **Focus / Do Not Disturb** (so no pop-ups). In VS Code, also click the bell icon (bottom right) → **Do Not Disturb**.
3. Make the terminal big:
   - Terminal app: make the window wide, press `Cmd` + `+` a few times.
   - VS Code: right-click the terminal tab bar → **Maximize Panel Size**, press `Cmd` + `B` to hide the sidebar, press `Cmd` + `+` a few times.
4. Check that everything is ready (needs internet, so do it while the Wi-Fi is good):

```bash
cd ~/Documents/trivy-demo
./demo.sh check
clear
```

It must end with **"All good. Ready to demo."** If not, do what it says.
`check` also updates Trivy's database, so Trivy does not need the internet during the demo.

**How `./demo.sh` works:** it clears the screen, then shows a command after a green `$`.
Nothing runs until you press **Enter**. When the command finishes, the next one appears. Press Enter again.

---

### Demo 1 – Scan the code (B, 1:15)

```bash
./demo.sh 1
```

| Enter | What runs | What you will see |
|---|---|---|
| 1st | `trivy fs --severity HIGH,CRITICAL .` | **Report Summary**: `package-lock.json` 4 vulnerabilities, `config.js` 1 secret. Then the lodash table (**Installed** 4.17.11, **Fixed Version**, **Severity**: 1 CRITICAL, 3 HIGH) and the **AWS Access Key ID** secret (CRITICAL) |

The numbers can change a little when Trivy's database updates. Do not promise an exact number.

---

### Demo 2 – Scan the Docker image (C, 1:15)

```bash
./demo.sh 2
```

| Enter | What runs | What you will see |
|---|---|---|
| 1st | `trivy image … demo:old` | `demo:old (debian 10.13)`: about **562** problems |
| 2nd | `trivy image … demo:fixed` | `demo:fixed (alpine)`: about **4** problems |

The command uses `--pkg-types os`. Without it, the summary lists every npm package inside the image (more than 1,000 lines).

---

### Demo 3 – Scan the config files (C, 0:45)

```bash
./demo.sh 3
```

| Enter | What runs | What you will see |
|---|---|---|
| 1st | `trivy config --severity HIGH,CRITICAL .` | Summary: `Dockerfile` **0**, `Dockerfile.old` **1**, `k8s/deployment.yaml` **3** |

**Point at:**
- `Dockerfile.old` → DS-0002: no `USER` line, so the image runs as **root** (admin)
- `k8s/deployment.yaml` → KSV-0017: `privileged: true`

There are 2 other Kubernetes findings. You do not need to explain them.

---

### Demo 4 – Security gate: fail, fix, pass (C, 1:30)

```bash
./demo.sh 4
```

| Enter | What runs | What you will see |
|---|---|---|
| 1st | `trivy fs --severity HIGH,CRITICAL --exit-code 1 .` | The same problems as Demo 1 |
| 2nd | `echo $?` | **1** = **fail**. A pipeline would stop here |
| 3rd | `npm install lodash@4.18.1 …` | `found 0 vulnerabilities`. lodash is now 4.18.1 |
| 4th | `cp config.fixed.js config.js` | Nothing. The key now comes from an environment variable |
| 5th | *(clears the screen)* | – |
| 6th | `trivy fs --severity HIGH,CRITICAL --exit-code 1 .` | `package-lock.json` **0**. `config.js` is gone from the report because the secret is gone |
| 7th | `echo $?` | **0** = **pass** |

If the `npm` line fails (no internet, empty cache), the script prints a yellow message and shows the backup fix,
`git checkout 16e86b7 -- …`. Just press Enter. It needs no internet.

**Optional (VS Code):** open **Source Control** (`Ctrl` + `Shift` + `G`) to show what changed: lodash 4.17.11 → 4.18.1, and the key removed from `config.js`.

**Then:** switch back to the slides. A continues with the GitHub Actions slide.

---

## Part 4 – Reset (after every practice run and after the presentation)

```bash
cd ~/Documents/trivy-demo
./demo.sh reset
```

It must print **"Reset done. The demo problems are back. Ready to demo again."**

What it does:
- `git restore --source=HEAD --staged --worktree .` puts the "bad" files back, even if the backup fix was used
  (the backup fix stages the files, and plain `git restore .` does not undo that).
- `rm -rf node_modules`, in case someone ran a full `npm install`.
- Runs Trivy once to check that the demo problems are back.

Do **not** delete the Docker images or Trivy's cache. Keeping them makes the next demo fast.

---

## If `./demo.sh` does not work

- `permission denied`: run `chmod +x demo.sh`, or use `bash demo.sh 1` instead of `./demo.sh 1`.
- Anything else: type the commands from [COMMANDS.md](COMMANDS.md) by hand.
