#!/usr/bin/env zsh
#
# zsh-pipeline-explainer — explain what a shell pipeline does, stage by stage.
#
# Local rule-based explainer: splits the pipeline on |, &&, ||, ; and
# describes each stage from a built-in command dictionary. Nothing is
# executed — output is for review only.
#
# Commands:
#   cpe <command line>    Explain the given pipeline
#   cpe --last            Explain the last command from history
#
# Configuration:
#   CPE_STRICT   Warn loudly on unrecognized stages (default: 1)

# Dictionary: pattern -> explanation. First match wins per stage.
_cpe_rule() {
  # Echo the explanation for a command name, or nothing.
  case "$1" in
    grep) print -r -- 'filters lines matching a pattern (use -i case-insensitive, -v invert, -r recursive)' ;;
    egrep) print -r -- 'extended-regex grep' ;;
    fgrep) print -r -- 'fixed-string grep (pattern is literal)' ;;
    rg) print -r -- 'ripgrep: fast recursive regex search across files' ;;
    awk) print -r -- 'awk: column/record processing language; common forms: {print $1}, -F sep, NR/NF' ;;
    sed) print -r -- 'sed: stream editor; s/find/replace/, -i in-place, -n suppress default print' ;;
    sort) print -r -- 'sorts lines; -n numeric, -r reverse, -u unique, -h human-size' ;;
    uniq) print -r -- 'deduplicates adjacent lines; needs sort first for full dedup' ;;
    head) print -r -- 'prints first N lines (default 10); -n N, -c bytes' ;;
    tail) print -r -- 'prints last N lines; -f follows file growth' ;;
    wc) print -r -- 'counts lines/words/bytes' ;;
    cut) print -r -- 'cuts columns/fields; -d delimiter, -f fields, -c characters' ;;
    tr) print -r -- 'translates or deletes characters' ;;
    xargs) print -r -- 'builds argument lists from stdin and runs a command on them' ;;
    find) print -r -- 'searches directory tree; -name, -type, -mtime, -exec' ;;
    jq) print -r -- 'jq: JSON query/filter tool' ;;
    curl) print -r -- 'curl: HTTP client; -s silent, -o output file, -X method, -d data' ;;
    wget) print -r -- 'wget: HTTP/FTP download' ;;
    ssh) print -r -- 'ssh: remote shell; -p port, -i key, user@host command' ;;
    scp) print -r -- 'scp: secure copy between hosts' ;;
    git) print -r -- 'git: version control; common: status, diff, log, add, commit, push, pull, checkout, branch' ;;
    docker) print -r -- 'docker: containers; common: ps, logs, exec, build, run, compose' ;;
    kubectl) print -r -- 'kubectl: Kubernetes CLI; get/describe/logs/apply/delete' ;;
    npm) print -r -- 'npm: Node package manager; install/run/test/publish' ;;
    pnpm) print -r -- 'pnpm: fast Node package manager' ;;
    yarn) print -r -- 'yarn: Node package manager' ;;
    cargo) print -r -- 'cargo: Rust build tool; build/test/run/clippy' ;;
    pytest) print -r -- 'pytest: Python test runner' ;;
    python3) print -r -- 'python3: Python interpreter; -m module, -c code, script.py' ;;
    python) print -r -- 'python: Python interpreter' ;;
    node) print -r -- 'node: JavaScript runtime' ;;
    make) print -r -- 'make: build automation; runs Makefile targets' ;;
    tar) print -r -- 'tar: archive tool; -c create, -x extract, -f file, -z gzip, -j bzip2' ;;
    zip) print -r -- 'zip: create zip archives' ;;
    unzip) print -r -- 'unzip: extract zip archives' ;;
    chmod) print -r -- 'chmod: change file permissions (octal or symbolic)' ;;
    chown) print -r -- 'chown: change file owner/group' ;;
    ln) print -r -- 'ln: create links; -s symbolic, -f force' ;;
    cp) print -r -- 'copies files/directories; -r recursive, -i interactive, -v verbose' ;;
    mv) print -r -- 'moves/renames files' ;;
    mkdir) print -r -- 'creates directories; -p parents' ;;
    rm) print -r -- 'removes files; -r recursive, -f force (destructive)' ;;
    cat) print -r -- 'concatenates and prints files' ;;
    less) print -r -- 'less: paginated file viewer' ;;
    man) print -r -- 'man: manual pages' ;;
    echo) print -r -- 'prints its arguments' ;;
    printf) print -r -- 'prints formatted output' ;;
    date) print -r -- 'prints/formats date and time' ;;
    tee) print -r -- 'duplicates stdin to stdout and files; -a append' ;;
    diff) print -r -- 'compares files line by line' ;;
    patch) print -r -- 'applies unified diffs' ;;
    which) print -r -- 'locates a command in PATH' ;;
    whereis) print -r -- 'locates binary/source/manual pages' ;;
    ps) print -r -- 'ps: process status snapshot' ;;
    top) print -r -- 'top: interactive process viewer' ;;
    htop) print -r -- 'htop: interactive process viewer' ;;
    kill) print -r -- 'kill: sends signals to processes; -9 SIGKILL, -15 SIGTERM' ;;
    killall) print -r -- 'killall: signal processes by name' ;;
    df) print -r -- 'df: filesystem disk space usage' ;;
    du) print -r -- 'du: disk usage of files/dirs; -h human, -s summary' ;;
    free) print -r -- 'free: memory usage' ;;
    uname) print -r -- 'uname: system information; -a all' ;;
    whoami) print -r -- 'prints effective username' ;;
    hostname) print -r -- 'prints system hostname' ;;
    env) print -r -- 'env: prints environment or runs a command with modified env' ;;
    export) print -r -- 'export: marks a shell variable for export to children' ;;
    source) print -r -- 'source (.).: executes a file in the current shell' ;;
    cd) print -r -- 'changes working directory' ;;
    ls) print -r -- 'lists directory contents; -l long, -a all, -h human, -t time' ;;
    pwd) print -r -- 'prints working directory' ;;
    history) print -r -- 'history: command history; fc -l similar' ;;
    alias) print -r -- 'alias: defines or lists command aliases' ;;
    type) print -r -- 'type: shows how a command name would be interpreted' ;;
    command) print -r -- 'command: bypasses shell functions to run the real command' ;;
    nohup) print -r -- 'nohup: run command immune to hangups' ;;
    sleep) print -r -- 'sleep: pause for N seconds' ;;
    timeout) print -r -- 'timeout: run command with a time limit' ;;
    watch) print -r -- 'watch: run a command repeatedly' ;;
    parallel) print -r -- 'parallel: run jobs in parallel' ;;
    column) print -r -- 'column: formats text into columns; -t table' ;;
    nl) print -r -- 'nl: numbers lines' ;;
    basename) print -r -- 'basename: strip directory from path' ;;
    dirname) print -r -- 'dirname: strip last path component' ;;
    realpath) print -r -- 'realpath: resolve to absolute canonical path' ;;
    readlink) print -r -- 'readlink: resolve symlinks' ;;
    stat) print -r -- 'stat: file status details' ;;
    file) print -r -- 'file: determine file type' ;;
    strings) print -r -- 'strings: extract printable strings from binary' ;;
    hexdump) print -r -- 'hexdump: hex dump of files' ;;
    base64) print -r -- 'base64: base64 encode/decode' ;;
    md5sum) print -r -- 'md5sum: MD5 checksums' ;;
    sha256sum) print -r -- 'sha256sum: SHA-256 checksums' ;;
    gpg) print -r -- 'gpg: GNU Privacy Guard encryption/signing' ;;
    openssl) print -r -- 'openssl: TLS/crypto toolkit' ;;
    ping) print -r -- 'ping: ICMP echo to a host' ;;
    traceroute) print -r -- 'traceroute: trace network path' ;;
    dig) print -r -- 'dig: DNS lookup tool' ;;
    nslookup) print -r -- 'nslookup: DNS lookup' ;;
    host) print -r -- 'host: DNS lookup' ;;
    ip) print -r -- 'ip: network configuration; addr/link/route/ neigh' ;;
    ifconfig) print -r -- 'ifconfig: network interface configuration' ;;
    ss) print -r -- 'ss: socket statistics; -tlnp listening TCP' ;;
    netstat) print -r -- 'netstat: network connections' ;;
    nmap) print -r -- 'nmap: network scanner' ;;
    tcpdump) print -r -- 'tcpdump: packet capture' ;;
    journalctl) print -r -- 'journalctl: query systemd journal logs' ;;
    sudo) print -r -- 'sudo: run command as superuser' ;;
    su) print -r -- 'su: substitute user' ;;
    useradd) print -r -- 'useradd: create user account' ;;
    passwd) print -r -- 'passwd: change password' ;;
    crontab) print -r -- 'crontab: scheduled job management' ;;
    mount) print -r -- 'mount: mount filesystems' ;;
    umount) print -r -- 'umount: unmount filesystems' ;;
    fdisk) print -r -- 'fdisk: partition table manipulation' ;;
    lsblk) print -r -- 'lsblk: list block devices' ;;
    lsof) print -r -- 'lsof: list open files' ;;
    strace) print -r -- 'strace: trace system calls' ;;
    gdb) print -r -- 'gdb: GNU debugger' ;;
    vim) print -r -- 'vim: text editor' ;;
    nano) print -r -- 'nano: text editor' ;;
    code) print -r -- 'code: VS Code editor/CLI' ;;
    tmux) print -r -- 'tmux: terminal multiplexer' ;;
    screen) print -r -- 'screen: terminal multiplexer' ;;
  esac
}


