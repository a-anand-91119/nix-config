{ host, ... }:

{
  homebrew = {
    enable = host.manageHomebrew;
    brews = [
      "graphviz"
      "gsed"
      "kubectl"
      "helm"
      "k9s"
      "nmap"
      "operator-sdk"
      "grpcurl"
      "k6"
      "rclone"
      "pnpm"
      "openjdk@11"
      "openjdk@17"
      "openjdk@21"
      "openjdk@25"
      "openjdk"
      "jenv"
      "docker-credential-helper"
      "libpq"
      "yarn"
      "watch"
      "gitlab-ci-local"
      "gradle"
      "ncurses"
      "opentofu"
      "kubeseal"
      "maven"
      "rbenv"
      "gh"
      "wget"
      "linkerd"
      "glab"
      "cliproxyapi"
      "mole"
      "rustup"
    ];
    masApps = {
      #      Amphetamine = 937984704;
      #      Tailscale = 1475387142;
      #      LocalSend = 1661733229;
      #      WhatsApp = 310633997;
      #      Telegram = 747648890;
    };
    casks = [
      "the-unarchiver"
      "alacritty"
      "freelens"
      "font-meslo-lg-nerd-font"
      "font-monaspice-nerd-font"
      "font-noto-sans-symbols-2"
      "corretto@8"
      "ngrok"
      "maccy"
      "xykong/tap/flux-markdown"
      "t3-code"
      "macpacker"
      "sublime-text"
    ];
    onActivation = {
      # Removing a declaration must not erase an existing app or its data.
      cleanup = "none";
      upgrade = true;
      autoUpdate = true;
    };
  };
}
