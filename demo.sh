#!/usr/bin/env bash
# Runs the Trivy demo one step at a time.
# Each command is shown first. Press Enter to run it.
#
#   ./demo.sh check   before class: is everything ready?
#   ./demo.sh 1       Demo 1 – scan the code
#   ./demo.sh 2       Demo 2 – scan the Docker images
#   ./demo.sh 3       Demo 3 – scan the config files
#   ./demo.sh 4       Demo 4 – security gate: fail, fix, pass
#   ./demo.sh reset   put the demo problems back

cd "$(dirname "$0")" || exit 1

LAST=0

# Show a command like a prompt, wait for Enter, then run it.
step() {
  printf '\n\033[1;32m$\033[0m \033[1m%s\033[0m ' "$1"
  read -r
  if [ "$1" = 'echo $?' ]; then
    echo "$LAST"
  else
    eval "$1"
    LAST=$?
  fi
}

case "$1" in
  1)
    clear
    step 'trivy fs --severity HIGH,CRITICAL .'
    ;;
  2)
    clear
    step 'trivy image --severity HIGH,CRITICAL --table-mode summary --pkg-types os demo:old'
    step 'trivy image --severity HIGH,CRITICAL --table-mode summary --pkg-types os demo:fixed'
    ;;
  3)
    clear
    step 'trivy config --severity HIGH,CRITICAL .'
    ;;
  4)
    clear
    step 'trivy fs --severity HIGH,CRITICAL --exit-code 1 .'
    step 'echo $?'
    step 'npm install lodash@4.18.1 --package-lock-only --ignore-scripts --prefer-offline'
    if [ "$LAST" -ne 0 ]; then
      printf '\n\033[33mnpm failed, using the backup fix (no internet needed).\033[0m\n'
      step 'git checkout 16e86b7 -- package.json package-lock.json config.js'
    fi
    step 'cp config.fixed.js config.js'
    read -r -p $'\n(Press Enter to scan again) '
    clear
    step 'trivy fs --severity HIGH,CRITICAL --exit-code 1 .'
    step 'echo $?'
    ;;
  reset)
    git restore --source=HEAD --staged --worktree .
    rm -rf node_modules
    git status --short
    trivy fs --severity HIGH,CRITICAL --exit-code 1 . > /dev/null 2>&1
    if [ $? -eq 1 ]; then
      echo "Reset done. The demo problems are back. Ready to demo again."
    else
      echo "Something is wrong: Trivy did not find the demo problems. Check git status."
    fi
    ;;
  check)
    ok=1
    trivy --version | head -1
    trivy --version | grep -q '0\.69\.4' && { echo "STOP: Trivy 0.69.4 is the malicious version. Run: brew upgrade trivy"; ok=0; }
    docker info > /dev/null 2>&1 || { echo "Docker is not running. Open Docker Desktop."; ok=0; }
    for img in demo:old demo:fixed; do
      docker image inspect "$img" > /dev/null 2>&1 || { echo "Missing image $img. See \"Running the demo\" in README.md."; ok=0; }
    done
    [ -z "$(git status --porcelain)" ] || { echo "Repo is not clean. Run: ./demo.sh reset"; ok=0; }
    echo "Updating Trivy's database and checks (needs internet)..."
    trivy image --download-db-only > /dev/null 2>&1 || echo "Could not update the database. In class, add --skip-db-update to the commands."
    trivy config . > /dev/null 2>&1
    [ $ok -eq 1 ] && echo "All good. Ready to demo."
    ;;
  *)
    echo "Usage: ./demo.sh check | 1 | 2 | 3 | 4 | reset"
    ;;
esac
