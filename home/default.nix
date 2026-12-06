# Replaces scripts/*.sh, bashrc, bashrc.d/*, gitconfig, tmux.conf, theme.omp.json
# and claude/ from the former imperative setup.
{ pkgs, lib, ... }:

let
  # bashrc.d fragments that are handled natively below or make no sense on Nix.
  skippedFragments = [
    "bash" # translated to programs.bash / sessionVariables
    "ohmyposh" # programs.oh-my-posh
    "python" # pyenv, use nix shells instead
    "rust" # ~/.cargo/env, use rustup from nix
    "hostname" # hostname is declared in the NixOS config
  ];
  fragments = lib.filterAttrs
    (name: type: type == "regular" && !(builtins.elem name skippedFragments))
    (builtins.readDir ../bashrc.d);
in
{
  home.username = "antoine";
  home.homeDirectory = "/home/antoine";
  home.stateVersion = "25.11";

  nixpkgs.config.allowUnfree = true;

  home.packages = with pkgs; [
    # Essentials
    git
    jq
    yq-go
    bat
    glow
    skim
    tldr
    gh
    bitwarden-cli
    keyutils
    shellcheck
    ansible

    # Dev
    gcc
    gnumake
    clang-tools
    go
    rustup
    python3
    claude-code
    ollama

    # Cloud / infra
    awscli2
    terraform
    opentofu
    tfswitch
    tflint
    terraform-docs
    pulumi-bin
    vault

    # Kubernetes
    kubectl
    kubernetes-helm
    kustomize
    kind
    minikube
    kubectx # also provides kubens
    kube-linter
    kubesec
    cilium-cli
    hubble
    cmctl
    cri-tools
    falcoctl

    # Containers / security
    crane
    hadolint
    conftest
    trivy
    grype
    syft
    checkmake

    # Desktop
    xournalpp
    protonvpn-gui
    mullvad-vpn
  ];

  # Not in nixpkgs, still to package (scripts/ on the main branch):
  #   hclq, cf2tf, tfam, tfexe

  home.sessionVariables.EDITOR = "vim";

  programs.bash = {
    enable = true;
    historyControl = [ "ignoreboth" "erasedups" ];
    shellAliases = {
      g = "grep -arn --exclude-dir=.terraform*";
      ls = "ls --color=always";
      vi = "vim";
    };
    initExtra = ''
      GPG_TTY="$(tty)"
      export GPG_TTY
      export HISTTIMEFORMAT="%F %T "
      export PROMPT_COMMAND="''${PROMPT_COMMAND:+$PROMPT_COMMAND$'\n'}history -a; history -c; history -r"

      for rc in ~/.bashrc.d/*; do
        [ -f "$rc" ] && . "$rc"
      done
      unset rc
    '';
  };

  home.file = (lib.mapAttrs'
    (name: _: lib.nameValuePair ".bashrc.d/${name}" { source = ../bashrc.d/${name}; })
    fragments) // {
    ".claude/CLAUDE.md".source = ../claude/CLAUDE.md;
  };

  programs.oh-my-posh = {
    enable = true;
    enableBashIntegration = true;
    configFile = ../theme.omp.json;
  };

  programs.tmux = {
    enable = true;
    historyLimit = 100000;
    shell = "${pkgs.bashInteractive}/bin/bash";
  };

  programs.git = {
    enable = true;
    ignores = lib.splitString "\n" (lib.removeSuffix "\n" (builtins.readFile ../gitignore));
    settings = {
      user = {
        name = "Antoine Barthelemy";
        email = "antoine@linux.com";
      };
      push.autoSetupRemote = true;
      pull.rebase = true;
      commit.gpgsign = true;
      credential.helper = "store";
      core.editor = "vim";
      url."git@github.com:".insteadOf = "https://github.com/";
      init.defaultBranch = "main";
      diff.tool = "vimdiff";
      difftool.prompt = false;
    };
    # The signing key is a secret imported from Bitwarden: write
    #   [user]
    #     signingkey = <KEY>
    # to ~/.config/git/local (see scripts/gitconfig.sh on the main branch).
    includes = [{ path = "~/.config/git/local"; }];
  };

  # Claude Code. Only CLAUDE.md is managed: Claude Code rewrites settings.json
  # itself, which a read-only store symlink would break. settings.json is
  # seeded once instead.
  home.activation.claudeSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ ! -e "$HOME/.claude/settings.json" ]; then
      install -Dm644 ${../claude/settings.json} "$HOME/.claude/settings.json"
    fi
  '';

  # Vim plugins (scripts/vim.sh)
  home.activation.vimPlugins = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ ! -d "$HOME/.vim" ]; then
      ${pkgs.git}/bin/git clone https://github.com/Ant0wan/vim-plugin/ "$HOME/.vim"
    fi
  '';

  xdg.userDirs = {
    enable = true;
    createDirectories = false;
    desktop = "$HOME/.Desktop";
    download = "$HOME";
    templates = "$HOME/.Templates";
    publicShare = "$HOME/.Public";
    documents = "$HOME";
    music = "$HOME";
    pictures = "$HOME";
    videos = "$HOME";
  };

  programs.home-manager.enable = true;
}
