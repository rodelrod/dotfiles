{
  taps = [
    "d12frosted/emacs-plus"
  ];

  brews = [
    # macOS-specific CLI tools that need system integration
    "pngpaste"  # For doom-emacs - needs macOS clipboard access
    "ollama"
    "emacs-plus@30"  # Emacs with native-comp support via libgccjit.
    "gemini-cli"
    # Docker Engine runs inside Colima's Linux VM on macOS.
    "colima"
    "docker"
    "docker-compose"
    "docker-buildx"
  ];

  sharedCasks = [
    "bettercmdtab"
    "itsycal"
    "dbeaver-community"
    "drawio"
    "ghostty"
    "google-gemini"
    "grandperspective"
    "hammerspoon"
    "insomnia"
    "intellij-idea"
    "libreoffice"
    "meld"
    "obsidian"
    "raycast"
    "rex-app"
    "ukelele"
    "visual-studio-code"
    "xmind"

    # Fonts
    "font-jetbrains-mono-nerd-font"
    "font-source-code-pro"
    "font-source-sans-3"
    "font-symbols-only-nerd-font"
  ];

  personalCasks = [
    "codex"
    "discord"
    "google-chrome"
    "grok-build-app"
    "karabiner-elements"
    "linearmouse"
    "monitorcontrol"
    "portfolioperformance"
    "rectangle-pro"
  ];

  workCasks = [
    "copilot-cli"
    "kiro"
    "kiro-cli"
    "stats"
  ];
}
