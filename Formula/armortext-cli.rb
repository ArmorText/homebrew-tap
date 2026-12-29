require "json"

class ArmortextCli < Formula
  desc "ArmorText command-line client and MCP server (the armortext command)"
  homepage "https://armortext.com/"
  url "https://downloads.armortext.co/cli/0.15.11/armortext-client-cli-0.15.11.tgz"
  sha256 "27c500274a4cf9b698ee05dfcb5e64b286469b72afb663e44f79dbb14b357eed"
  license :cannot_represent

  depends_on "node"

  # armortext-core's program for this machine, which `armortext backend start --rust` runs.
  on_macos do
    on_arm do
      resource "core-program" do
        url "https://downloads.armortext.co/cli/0.15.11/armortext-client-cli-darwin-arm64-0.15.11.tgz"
        sha256 "8a0cd067c7f38e7d660967bd4bd6d132c101f82a778a23c9b6520d020b8236e8"
      end
    end
    on_intel do
      resource "core-program" do
        url "https://downloads.armortext.co/cli/0.15.11/armortext-client-cli-darwin-x64-0.15.11.tgz"
        sha256 "e4cce69441521461369daef552b3552688c275b7e5baa046f83651e63238c1b1"
      end
    end
  end
  on_linux do
    on_arm do
      resource "core-program" do
        url "https://downloads.armortext.co/cli/0.15.11/armortext-client-cli-linux-arm64-0.15.11.tgz"
        sha256 "3395ac2d5ee7ca8d810af677322595a470a011b23fca8f50cd9e58736a659347"
      end
    end
    on_intel do
      resource "core-program" do
        url "https://downloads.armortext.co/cli/0.15.11/armortext-client-cli-linux-x64-0.15.11.tgz"
        sha256 "03f42196a4efbe6ef5801b4c2b3269bbb3e3c08d8a805171370053dbe4ba86a4"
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
