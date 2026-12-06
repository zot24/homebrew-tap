class Simon < Formula
  desc "System monitor that groups processes into apps and tracks AI agent usage"
  homepage "https://github.com/zot24/simon"
  url "https://github.com/zot24/simon/archive/refs/tags/v0.2.0.tar.gz"
  sha256 "434daab08757d6216fa0cdd1e91c8f356cba80b4c51727a9fd047e4799e2614b"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/zot24/simon.git", branch: "main"

  depends_on "rust" => :build

  def install
    # Workspace (virtual manifest): install each binary crate. `simon` embeds
    # the engine and runs daemon-free; `simond` (shared daemon) and `simon-mcp`
    # (MCP server) are optional companions.
    %w[simon-cli simon-daemon simon-mcp].each do |crate|
      system "cargo", "install", *std_cargo_args(path: "crates/#{crate}")
    end
  end

  test do
    assert_match "simon #{version}", shell_output("#{bin}/simon --version")
    assert_match "simond #{version}", shell_output("#{bin}/simond --version")
    assert_path_exists bin/"simon-mcp"
  end
end
