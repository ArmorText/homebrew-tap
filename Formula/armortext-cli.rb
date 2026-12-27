require "json"

class ArmortextCli < Formula
  desc "ArmorText command-line client and MCP server (the armortext command)"
  homepage "https://armortext.com/"
  url "https://downloads.armortext.co/cli/0.15.5/armortext-client-cli-0.15.5.tgz"
  sha256 "edc8caef2b7a6acb31792d6cb67923cb7caaba301a9eb9748990e44308bfcd57"
  license :cannot_represent

  depends_on "node"

  # armortext-core's program for this machine, which `armortext backend start --rust` runs.
  on_macos do
    on_arm do
      resource "core-program" do
        url "https://downloads.armortext.co/cli/0.15.5/armortext-client-cli-darwin-arm64-0.15.5.tgz"
        sha256 "e39c5a44687376869894b4693440d9ca554d212148d0454401cbb2140e6bbae6"
      end
    end
    on_intel do
      resource "core-program" do
        url "https://downloads.armortext.co/cli/0.15.5/armortext-client-cli-darwin-x64-0.15.5.tgz"
        sha256 "23c5e96d776543648e18e81a4c47947e54b9b0cd1bb3a90dd3aefa2351bbc9d5"
      end
    end
  end
  on_linux do
    on_arm do
      resource "core-program" do
        url "https://downloads.armortext.co/cli/0.15.5/armortext-client-cli-linux-arm64-0.15.5.tgz"
        sha256 "d5c19694d765f8870a42f884673fef9c99f2290638fde233b43b9c993d660579"
      end
    end
    on_intel do
      resource "core-program" do
        url "https://downloads.armortext.co/cli/0.15.5/armortext-client-cli-linux-x64-0.15.5.tgz"
        sha256 "091a6ee963841ef01d108fb41c81d70f12b84f856f2f49c118293fbe86ab6e69"
      end
    end
  end

  def install
    # The platform packages are ours and aren't on the public npm registry, so npm must not
    # ask for them there: they leave the list, and the resource brings the one this machine needs.
    package = JSON.parse(File.read("package.json"))
    package["optionalDependencies"].reject! { |name, _| name.start_with?("@armortext/") }
    File.write("package.json", JSON.pretty_generate(package))

    # graphql and the two native engines (better-sqlite3-multiple-ciphers, @napi-rs/keyring)
    # come from the public npm registry. Both engines ship prebuilt binaries in their
    # packages, so nothing compiles even with --ignore-scripts.
    system "npm", "install", *std_npm_args
    os = OS.mac? ? "darwin" : "linux"
    cpu = Hardware::CPU.arm? ? "arm64" : "x64"
    modules = libexec/"lib/node_modules/@armortext/client-cli/node_modules/@armortext"
    (modules/"client-cli-#{os}-#{cpu}").install resource("core-program")
    bin.install_symlink libexec.glob("bin/*")
  end

  def caveats
    <<~EOS
      The same CLI is on our Nexus npm as @armortext/client-cli (Yarn install: see
      plans/client_cli_publishing.md in armortext-docs).
      Each data folder needs its own backend:
        armortext backend start --node --backend store --engine sqlcipher --profile <folder>
      A client and a backend must come from the same contract version: 0.15 doesn't talk to a
      backend that an older one started. Stop the backend before you upgrade, and start it again after.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/armortext --version")
    (testpath/"profile").mkpath
    assert_match "\"running\": false",
      shell_output("#{bin}/armortext backend status --profile #{testpath}/profile")
  end
end
