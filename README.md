# pls

A natural language to shell command translator. Type what you want, get the command ready to edit and run.

```
$ pls list all files including hidden ones
ls -la█                    <-- command loaded, ready to edit or run
```

## Features

- **Natural language input**: Just describe what you want to do
- **Edit before running**: Command is loaded into your terminal, ready to modify
- **Fast inference**: Uses Groq API (free, fast Llama 3.1)
- **Cross-platform**: Works on macOS, Linux, and Windows

## Installation

### 1. Get API Key

Get a free Groq API key at: https://console.groq.com/keys

### 2. Install the Binary

**Option A: Homebrew (recommended for macOS/Linux)**
```bash
brew tap vinaygode/pls
brew install pls
```

**Option B: Build from Source**
```bash
git clone https://github.com/vinaygode/pls.git
cd pls
cargo install --path .
```

### 3. Add Shell Integration

**Option A: Automatic Setup (recommended)**
```bash
./setup.sh
```
This will detect your shell and add the necessary configuration to your `.zshrc` or `.bashrc`.

**Option B: Manual Setup**

Add the following to your shell config file:

**For Zsh (`~/.zshrc`):**
```bash
export GROQ_API_KEY="your_key_here"

pls() {
    local cmd
    cmd=$(command pls "$@" 2>/dev/null)
    if [[ -n "$cmd" ]]; then
        print -z "$cmd"
    fi
}
```

**For Bash (`~/.bashrc`):**
```bash
export GROQ_API_KEY="your_key_here"

pls() {
    local cmd
    cmd=$(command pls "$@" 2>/dev/null)
    if [[ -n "$cmd" ]]; then
        # Add command to history and display it
        history -s "$cmd"
        echo -e "\033[32m$cmd\033[0m"
        echo -e "\033[90m(Press ↑ to load into command line, then Enter to run)\033[0m" >&2
    fi
}

# Optional: Bind Ctrl+G to translate the current line
_pls_readline() {
    local cmd
    cmd=$(command pls "$READLINE_LINE" 2>/dev/null)
    if [[ -n "$cmd" ]]; then
        READLINE_LINE="$cmd"
        READLINE_POINT=${#cmd}
    fi
}
bind -x '"\C-g": _pls_readline'
```

**For Fish (`~/.config/fish/config.fish`):**
```fish
set -x GROQ_API_KEY "your_key_here"

function pls
    set -l cmd (command pls $argv 2>/dev/null)
    if test -n "$cmd"
        commandline -r $cmd
    end
end
```

Then reload your shell:
```bash
source ~/.zshrc  # or ~/.bashrc
```

## Usage

Just describe what you want:

```bash
pls list all files
pls find python files larger than 1MB
pls show disk usage
pls compress the logs folder
pls find and delete node_modules folders
pls show git log for last week
pls count lines in all rust files
```

The command appears on your command line - press Enter to run, or edit first.

## How It Works

1. You type `pls <description>`
2. Groq API translates to a shell command
3. Shell function loads the command into your terminal's edit buffer
4. Press Enter to run, or modify first

## Configuration

### Environment Variables

- `GROQ_API_KEY` (required): Your Groq API key
- `PLS_MODEL` (optional): Override the default model (default: `llama-3.1-8b-instant`)

### Available Models

```bash
# Default (fast)
export PLS_MODEL=llama-3.1-8b-instant

# More capable
export PLS_MODEL=llama-3.1-70b-versatile
```

## Requirements

- Rust 1.70+ (for building)
- Groq API key (free at https://console.groq.com)

## License

MIT
