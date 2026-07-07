{
  description = "MacBook nix-darwin configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = inputs@{ self, nix-darwin, nixpkgs, home-manager }:
  {
    darwinConfigurations."gardner" = nix-darwin.lib.darwinSystem {
      modules = [
        home-manager.darwinModules.home-manager
        ({ pkgs, lib, ... }: {

          system.primaryUser = "mmarchesi";

          # ----------------------------------------------------------------
          # NIX
          # ----------------------------------------------------------------

          nix.enable = false;
          #nix.package = pkgs.nix;
          #nix.settings.experimental-features = [ "nix-command" "flakes" ];
          #nix.settings.max-jobs = 4;
          #nix.settings.cores = 4;
          #nix.gc = {
            #automatic = true;
            #interval = { Weekday = 0; Hour = 0; Minute = 0; };
            #options = "--delete-older-than 30d";
          #};

          # ----------------------------------------------------------------
          # SYSTEM PACKAGES
          # ----------------------------------------------------------------

          environment.systemPackages = with pkgs; [
            aws-cdk-cli
            clang
            llvmPackages.libclang
            aerospace
            anki-bin
            awslogs
            btop
            dbeaver-bin
            devenv
            eza
            fastfetch
            fzf
            git
            go-task
            hidden-bar
            htop
            jankyborders
            obsidian
            pnpm
            pyenv
            raycast
            restic
            starship
            python312
            tree
            uv
            vim
            yazi
            zoxide
          ];

          nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [
            "obsidian"
            "raycast"
          ];

          nixpkgs.hostPlatform = lib.mkDefault "aarch64-darwin";

          # ----------------------------------------------------------------
          # HOMEBREW
          # ----------------------------------------------------------------

          homebrew.enable = true;
          homebrew.onActivation = {
            autoUpdate = true;
            upgrade = true;
          };

          # homebrew TBD: cannot yet disinstall apps through this configuration, only install

          homebrew.casks = [
            "alacritty"
            "bitwarden"
            "calibre"
            "contraste"
            "github"
            "docker-desktop"
            "google-chrome"
            "inkscape"
            "slack"
            "stats"
            "loom"
            "warp"
            "visual-studio-code"
            "mongodb-compass"
            "session-manager-plugin"
          ];

          homebrew.brews = [
            "imagemagick"
            "pyenv-virtualenv"
            "zsh-autosuggestions"
            "node"
            "awscli"
            "rtk"
          ];

          # ----------------------------------------------------------------
          # MACOS DEFAULTS
          # ----------------------------------------------------------------

          system.defaults = {
            dock.autohide = true;
            dock.orientation = "left";
            dock.minimize-to-application = true;
            dock.autohide-time-modifier = 0.0;

            finder.AppleShowAllExtensions = true;
            finder.ShowPathbar = true;
            finder.ShowStatusBar = true;
            finder._FXSortFoldersFirst = true;
            finder.FXDefaultSearchScope = "SCcf";
            finder.FXPreferredViewStyle = "clmv";

            screencapture.location = "~/Pictures/screenshots";
            screencapture.type = "jpg";
            screensaver.askForPasswordDelay = 10;

            # Fixed login window text
            loginwindow.LoginwindowText = "Hi, I'm XXXX! \nIf you find this MacBook please contact me at XXXX@gmail.com";

            SoftwareUpdate.AutomaticallyInstallMacOSUpdates = true;
            NSGlobalDomain.AppleICUForce24HourTime = true;
            NSGlobalDomain.AppleInterfaceStyle = "Dark";
            NSGlobalDomain.AppleMeasurementUnits = "Centimeters";

            dock.persistent-apps = [
              "${pkgs.anki-bin}/Applications/Anki.app"
              "/Applications/Google Chrome.app"
              "/Applications/Visual Studio Code.app"
              "/Applications/Bitwarden.app"
              "${pkgs.obsidian}/Applications/Obsidian.app"
              "/Applications/Alacritty.app"
            ];
          };

          # ----------------------------------------------------------------
          # SYSTEM
          # ----------------------------------------------------------------

          programs.zsh.enable = true;
          security.pam.services.sudo_local.touchIdAuth = true;
          system.keyboard.enableKeyMapping = true;
          system.keyboard.remapCapsLockToControl = true;
          system.configurationRevision = inputs.self.rev or inputs.self.dirtyRev or null;
          system.stateVersion = 5;

          home-manager.backupFileExtension = "backup";
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;

          # ----------------------------------------------------------------
          # USER
          # ----------------------------------------------------------------

          users.users.mmarchesi = {
            name = "mmarchesi";
            home = "/Users/mmarchesi";
            isHidden = false;
            shell = pkgs.zsh;
          };

          home-manager.users.mmarchesi = { pkgs, ... }: {
            home.stateVersion = "24.05";

            home.file.".zshrc".source = ./zshrc;
            home.file.".config/starship.toml".source = ./starship.toml;
            home.file.".config/aerospace/aerospace.toml".source = ./aerospace.toml;

            programs.direnv = {
              enable = true;
              nix-direnv.enable = true;
            };
          };

        })
      ];
      specialArgs = { inherit inputs; };
    };
  };
}
