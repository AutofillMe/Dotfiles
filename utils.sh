#!/usr/bin/env bash

#----------------------------------------------------------
# Stores functions used in install.sh
#----------------------------------------------------------

utils_version() {
    echo "utils.sh version 3.0"
}

checkpoint() {
    local answer
    while true; do
        printf "%s [y/n]: " "$1"
        read -r answer || return 1
        case $answer in
        [Yy]*) return 0 ;;
        [Nn]*) exit 1 ;;
        *) echo "Please answer Y/y for Yes or N/n for No" >&2 ;;
        esac
    done
}

TASKS=(
    copr_install
    install_packages
    nerd_font_install
    font_check
    logout_delay
    neovim_prep
    tealdeer_update
    run_stow
    cleanup
    post_install
)

ALL_TASKS=(
    copr_install
    install_packages
    nerd_font_install
    font_check
    logout_delay
    neovim_prep
    tealdeer_update
    run_stow
    cleanup
)

copr_install() {
    echo "Adding needed COPR repos..."
    # Add needed COPRs
    sudo dnf copr enable lihaohong/yazi -y
    sudo dnf copr enable scottames/ghostty -y
    echo "Done."
}

install_packages() {
    echo "Installing Packages..."

    # Install cli tools and packages via dnf
    dnfInstall=(
        fzf
        bat
        trash-cli
        ripgrep
        zoxide
        neovim
        du-dust
        zsh
        stow
        lsd
        node
        ghostty
        yazi
        mpv
        flameshot
        lolcat
        figlet
        git-delta
        fd-find
        tokei
        vlc
        python3.15
        python3-pip
        sddm
        sddm-kcm
        sddm-wayland-plasma
        fastfetch
    )

    sudo dnf install -y "${dnfInstall[@]}"

    # Install cli tools and packages via cargo
    export XDG_DATA_HOME="$HOME"/.local/share
    export RUSTUP_HOME="$XDG_DATA_HOME"/rustup
    export CARGO_HOME="$XDG_DATA_HOME"/cargo
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs -sSf | sh -s -- -y
    source "$CARGO_HOME"/env
    cargoInstall=(
        tree-sitter-cli
        dysk
        tealdeer
    )

    cargo install --locked "${cargoInstall[@]}"

    # Install glow
    if [[ $(uname -m) == "arm64" || $(uname -m) == "aarch64" ]]; then
        sudo dnf install $(curl -s https://api.github.com/repos/charmbracelet/glow/releases/latest | rg -oP '"browser_download_url": "\K[^"]*aarch64\.rpm') -y
    else
        sudo dnf install $(curl -s https://api.github.com/repos/charmbracelet/glow/releases/latest | rg -oP '"browser_download_url": "\K[^"]*x86_64\.rpm') -y
    fi

    echo "Done."
}

nerd_font_install() {
    echo "Installing Nerd Font..."
    # Install Nerdfont
    myFont="FiraCode"
    curl -fL --retry 3 https://github.com/ryanoasis/nerd-fonts/releases/latest/download/"$myFont".zip -o "$HOME"/Downloads/font.zip
    echo "Unzipping file..."
    unzip -q "$HOME"/Downloads/font.zip -d "$HOME"/Downloads/font/
    sudo mkdir -p /usr/share/fonts/nerd-font/
    sudo mv "$HOME"/Downloads/font/*.ttf /usr/share/fonts/nerd-font/

    # Set Ghostty font to selected NF
    sed -i "s/^font-family.*/font-family = $myFont Nerd Font/" "$HOME"/.dotfiles/.config/ghostty/config

    # Cleanup
    rm -vf "$HOME"/Downloads/font.zip
    rm -rvf "$HOME"/Downloads/font/
    echo "Done."
}

font_check() {
    echo "Performing Font Update and Check..."
    # Refresh Font Cache
    fc-cache -f

    # Count the times "NerdFont" appears (should be >4)
    local count=0
    if command -v rg &>/dev/null; then
        count=$(fc-list | rg -c "NerdFont")
    else
        count=$(fc-list | grep -c "NerdFont")
    fi

    # Check if the font installed
    if ((count > 4)); then
        echo "OK: Found $count NerdFont entries."
    else
        echo "ERROR: Expected >4 NerdFont entries, found $count." >&2
        return 1
    fi

    echo # Added to add newline for log file clarity
    echo "Done."
}

logout_delay() {
    echo "Setting Logout Delay..."
    # Change logout timer from 30 seconds to 5 seconds
    sudo sed -i.bak 's/property real timeout: *[0-9]\+/property real timeout: 5/' /usr/share/plasma/shells/org.kde.plasma.desktop/contents/logout/Logout.qml

    # Make sure the file is as expected
    if ! grep -q "property real timeout: 5" /usr/share/plasma/shells/org.kde.plasma.desktop/contents/logout/Logout.qml; then
        echo "Warning: logout delay change may not have applied."
    fi

    echo "Done."
}

neovim_prep() {
    echo "Prepping Neovim install..."
    # NVChad Starter Install
    mkdir -p ~/.config/nvim/
    echo "Done."
}

tealdeer_update() {
    echo "Running tealdeer init..."

    # Quick tealdeer update
    tldr --update
    echo "Done."
}

run_stow() {
    echo # Added to add newline for log file clarity
    echo "Stowing..."

    # Clone my dotfiles
    cd "$HOME"/.dotfiles
    stow .
    cd "$HOME"
    echo "Done."
}

cleanup() {
    echo "Running final cleanup..."

    # Install flatpaks to replace removed packages
    flatpak install app.zen_browser.zen -y
    flatpak install io.missioncenter.MissionCenter -y

    # Select new defaults
    kcmshell6 componentchooser

    # Change shell
    chsh -s /usr/bin/zsh

    # Disable bouncing KDE cursor
    echo -e '\n[BusyCursorSettings]\nBouncing=false\n\n[FeedbackStyle]\nBusyCursor=false' >>~/.config/klaunchrc

    # Disable mouse shake
    echo -e '\n[Plugins]\nshakecursorEnabled=false\n' >>~/.config/kwinrc

    # Change plasma to sddm
    sudo systemctl disable plasmalogin.service
    sudo systemctl enable --force sddm.service

    # Enable Numlock by default
    echo -e '\n[Keyboard]\nNumLock=0\n' >>~/.config/kcminputrc
    sudo mkdir -p /var/lib/sddm/.config
    echo -e '[Keyboard]\nNumlock=0' | sudo tee /var/lib/sddm/.config/kcminputrc >/dev/null
    sudo chown -R sddm:sddm /var/lib/sddm/.config

    # Schedule post_install to run upon reboot
    echo "source $(realpath ${BASH_SOURCE[0]}); post_install" >> ~/.zshrc

    # Exit and reboot
    echo "Rebooting in 3 seconds..."
    echo "3..."
    sleep 1
    echo "2..."
    sleep 1
    echo "1..."
    sleep 1
    echo "Rebooting..."
    sleep 1
    reboot
}

post_install() {
    echo "Running post install stuff..."

    # Remove bash files
    rm ${HOME}/.bash*

    # Remove zcompdump (dont worry it will get remade under the correct XDG directory)
    if [[ -f "$HOME"/.zcompdump ]]; then
        rm "$HOME"/.zcompdump
    fi

    # Goodbye stuff I dont want
    dnfRemove=(
        neochat
        kate
        spectacle
        plasma-systemmonitor
        kwrite
        kmines
        kmahjongg
        kmail
        konsole
        firefox
        kpat
    )

    sudo dnf remove -y "${dnfRemove[@]}"

    # Remove useless configs
    rm ~/.config/konsolerc

    # Clear the autorun post_install
    sed -i '/post_install/d' ~/.zshrc

    exit 3
}
