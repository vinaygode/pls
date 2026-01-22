class Pls < Formula
  desc "Natural language to shell command translator"
  homepage "https://github.com/vinaygode/pls"
  url "https://github.com/vinaygode/pls/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "REPLACE_WITH_ACTUAL_SHA256"
  license "MIT"
  head "https://github.com/vinaygode/pls.git", branch: "main"

  depends_on "rust" => :build

  def install
    system "cargo", "install", *std_cargo_args
  end

  def caveats
    <<~EOS
      To use pls, you need to:

      1. Get a free Groq API key at: https://console.groq.com/keys

      2. Add shell integration to your shell config:

      For Zsh (~/.zshrc):
        export GROQ_API_KEY="your_key_here"

        pls() {
            local cmd
            cmd=$(command pls "$@" 2>/dev/null)
            if [[ -n "$cmd" ]]; then
                print -z "$cmd"
            fi
        }

      For Bash (~/.bashrc):
        export GROQ_API_KEY="your_key_here"

        pls() {
            local cmd
            cmd=$(command pls "$@" 2>/dev/null)
            if [[ -n "$cmd" ]]; then
                history -s "$cmd"
                echo -e "\\033[32m$cmd\\033[0m"
                echo -e "\\033[90m(Press ↑ to load into command line)\\033[0m" >&2
            fi
        }

      3. Reload your shell: source ~/.zshrc (or ~/.bashrc)

      4. Try it: pls list all files
    EOS
  end

  test do
    # Test that the binary runs (will fail without API key, but proves it's installed)
    assert_match "pls", shell_output("#{bin}/pls --help")
  end
end
