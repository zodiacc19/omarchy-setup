if status is-interactive

    ## Variáveis ##
    set -g fish_greeting
    set -g fish_prompt_pwd_dir_length 0

    ## Inicializações ##

    # Starship
    starship init fish | source

    # Zoxide
    zoxide init fish | source

    # Mise
    mise activate fish | source

    ## Aliases ##

    # Moonbit
    alias mo="sudo moonbit"

    # Clear
    alias cls="clear"

    # Zoxide
    alias cd="z"

    # Eza
    alias ls="eza --icons"
    alias ll="eza --icons -lh"
    alias la="eza --icons -a"
    alias lla="eza --icons -lah"
    alias lt="eza --icons --tree"

    # Instalar NVChad
    alias install-nvchad="rm -rf ~/.config/nvim && rm -rf ~/.local/state/nvim  && rm -rf ~/.local/share/nvim && git clone https://github.com/NvChad/starter ~/.config/nvim"

    # Instalar LazyVim
    alias install-lazyvim="omarchy-nvim-refresh"

    # Instalar AstroNvim
    alias install-astronvim="rm -rf ~/.config/nvim && rm -rf ~/.local/state/nvim  && rm -rf ~/.local/share/nvim && git clone https://github.com/AstroNvim/template ~/.config/nvim"

    # Instalar LunarVim
    alias install-lunarvim="rm -rf ~/.config/nvim && rm -rf ~/.local/state/nvim  && rm -rf ~/.local/share/nvim && git clone https://github.com/lunarvim/lunarvim ~/.config/nvim"

    # Metasploit
    alias msf="msfdb start && msfconsole"

    # Limpar histórico
    alias hc="history clear"

end
