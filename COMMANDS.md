# Demo Commands (macOS)

Easier: run `./demo.sh 1` … `./demo.sh 4`. It shows each command and runs it when you press Enter.

## Before

```bash
./demo.sh check
```

## Demo 1

```bash
clear
trivy fs --severity HIGH,CRITICAL .
```

## Demo 2

```bash
clear
trivy image --severity HIGH,CRITICAL --table-mode summary --pkg-types os demo:old
```

```bash
trivy image --severity HIGH,CRITICAL --table-mode summary --pkg-types os demo:fixed
```

## Demo 3

```bash
clear
trivy config --severity HIGH,CRITICAL .
```

## Demo 4

```bash
clear
trivy fs --severity HIGH,CRITICAL --exit-code 1 .
echo $?
```

```bash
npm install lodash@4.18.1 --package-lock-only --ignore-scripts --prefer-offline
cp config.fixed.js config.js
```

Backup fix (if npm fails):

```bash
git checkout 16e86b7 -- package.json package-lock.json config.js
```

```bash
clear
trivy fs --severity HIGH,CRITICAL --exit-code 1 .
echo $?
```

## After

```bash
./demo.sh reset
```
