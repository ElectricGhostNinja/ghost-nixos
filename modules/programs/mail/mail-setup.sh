# mail-setup — set up mu4e + Gmail for this user.
#
#   mail-setup you@gmail.com [--force]
#
# Writes the personal (address-bearing) files, which stay out of git:
#   ~/.config/isyncrc          mbsync: Gmail <-> ~/Mail/gmail
#   ~/.config/msmtp/config     msmtp: sending through smtp.gmail.com
#   ~/.config/emacs/init-mail.el   mu4e settings (NeoSimple loads it)
# then stores the Gmail app password in the system keyring (KWallet / GNOME
# Keyring), creates the mu index and runs the first sync. Existing files are
# kept unless --force is given. Safe to re-run.

addr="${1:-}"
force="${2:-}"
if [[ "$addr" != *@* ]]; then
  echo "usage: mail-setup you@gmail.com [--force]" >&2
  exit 1
fi

cfg="${XDG_CONFIG_HOME:-$HOME/.config}"
cache="${XDG_CACHE_HOME:-$HOME/.cache}"
maildir="$HOME/Mail"

write() {
  if [[ -e "$1" && "$force" != "--force" ]]; then
    echo "kept     $1 (exists; --force to overwrite)"
    cat >/dev/null
    return
  fi
  mkdir -p "$(dirname "$1")"
  (umask 077 && cat >"$1")
  echo "wrote    $1"
}

write "$cfg/isyncrc" <<EOF
# mbsync (isync) — Gmail. Written by mail-setup; personal, not in git.
# Folders land in ~/Mail/gmail/{Inbox,Sent,Drafts,Trash,Archive}.

IMAPAccount gmail
Host imap.gmail.com
Port 993
TLSType IMAPS
User $addr
PassCmd "secret-tool lookup service gmail user $addr"
AuthMechs LOGIN

IMAPStore gmail-remote
Account gmail

MaildirStore gmail-local
Path $maildir/gmail/
SubFolders Verbatim

Channel gmail-inbox
Far :gmail-remote:INBOX
Near :gmail-local:Inbox
Create Near
Expunge Both
SyncState *

Channel gmail-sent
Far :gmail-remote:"[Gmail]/Sent Mail"
Near :gmail-local:Sent
Create Near
Expunge Both
SyncState *

Channel gmail-drafts
Far :gmail-remote:"[Gmail]/Drafts"
Near :gmail-local:Drafts
Create Near
Expunge Both
SyncState *

Channel gmail-trash
Far :gmail-remote:"[Gmail]/Trash"
Near :gmail-local:Trash
Create Near
Expunge Both
SyncState *

Channel gmail-archive
Far :gmail-remote:"[Gmail]/All Mail"
Near :gmail-local:Archive
Create Near
Expunge Both
SyncState *

Group gmail
Channel gmail-inbox
Channel gmail-sent
Channel gmail-drafts
Channel gmail-trash
Channel gmail-archive
EOF

write "$cfg/msmtp/config" <<EOF
# msmtp — sending through Gmail. Written by mail-setup; personal, not in git.
defaults
auth           on
tls            on
tls_trust_file system
logfile        $cache/msmtp.log

account        gmail
host           smtp.gmail.com
port           465
tls_starttls   off
from           $addr
user           $addr
passwordeval   "secret-tool lookup service gmail user $addr"

account default : gmail
EOF

write "$cfg/emacs/init-mail.el" <<EOF
;;; init-mail.el --- mu4e + Gmail  -*- lexical-binding: t; -*-
;; Written by mail-setup (ghost-nixos); personal, git-ignored by NeoSimple.
;; Sync: mbsync (~/.config/isyncrc). Send: msmtp (~/.config/msmtp/config).
;; The Gmail app password is in the system keyring.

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

(use-package mu4e
  :ensure nil
  :if (locate-library "mu4e")
  :commands mu4e
  :bind ("C-c m" . mu4e)
  :custom
  (user-mail-address "$addr")
  (mu4e-get-mail-command "mbsync gmail")
  (mu4e-update-interval 300)                 ; fetch every 5 min while mu4e runs
  (mu4e-change-filenames-when-moving t)      ; required with mbsync
  (mu4e-search-skip-duplicates t)            ; Archive (All Mail) repeats the rest
  (mu4e-sent-folder "/gmail/Sent")
  (mu4e-drafts-folder "/gmail/Drafts")
  (mu4e-trash-folder "/gmail/Trash")
  (mu4e-refile-folder "/gmail/Archive")
  (mu4e-sent-messages-behavior 'delete)      ; Gmail files sent mail itself
  (mu4e-maildir-shortcuts
   '((:maildir "/gmail/Inbox"   :key ?i)
     (:maildir "/gmail/Sent"    :key ?s)
     (:maildir "/gmail/Drafts"  :key ?d)
     (:maildir "/gmail/Trash"   :key ?t)
     (:maildir "/gmail/Archive" :key ?a)))
  (mu4e-confirm-quit nil)
  (message-kill-buffer-on-exit t)
  (send-mail-function 'sendmail-send-it)
  (message-send-mail-function 'sendmail-send-it)
  (sendmail-program "msmtp")
  (message-sendmail-envelope-from 'header)
  (mail-envelope-from 'header)
  (mail-specify-envelope-from t)
  :config
  ;; Gmail: "d" moves to Trash without also flagging the message deleted,
  ;; which would make mbsync erase it for good instead of trashing it.
  (setf (alist-get 'trash mu4e-marks)
        (list :char '("d" . "▼")
              :prompt "dtrash"
              :dyn-target (lambda (_target msg) (mu4e-get-trash-folder msg))
              :action (lambda (docid msg target)
                        (mu4e--server-move docid (mu4e--mark-check-target target) "-N")))))
EOF

mkdir -p "$maildir/gmail"

# Gmail app password -> system keyring.
if secret-tool lookup service gmail user "$addr" >/dev/null 2>&1; then
  echo "password in keyring"
elif [[ -t 0 ]]; then
  echo
  echo "Paste the Gmail app password (16 letters, from"
  echo "https://myaccount.google.com/apppasswords; needs 2-Step Verification)."
  secret-tool store --label="Gmail app password ($addr)" service gmail user "$addr"
else
  echo
  echo "No app password in the keyring yet. Run in a terminal:"
  echo "  secret-tool store --label='Gmail app password ($addr)' service gmail user $addr"
  echo "then run mail-setup again."
  exit 2
fi

if [[ ! -d "$cache/mu/xapian" ]]; then
  mu init --maildir="$maildir" --my-address="$addr"
fi

echo
echo "First sync (a big mailbox takes a while; re-running resumes)..."
mbsync gmail
mu index
echo
echo "Done. In Emacs: C-c m (or 'm' on the start screen)."
