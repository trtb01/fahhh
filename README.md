# fahhh

![fahhhhhh!](https://i.giphy.com/cbwM0b7UutZxkYit1k.webp)

A fun, lazy-friendly wrapper for `feh -F -Z` — open images **fullscreen** (`-F`) and **auto-zoomed** (`-Z`) without having to type flags every time.

```sh
fahhh
```

## Why

Because im lazy, and also  bcuz hehehehehehehehe funnyyyyyyyy ahhhhhh

## Requirements

- [`feh`](https://feh.finalrewind.org/)

### Installing `feh`

**Linux**

```sh
# Debian / Ubuntu
sudo apt install feh

# Fedora
sudo dnf install feh

# Arch Linux
sudo pacman -S feh
```

**macOS** (requires [Homebrew](https://brew.sh/) and [XQuartz](https://www.xquartz.org/) for X11)

```sh
brew install --cask xquartz
brew install feh
```

> Log out and back in (or start XQuartz) after installing XQuartz so X11 windows can open.

## Installation (Linux & macOS)

Clone or download this repository, then run the installer:

```sh
git clone https://github.com/trtb01/fahhh.git
cd fahhh
./install.sh
```

By default:
- On **Linux**, `install.sh` installs to `~/.local/bin/fahhh` (no `sudo` required).
- On **macOS**, `install.sh` installs to `/opt/homebrew/bin` or `/usr/local/bin` if writable, otherwise `~/.local/bin/fahhh`.

### Installer Options

```sh
# Install system-wide into /usr/local/bin
sudo ./install.sh --system

# Install into a custom prefix (<prefix>/bin)
./install.sh --prefix "$HOME/.local"

# Install into a specific directory
./install.sh --dir /usr/local/bin

# Uninstall
./install.sh --uninstall
```

## Usage

Everything you pass to `fahhh` is forwarded straight to `feh -F -Z`:

```sh
# View all images in the current directory
fahhh

# View a single image
fahhh photo.png

# View matching images
fahhh *.jpg

# View images in a directory recursively
fahhh -r ~/Pictures

# Start a slideshow with a 3-second delay
fahhh -D 3 ~/Pictures

# Show help
fahhh --help
```

## Handy `feh` Controls

| Key | Action |
| --- | --- |
| `Space` / `Right` | Next image |
| `Backspace` / `Left` | Previous image |
| `f` | Toggle fullscreen |
| `z` | Toggle auto-zoom |
| `+` / `-` | Zoom in / out |
| `d` | Toggle filename display |
| `q` / `Esc` | Quit |

## License

[MIT](LICENSE)
