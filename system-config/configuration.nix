# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running 'nixos-help').

{ config, pkgs, hostname, username, ... }:

{
  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  networking.hostName = hostname; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "America/New_York";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  # Enable the X11 windowing system.
  # You can disable this if you're only using the Wayland session.
  services.xserver.enable = true;

  # Enable the KDE Plasma Desktop Environment.
  services.displayManager = {
    sddm.enable = true;
    autoLogin = {
      enable = true;
      user = username;
    };
  };
  services.desktopManager.plasma6.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Networking
  # services = {
  #   nfs.server.enable = true;
  #   samba = {
  #     enable = true;
  #     extraConfig = ''
  #       workgroup = WORKGROUP
  #       server string = deltaguppy-samba
  #       map to guest = Bad User
  #     '';
  #     shares = {
  #       public = {
  #         path = "/home/public";
  #         browseable = "yes";
  #         "writable" = "yes";
  #         "guest ok" = "yes";
  #         "public" = "yes";
  #         "force user" = "share";
  #       };
  #     };
  #   };
  # };

  # Enable sound with pipewire.
  security.rtkit.enable = true;
  services = {
    pulseaudio.enable = false;
    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      # If you want to use JACK applications, uncomment this
      #jack.enable = true;

      # use the example session manager (no others are packaged yet so this is enabled by default,
      # no need to redefine it in your config for now)
      #media-session.enable = true;
    };
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Define a user account. Don't forget to set a password with 'passwd'.
  users.users.${username} = {
    isNormalUser = true;
    description = username;
    extraGroups = [ "networkmanager" "wheel" "render" "video" "uinput" ];
    shell = pkgs.fish;  # Set fish as default shell
    packages = with pkgs; [
      kdePackages.kate
    #  thunderbird
    ];
  };

  # Install firefox.
  programs = {
    fish.enable = true;
    firefox.enable = true;
    mosh.enable = true;
    neovim.enable = true;
    yazi.enable = true;
  };
  services = {
    atuin.enable = true;
    tailscale.enable = true;
    flatpak.enable = true;
    mullvad-vpn.enable = true;
    clamav.updater.enable = true;
  };

  # Add Flathub repository for Flatpak
  systemd.services.flatpak-repo = {
    wantedBy = [ "multi-user.target" ];
    path = [ pkgs.flatpak ];
    script = ''
      flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
    '';
  };


  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # Nerd Font symbol glyphs (Yazi icons etc.) via fontconfig, so apps that
  # rely on system font fallback (e.g. Konsole) render them like Kitty does
  # (Kitty ships its own bundled copy, bypassing fontconfig entirely).
  fonts = {
    packages = with pkgs; [ nerd-fonts.symbols-only ];
    fontconfig.defaultFonts.monospace = [ "Hack" "Symbols Nerd Font Mono" ];
  };

  # Set default editor to helix
  environment.variables = {
    EDITOR = "hx";
    VISUAL = "hx";
  };

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
  #  vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    axel
    btop
    caffeine-ng
    clamav
    claude-code
    duf
    fastfetch
    fd
    gh
    git
    gparted
    helix
    kitty
    kdePackages.partitionmanager
    micro
    mpv
    mullvad-vpn
    nnn
    pcloud
    ranger
    ripgrep
    tmux
    wget
    zellij

  ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # Password auth disabled (brute-forceable); use SSH keys or Tailscale SSH for
  # remote access. Local console + Plasma desktop remain available as recovery.
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
    };
  };

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It's perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "24.11"; # Did you read the comment?

}
