{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    tree
    gnupg
    curl
    unzip
    bat
    file
    xclip
    vim
    openssl
    mkpasswd
    clang
  ];

  programs.zsh = {
    enable = true;
    histFile = "$HOME/.zsh_history";
    histSize = 2000;
  };

  programs.git = {
    enable = true;
    config = [ { core.editor = "vim"; } ];
  };
}
