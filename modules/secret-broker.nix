# secret-broker: lets AI agents (running as hadi) USE secrets through
# allowlisted commands without being able to READ them.
# Docs/threat model: ~/dev/secret-broker/README.md
{ pkgs, ... }:
{
  services.secret-broker = {
    enable = true;
    users = [ "hadi" ];

    # sops JSON encrypted to your gpg key. It is encrypted, so being copied to
    # the world-readable /nix/store is fine, and a store path can't be swapped
    # by anything running as hadi. Must be `git add`ed (flake).
    secretsFile = ../secrets/agent.sops.json;

    defaultTtl = 8 * 3600; # `secret-broker unlock` without --ttl
    maxTtl = 12 * 3600;
    # unlock is refused while gpg-agent would keep your passphrase longer than
    # this (seconds). These are the defaults; a 30-day cache always fails.
    gpgCacheLimits = {
      defaultCacheTtl = 900;
      maxCacheTtl = 7200;
    };

    # After the TTL (or `secret-broker lock`) the session is *sealed*: secrets
    # stay in the broker's RAM and reopen with a quick approval in the dialog.
    # `secret-broker lock --forget` (or a reboot) wipes them; gpg is needed again.
    approval = {
      timeout = 120; # seconds the dialog waits
      sealedTimeout = 0; # wipe a sealed session after N seconds; 0 = never
      pin = {
        enable = true; # set it with `secret-broker set-pin`
        minLength = 6;
        maxAttempts = 5; # then wipe; gpg again
      };
      # YubiKey: run `secret-broker fido2-enroll --name yubikey` and paste here.
      # fido2.credentials = [ { name = "yubikey"; id = "..."; publicKey = ../secrets/yubikey.pub; } ];
      # No reader on this machine; enable on one with fprintd.
      fingerprint.enable = false;
    };

    # Example. Enable after adding {"github": {"token": "..."}} to the file.
    profiles.gh = {
      enable = false;
      description = "GitHub CLI (read-mostly)";
      command = "${pkgs.gh}/bin/gh";
      env.GH_TOKEN = "github.token";
      path = [ pkgs.git pkgs.coreutils ];
      allow = [
        [ "pr" "list" "**" ]
        [ "pr" "view" "**" ]
        [ "pr" "checks" "**" ]
        [ "issue" "list" "**" ]
        [ "issue" "view" "**" ]
        [ "run" "list" "**" ]
        [ "run" "view" "**" ]
        [ "api" "repos/*" ]
      ];
      # Never let it print the token or run arbitrary code.
      deny = [
        [ "auth" "**" ]
        [ "alias" "**" ]
        [ "extension" "**" ]
        [ "config" "**" ]
      ];
    };
  };
}
