# ~/.bun/bin is on PATH via ~/.config/environment.d/99z-path.conf
if [ -d $HOME/.bun ]; then
  export BUN_INSTALL="$HOME/.bun"
fi
