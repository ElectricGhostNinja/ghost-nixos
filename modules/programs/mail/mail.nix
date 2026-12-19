# Mail: mu4e in Emacs/Neomacs, Gmail over IMAP (mbsync) + SMTP (msmtp).
#
# The repo is public, so nothing personal lives here: run
#   mail-setup [--passwords FILE] you@gmail.com [other@gmail.com ...]
# once per machine. It writes ~/.config/isyncrc, ~/.config/msmtp/config and
# ~/.config/emacs/init-mail.el (git-ignored by NeoSimple), stores the Gmail
# app password in the keyring, and does the first sync into ~/Mail.
{
  flake.modules.homeManager.mail =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        isync # mbsync
        msmtp
        mu
        mu.mu4e # mu4e's Lisp, matching mu; init-mail.el adds it to load-path
        libsecret # secret-tool, for the keyring password
        (writeShellApplication {
          name = "mail-setup";
          runtimeInputs = [
            isync
            msmtp
            mu
            libsecret
            coreutils
          ];
          text = builtins.readFile ./mail-setup.sh;
        })
      ];
    };
}
