link-nvim:
	./scripts/link-nvim.sh

link-zsh:
	./scripts/link-zsh.sh

link-hypr:
	mv ~/.config/hypr ~/.config/hypr-backup
	ln -s "$(shell pwd)/hypr" ~/.config/hypr

link-sesh:
	@if [ -e ~/.config/sesh ] && [ ! -L ~/.config/sesh ]; then \
		echo "~/.config/sesh exists, moving to ~/.config/sesh-backup"; \
		mv ~/.config/sesh ~/.config/sesh-backup; \
	fi
	ln -sfn "$(shell pwd)/sesh" ~/.config/sesh

backup-kitty:
	mv ~/.config/kitty ~/.config/kitty-backup

link-kitty: backup-kitty
	ln -s "$(shell pwd)/kitty" ~/.config/kitty

ovpn-install:
	yay -S --noconfirm openvpn
	yay -S --noconfirm networkmanager-openvpn

neovim-install:
	curl -LO https://github.com/neovim/neovim/releases/latest/download/nvim-linux64.tar.gz
	sudo rm -rf /opt/nvim
	sudo tar -C /opt -xzf nvim-linux64.tar.gz
	rm nvim-linux64.tar.gz

waybar-install:
	./scripts/waybar.sh

hyprpaper-install:
	./scripts/hyprpaper.sh

tmux-install:
	./scripts/tmux-install.sh

tmux-link-theme:
	ln -s "$(shell pwd)/tmux/catppuccin_hbom.tmuxtheme" ~/.tmux/plugins/tmux/themes/catppuccin_hbom.tmuxtheme

# CLI-утилиты, которые использует .zshrc / .tmux.conf (macOS)
brew-tools:
	brew install fzf fd eza bat zoxide direnv

lazygit:
	sudo pacman -S lazygit

chrome:
	yay -S google-chrome

unzip:
	yay -S unzip

jb-font: unzip
	wget https://github.com/ryanoasis/nerd-fonts/releases/download/v3.2.1/JetBrainsMono.zip
	unzip JetBrainsMono.zip -d ~/.fonts
	fc-cache -f -v

zsh:
	yay -S zsh

npm:
	yay -S npm
	sudo chown -R $(shell whoami): /usr/lib/node_modules

typewritten:
	git clone https://github.com/reobin/typewritten.git ~/.oh-my-zsh/custom/themes/typewritten

zoxide:
	curl -sSfL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | sh

brew:
	/bin/bash -c "$(shell curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

omz:
	sh -c "$(shell curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"

omz-plugins:
	git clone https://github.com/zsh-users/zsh-autosuggestions ~/.oh-my-zsh/custom/plugins/zsh-autosuggestions
	git clone https://github.com/zsh-users/zsh-completions ~/.oh-my-zsh/custom/plugins/zsh-completions
	ln -s "$(shell pwd)/oh-my-zsh/hbom-custom" ~/.oh-my-zsh/custom/plugins/hbom-custom
	curl -sSL https://storage.yandexcloud.net/yandexcloud-yc/install.sh | bash
	git clone https://github.com/jimeh/tmuxifier.git ~/.tmuxifier

docker-delete:
	yay -R --noconfirm docker containerd runc docker-compose

docker-install:
	yay -Sy --noconfirm docker docker-compose docker-buildx
	sudo systemctl enable docker
	sudo systemctl start docker

docker-group:
	sudo groupadd docker | true
	sudo usermod -aG docker ${USER}
	newgrp docker

psql-install:
	yay -S postgresql-client
