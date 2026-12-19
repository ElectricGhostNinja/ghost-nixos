# mail-setup — set up mu4e for one or more Gmail accounts.
#
#   mail-setup [--force] [--passwords FILE] you@gmail.com [other@gmail.com ...]
#
# Writes the personal (address-bearing) files, which stay out of git:
#   ~/.config/isyncrc              mbsync: each account <-> ~/Mail/<name>
#   ~/.config/msmtp/config         msmtp: sending through smtp.gmail.com
#   ~/.config/emacs/init-mail.el   mu4e, one context per account
# stores each Gmail app password in the system keyring (KWallet / GNOME
# Keyring) -- or, if the keyring refuses (locked/broken), in
# ~/.local/share/mail-passwords/<address> (mode 600) -- creates the mu index
# and runs the first sync. mbsync/msmtp try the keyring, then that file.
#
# --passwords FILE  read app passwords from lines "PASSWORD / address"
#                   instead of asking (never printed).
# --force           overwrite existing config files (default: keep them).
# <name> is the part before @, with dots as dashes. Safe to re-run.

force=""
pwfile=""
addrs=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    --force) force=1 ;;
    --passwords) pwfile="${2:?--passwords needs a file}"; shift ;;
    *@*) addrs+=("$1") ;;
    *) echo "usage: mail-setup [--force] [--passwords FILE] you@gmail.com ..." >&2; exit 1 ;;
  esac
  shift
