class ArmortextCli < Formula
  desc "ArmorText command-line client and MCP server (the armortext command)"
  homepage "https://armortext.com/"
  url "https://cdn.armortext.com/development/downloads/cli/0.3.0/armortext-client-cli-0.3.0.tgz"
  sha256 "49f02a826c67d927fb7f2f607f847073c8d58a3999246f7de9bf57befdc9e980"
  license :cannot_represent

  depends_on "node"

  def install
    # graphql and the two native engines (better-sqlite3-multiple-ciphers, @napi-rs/keyring)
    # come from the public npm registry. Both engines ship prebuilt binaries in their
    # packages, so nothing compiles even with --ignore-scripts.
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  def caveats
    <<~EOS
      The same CLI is on our Nexus npm as @armortext/client-cli (Yarn install: see
      plans/client_cli_publishing.md in armortext-docs).
      Each data folder needs its own backend:
        armortext backend start --node --backend store --engine sqlcipher --profile <folder>
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/armortext --version")
    (testpath/"profile").mkpath
    assert_match "\"running\": false",
      shell_output("#{bin}/armortext backend status --profile #{testpath}/profile")
  end
end
