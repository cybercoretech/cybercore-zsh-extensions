#!/usr/bin/env zsh
#
# zsh-tldr — instant command cheatsheets from a built-in page set.
# No network, no dependencies. Complements `cdoc` (man lookup).
#
# Commands:
#   ctldr <command>      Show cheatsheet for a command
#   ctldr search <term>  Search cheatsheet names/descriptions
#   ctldr list           List all covered commands
#
# Pages live in $CTLRD_PAGES_DIR/<cmd>.md if you want to extend them;
# built-in fallbacks cover the most common tools.

typeset -g CTLRD_PAGES_DIR="${CTLRD_PAGES_DIR:-${XDG_DATA_HOME:-$HOME/.local/share}/cybercore/tldr/pages}"
mkdir -p "$CTLRD_PAGES_DIR"

# Built-in cheatsheets: cmd -> description; body printed by _ctldr_page.
_ctldr_page() {
  case "$1" in
    tar) cat <<'EOF'
Create archive:   tar -czf out.tgz dir/
Extract:          tar -xzf in.tgz
List contents:    tar -tzf in.tgz
Append files:     tar -rf out.tar file1 file2
bz2 variant:      -cjf / -xjf instead of -czf / -xzf
EOF
      ;;
    git) cat <<'EOF'
Stage all:        git add -A
Commit:           git commit -m "type: summary"
Undo last commit: git reset --soft HEAD~1
Stash:            git stash push -m "name" / git stash pop
Branches:         git branch -a / git switch -c name
Diff staged:      git diff --cached
Log graph:        git log --oneline --graph -20
EOF
      ;;
    ssh) cat <<'EOF'
Basic:            ssh user@host
Port + key:       ssh -p 2222 -i ~/.ssh/key user@host
Tunnel local:     ssh -L 8080:localhost:80 user@host
Tunnel remote:    ssh -R 9090:localhost:3000 user@host
Dynamic (SOCKS):  ssh -D 1080 user@host
EOF
      ;;
    docker) cat <<'EOF'
Run detached:     docker run -d --name app image
Shell inside:     docker exec -it app sh
Logs follow:      docker logs -f app
Compose up/down:  docker compose up -d / docker compose down
Images cleanup:   docker image prune -a
EOF
      ;;
    kubectl) cat <<'EOF'
Get resources:    kubectl get pods -A
Describe:         kubectl describe pod name -n ns
Logs follow:      kubectl logs -f deploy/name
Apply:            kubectl apply -f manifest.yaml
Port-forward:     kubectl port-forward svc/name 8080:80
EOF
      ;;
    journalctl) cat <<'EOF'
Follow all:       journalctl -f
Since boot:       journalctl -b
Unit logs:        journalctl -u servicename -f
Priority err+:    journalctl -p err -b
User journal:     journalctl --user -f
EOF
      ;;
    systemctl) cat <<'EOF'
Start/stop:       systemctl --user start app.service
Enable at boot:   systemctl --user enable app.service
Status:           systemctl --user status app.service
Logs:             journalctl --user -u app.service -f
Reload config:    systemctl --user daemon-reload
EOF
      ;;
    find) cat <<'EOF'
By name:          find . -name '*.log'
By type+size:     find . -type f -size +100M
Modified today:   find . -mtime -1
Delete matches:   find . -name '*.tmp' -delete   (careful!)
Exec per file:    find . -name '*.jpg' -exec convert {} {}.png \;
EOF
      ;;
    grep) cat <<'EOF'
Recursive:        grep -r 'pattern' dir/
Ignore case:      grep -ri 'pattern' .
Word match:       grep -rw 'word' file
Count only:       grep -rc 'pattern' dir/
Invert:           grep -v 'pattern' file
With context:     grep -n -C3 'pattern' file
EOF
      ;;
    sed) cat <<'EOF'
Replace in place: sed -i 's/old/new/g' file
Print lines:      sed -n '10,20p' file
Delete lines:     sed '5,10d' file
Substitute nth:   sed 's/old/new/2' file
Multiple expr:    sed -e 's/a/b/' -e '/^$/d' file
EOF
      ;;
    awk) cat <<'EOF'
Print column:     awk '{print $1}' file
Sum column:       awk '{s+=$2} END{print s}' file
Filter rows:      awk '$3 > 100' file
Custom sep:       awk -F: '{print $1}' /etc/passwd
Count matches:    awk '/error/{c++} END{print c}' log
EOF
      ;;
    curl) cat <<'EOF'
GET to file:      curl -o out.html url
Silent + fail:    curl -fsSL url -o file
POST json:        curl -X POST -H 'Content-Type: application/json' -d '{}' url
Show headers:     curl -I url
Download resume:  curl -C - -O url
EOF
      ;;
    jq) cat <<'EOF'
Keys:             jq 'keys' file.json
Select field:     jq '.user.name' file.json
Array map:        jq '.items[].name' file.json
Filter:           jq '.items[] | select(.x > 1)' f.json
Raw output:       jq -r '.name' f.json
EOF
      ;;
    rsync) cat <<'EOF'
Dir sync:         rsync -avh src/ dst/
Dry run:          rsync -avhn src/ dst/
Delete extras:    rsync -avh --delete src/ dst/
Exclude:          rsync -avh --exclude '*.log' src/ dst/
Remote:           rsync -avh src/ host:/path/
EOF
      ;;
    chmod) cat <<'EOF'
Recursive 755:    chmod -R 755 dir/
Add exec:         chmod +x script.sh
Files only:       find dir -type f -exec chmod 644 {} +
Dirs only:        find dir -type d -exec chmod 755 {} +
EOF
      ;;
    dd) cat <<'EOF'
Disk to file:     dd if=/dev/sda of=disk.img bs=4M status=progress
File to disk:     dd if=img of=/dev/sda bs=4M conv=fsync
Zero a file:      dd if=/dev/zero of=zero.bin bs=1M count=100
Clone device:     dd if=/dev/sda of=/dev/sdb bs=4M status=progress conv=noerror,sync
EOF
      ;;
    openssl) cat <<'EOF'
Self-signed cert: openssl req -x509 -newkey rsa:2048 -keyout k.pem -out c.pem -days 365
Check cert:       openssl x509 -in c.pem -text -noout
Expiry date:      openssl x509 -enddate -noout -in c.pem
Hash file:        openssl dgst -sha256 file
EOF
      ;;
    *) return 1 ;;
  esac
}

_ctldr_index() {
  # One-line index of built-in + user pages.
  local cmds=(tar git ssh docker kubectl journalctl systemctl find grep sed awk curl jq rsync chmod dd openssl)
  local c
  for c in "${cmds[@]}"; do print -r -- "$c"; done
  for f in "$CTLRD_PAGES_DIR"/*.md(N); do print -r -- "${${f:t}%.md} (custom)"; done
}

ctldr() {
  local q="${1:-list}"
  case "$q" in
    list) _ctldr_index ;;
    search)
      shift
      local term="$*"
      [[ -n "$term" ]] || { print "Usage: ctldr search <term>"; return 2; }
      _ctldr_index | grep -i -- "$term" || print "No matches."
      ;;
    *)
      # User page overrides built-in.
      local page="$CTLRD_PAGES_DIR/$q.md"
      if [[ -f "$page" ]]; then
        cat "$page"
      elif _ctldr_page "$q"; then
        :
      else
        print -u2 "ctldr: no page for '$q' (try: ctldr search $q)"
        return 1
      fi
      ;;
  esac
}