_cpe_explain_stage() {
  # $1 = one stage (already trimmed of leading env assignments/redirections kept as-is)
  local stage="$1"
  # Strip leading VAR=value assignments for matching; take first word.
  local -a swords
  swords=( "${(@z)stage}" )
  local cmd="${swords[1]:-}"
  # Skip leading VAR=value assignments.
  while [[ "$cmd" == [A-Za-z_]*=* ]]; do
    swords=( "${swords[@]:1}" )
    cmd="${swords[1]:-}"
  done
  cmd="${cmd:t}"
  cmd="${cmd##*/}"

  # Handle redirections/pipes meta tokens.
  case "$stage" in
    *'>>'*) print -P "%F{yellow}→%f appends output to a file" ;;
    *'>'*)  print -P "%F{yellow}→%f redirects stdout to a file (overwrites)" ;;
    *'<'*)  print -P "%F{yellow}←%f redirects a file to stdin" ;;
    *'2>'*|*'&>'*) print -P "%F{yellow}→%f redirects stderr/output" ;;
  esac

  local expl="$(_cpe_rule "$cmd")"
  if [[ -n "$expl" ]]; then
    print -r -- "  $cmd — $expl"
  else
    print -P "%F{red}  ? $cmd%f — no local rule; verify before running"
    (( CPE_STRICT )) && print -P "%F{red}    (unrecognized command — review carefully)%f"
  fi
}

