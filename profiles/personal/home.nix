{ config, lib, pkgs, ... }:
let
  commonShellFile = lib.escapeShellArg "${config.home.homeDirectory}/.config/zsh/common.zsh";
  customShellFile = lib.escapeShellArg "${config.home.homeDirectory}/.config/zsh/custom.zsh";
  legacyPersonalShellFile = lib.escapeShellArg "${config.home.homeDirectory}/.config/zsh/personal.zsh";
in
{
  imports = [
    ../../apps/helix.nix
    ../../apps/pkg-managers
    ../../apps/zsh.nix
  ];
  programs.fastfetch.enable = true;
  home.packages = [ pkgs.zsh-syntax-highlighting ];
  home.file.".nanorc".text = "include ${pkgs.nano}/share/nano/*.nanorc";
  home.file.".config/zsh/common.zsh".source = ../../resources/zsh/common.zsh;

  programs.zsh.initContent = lib.mkOrder 1200 ''
    pedit() { "''${(@z)''${EDITOR:-vi}}" ${customShellFile}; }
    alias cedit=${lib.escapeShellArg "\${EDITOR:-vi} ${customShellFile}"}
    alias creload=${lib.escapeShellArg "source ${commonShellFile}; source ${customShellFile}"}
    alias commonreload=${lib.escapeShellArg "source ${commonShellFile}"}
    alias preload=${lib.escapeShellArg "source ${commonShellFile}; source ${customShellFile}"}
    if [[ -r ${commonShellFile} ]]; then source ${commonShellFile}; fi
    if [[ -r ${customShellFile} ]]; then source ${customShellFile}; fi
  '';

  home.activation.customShellFiles = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [[ ! -e ${customShellFile} && ! -L ${customShellFile} ]]; then
      run mkdir -p "$(dirname ${customShellFile})"
      if [[ -e ${legacyPersonalShellFile} ]]; then
        run cp ${legacyPersonalShellFile} ${customShellFile}
      else
        run install -m 644 ${../../resources/personal/custom.zsh} ${customShellFile}
      fi
    fi
  '';

  # Keep personal session persistence and all eight original plugins.
  programs.tmux.plugins = with pkgs.tmuxPlugins; [
    logging
    better-mouse-mode
    vim-tmux-navigator
    tmux-fzf
    {
      plugin = fuzzback;
      extraConfig = "set -g @fuzzback-hide-preview 1";
    }
    {
      plugin = resurrect;
      extraConfig = ''
        set -g @resurrect-strategy-nvim 'session'
        set -g @resurrect-capture-pane-contents 'on'
      '';
    }
    {
      plugin = continuum;
      extraConfig = ''
        set -g @continuum-restore 'on'
        set -g @continuum-boot 'on'
        set -g @continuum-save-interval '10'
      '';
    }
  ];
}