done
if [[ ${#addrs[@]} -eq 0 ]]; then
  echo "usage: mail-setup [--force] [--passwords FILE] you@gmail.com ..." >&2
  exit 1
fi

cfg="${XDG_CONFIG_HOME:-$HOME/.config}"
cache="${XDG_CACHE_HOME:-$HOME/.cache}"
maildir="$HOME/Mail"
pwdir="${XDG_DATA_HOME:-$HOME/.local/share}/mail-passwords"
# Shell command mbsync/msmtp run to get an account's password.
passcmd() { echo "secret-tool lookup service gmail user $1 2>/dev/null || cat '$pwdir/$1'"; }
name_of() { local n="${1%%@*}"; echo "${n//./-}"; }

write() {
  if [[ -e "$1" && -z "$force" ]]; then
    echo "kept     $1 (exists; --force to overwrite)"
    cat >/dev/null
    return
  fi
  mkdir -p "$(dirname "$1")"
  (umask 077 && cat >"$1")
  echo "wrote    $1"
}

# ---- mbsync -------------------------------------------------------------
{
  echo "# mbsync (isync) — Gmail. Written by mail-setup; personal, not in git."
  echo "# Each account syncs to ~/Mail/<name>/{Inbox,Sent,Drafts,Trash,Archive}."
  for a in "${addrs[@]}"; do
    n=$(name_of "$a")
    cat <<EOF

IMAPAccount $n
Host imap.gmail.com
Port 993
TLSType IMAPS
User $a
PassCmd "$(passcmd "$a")"
AuthMechs LOGIN

IMAPStore $n-remote
Account $n

MaildirStore $n-local
Path $maildir/$n/
SubFolders Verbatim
EOF
    for pair in "INBOX:Inbox" "[Gmail]/Sent Mail:Sent" "[Gmail]/Drafts:Drafts" \
                "[Gmail]/Trash:Trash" "[Gmail]/All Mail:Archive"; do
      far="${pair%%:*}" near="${pair##*:}"
      cat <<EOF

Channel $n-${near,,}
Far :$n-remote:"$far"
Near :$n-local:$near
Create Near
Expunge Both
SyncState *
EOF
    done
    printf '\nGroup %s\n' "$n"
    for near in inbox sent drafts trash archive; do echo "Channel $n-$near"; done
  done
} | write "$cfg/isyncrc"

# ---- msmtp --------------------------------------------------------------
{
  cat <<EOF
# msmtp — sending through Gmail. Written by mail-setup; personal, not in git.
# The account is picked by the From address (mu4e passes it as envelope-from).
defaults
auth           on
tls            on
tls_trust_file system
logfile        $cache/msmtp.log
EOF
  for a in "${addrs[@]}"; do
    cat <<EOF

account        $(name_of "$a")
host           smtp.gmail.com
port           465
tls_starttls   off
from           $a
user           $a
passwordeval   "$(passcmd "$a")"
EOF
  done
  printf '\naccount default : %s\n' "$(name_of "${addrs[0]}")"
} | write "$cfg/msmtp/config"

# ---- mu4e ---------------------------------------------------------------
{
  cat <<'EOF'
;;; init-mail.el --- mu4e + Gmail  -*- lexical-binding: t; -*-
;; Written by mail-setup (ghost-nixos); personal, git-ignored by NeoSimple.
;; Sync: mbsync (~/.config/isyncrc). Send: msmtp (~/.config/msmtp/config).
;; App passwords are in the system keyring.

;; mu, mbsync, msmtp and mu4e's Lisp come from Nix: the NixOS per-user
;; profile, or ~/.nix-profile on other distros.
(dolist (profile (list (expand-file-name "~/.nix-profile")
                       (format "/etc/profiles/per-user/%s" user-login-name)))
  (let ((bin (expand-file-name "bin" profile))
        (lisp (expand-file-name "share/emacs/site-lisp/mu4e" profile)))
    (when (file-directory-p bin)
      (add-to-list 'exec-path bin)
      (setenv "PATH" (concat bin path-separator (getenv "PATH"))))
    (when (file-directory-p lisp)
      (add-to-list 'load-path lisp))))

(defconst my/mail-accounts
  '(
EOF
  for a in "${addrs[@]}"; do printf '    ("%s" . "%s")\n' "$(name_of "$a")" "$a"; done
  cat <<'EOF'
    )
  "Mail accounts: (MAILDIR-NAME . ADDRESS). The first is the default.")

(defun my/mail-account (msg)
  "Maildir name of the account MSG belongs to (else the current From)."
  (or (and msg
           (let ((md (mu4e-message-field msg :maildir)))
             (and md (string-match "\\`/\\([^/]+\\)/" md) (match-string 1 md))))
      (car (rassoc user-mail-address my/mail-accounts))
      (caar my/mail-accounts)))

(use-package mu4e
  :ensure nil
  :if (locate-library "mu4e")
  :commands mu4e
  :bind ("C-c m" . mu4e)
  :custom
  (mu4e-get-mail-command "mbsync -a")
  (mu4e-update-interval 300)                 ; fetch every 5 min while mu4e runs
  (mu4e-change-filenames-when-moving t)      ; required with mbsync
  (mu4e-search-skip-duplicates t)            ; Archive (All Mail) repeats the rest
  (mu4e-sent-messages-behavior 'delete)      ; Gmail files sent mail itself
  (mu4e-context-policy 'pick-first)
  (mu4e-compose-context-policy 'ask-if-none) ; replies use the account mailed to
  (mu4e-confirm-quit nil)
  (message-kill-buffer-on-exit t)
  (send-mail-function 'sendmail-send-it)
  (message-send-mail-function 'sendmail-send-it)
  (sendmail-program "msmtp")                 ; picks the account by From
  (message-sendmail-envelope-from 'header)
  (mail-envelope-from 'header)
  (mail-specify-envelope-from t)
  :config
  ;; Folders follow the message's account (or the current context).
  (setq mu4e-sent-folder    (lambda (msg) (format "/%s/Sent"    (my/mail-account msg)))
        mu4e-drafts-folder  (lambda (msg) (format "/%s/Drafts"  (my/mail-account msg)))
        mu4e-trash-folder   (lambda (msg) (format "/%s/Trash"   (my/mail-account msg)))
        mu4e-refile-folder  (lambda (msg) (format "/%s/Archive" (my/mail-account msg))))

  ;; One context per account: sets From, and is picked for replies by the
  ;; folder the message is in.
  (setq mu4e-contexts
        (mapcar
         (lambda (acct)
           (let ((name (car acct)) (addr (cdr acct)))
             (make-mu4e-context
              :name name
              :match-func (lambda (msg)
                            (when msg
                              (string-prefix-p (format "/%s/" name)
                                               (mu4e-message-field msg :maildir))))
              :vars (list (cons 'user-mail-address addr)))))
         my/mail-accounts))

  ;; Inbox shortcuts: j 1, j 2, ... in account order.
  (setq mu4e-maildir-shortcuts
        (let ((i 0))
          (mapcar (lambda (acct)
                    (setq i (1+ i))
                    (list :maildir (format "/%s/Inbox" (car acct))
                          :key (+ ?0 i) :name (cdr acct)))
                  my/mail-accounts)))

  ;; "All inboxes" bookmark (b i).
  (add-to-list 'mu4e-bookmarks
               (list :name "All inboxes" :key ?i
                     :query (mapconcat (lambda (acct) (format "maildir:/%s/Inbox" (car acct)))
                                       my/mail-accounts " OR ")))

  ;; Gmail: "d" moves to Trash without also flagging the message deleted,
  ;; which would make mbsync erase it for good instead of trashing it.
  (setf (alist-get 'trash mu4e-marks)
        (list :char '("d" . "▼")
              :prompt "dtrash"
              :dyn-target (lambda (_target msg) (mu4e-get-trash-folder msg))
              :action (lambda (docid msg target)
                        (mu4e--server-move docid (mu4e--mark-check-target target) "-N")))))
EOF
} | write "$cfg/emacs/init-mail.el"

# ---- passwords ----------------------------------------------------------
have_pw() {
  secret-tool lookup service gmail user "$1" >/dev/null 2>&1 || [[ -s "$pwdir/$1" ]]
}
store_pw() { # address; password on stdin
  local pw
  pw=$(cat)
  if printf '%s' "$pw" | secret-tool store --label="Gmail app password ($1)" service gmail user "$1" 2>/dev/null; then
    echo "password stored in keyring: $1"
  else
    mkdir -p "$pwdir" && chmod 700 "$pwdir"
    (umask 077 && printf '%s' "$pw" >"$pwdir/$1")
    echo "password stored in $pwdir (keyring unavailable): $1"
  fi
}

missing=()
for a in "${addrs[@]}"; do
  mkdir -p "$maildir/$(name_of "$a")"
  if have_pw "$a"; then
    echo "password present: $a"
    continue
  fi
  pw=""
  if [[ -n "$pwfile" ]]; then
    pw=$(awk -F' / ' -v a="$a" 'NF==2 && $2==a {gsub(/[[:space:]]/, "", $1); print $1; exit}' "$pwfile")
  elif [[ -t 0 ]]; then
    read -r -s -p "App password for $a (https://myaccount.google.com/apppasswords): " pw
    echo
    pw="${pw// /}"
  fi
  if [[ -n "$pw" ]]; then
    printf '%s' "$pw" | store_pw "$a"
  else
    missing+=("$a")
  fi
done
unset pw
if [[ ${#missing[@]} -gt 0 ]]; then
  echo
  echo "No app password for: ${missing[*]}"
  echo "Run mail-setup again in a terminal, or with --passwords FILE."
  exit 2
fi

# ---- index + first sync -------------------------------------------------
if [[ ! -d "$cache/mu/xapian" ]]; then
  my=()
  for a in "${addrs[@]}"; do my+=("--my-address=$a"); done
  mu init --maildir="$maildir" "${my[@]}"
fi

echo
echo "First sync (big mailboxes take a while; re-running resumes)..."
# One account failing (e.g. a wrong app password) shouldn't stop the others
# from being indexed.
sync_ok=1
mbsync -a || sync_ok=""
mu index
echo
if [[ -n "$sync_ok" ]]; then
  echo "Done. In Emacs: C-c m (or 'm' on the start screen)."
else
  echo "Synced what it could; some accounts failed (see the errors above)."
  echo "Fix their app passwords and run mail-setup again."
  exit 3
fi