cpe() {
  local input="$*"
  [[ -n "$input" ]] || { print "Usage: cpe <command line> | cpe --last"; return 2; }
  if [[ "$input" == "--last" ]]; then
    input="$(fc -ln -1 2>/dev/null)"
    [[ -n "$input" ]] || { print "No history."; return 1; }
    print -P "%F{cyan}[cpe]%f last command: $input"
  fi

  print -P "%F{cyan}[cpe]%f explaining (nothing will be executed):"
  print -r -- "  $input"
  print ""

  # Tokenize like the shell would ((z) respects quotes), then split stages
  # on the pipeline/sequence operators |, ||, &&, ;
  local -a words
  words=( "${(@z)input}" )
  local stage="" op="" w n=0
  _cpe_flush() {
    (( ++n ))
    stage="${stage## }"; stage="${stage%% #*}"
    [[ -n "$stage" ]] || return 0
    print -P "%F{blue}Stage $n%f ${op:+(after '$op')}"
    _cpe_explain_stage "$stage"
    print ""
    stage=""
  }
  for w in "${words[@]}"; do
    case "$w" in
      '|'|'||'|'&&'|';')
        _cpe_flush
        op="$w"
        ;;
      *)
        stage+="${stage:+ }$w"
        ;;
    esac
  done
  _cpe_flush
  print -P "%F{cyan}[cpe]%f Review the explanation. Run the command yourself if it looks right."
}
