require "json"

class ArmortextCli < Formula
  desc "ArmorText command-line client and MCP server (the armortext command)"
  homepage "https://armortext.com/"
  url "https://downloads.armortext.co/cli/0.16.2/armortext-client-cli-0.16.2.tgz"
  sha256 "abe8f214f8e956e7fe5198b1ad7bab5ff8b8e3b71216f6842960440e8ea8d83d"
  license :cannot_represent

  depends_on "node"

  # armortext-core's program for this machine, which `armortext backend start --rust` runs.
  on_macos do
    on_arm do
      resource "core-program" do
        url "https://downloads.armortext.co/cli/0.16.2/armortext-client-cli-darwin-arm64-0.16.2.tgz"
        sha256 "ae89d62d3c050feecfa6f7b7f08aef76dbe0954e7555aca73fd1cc11de4cdaf1"
      end
    end
    on_intel do
      resource "core-program" do
        url "https://downloads.armortext.co/cli/0.16.2/armortext-client-cli-darwin-x64-0.16.2.tgz"
        sha256 "c8672581880395c03eb096007bc0e324abe00605196f2b33d87d4e2f2d315448"
      end
    end
  end
  on_linux do
    on_arm do
      resource "core-program" do
        url "https://downloads.armortext.co/cli/0.16.2/armortext-client-cli-linux-arm64-0.16.2.tgz"
        sha256 "100ba5fc5a467614023ec5d4f38a5e30c67dd3e9bf77fc573dbf07194b6ce7a3"
      end
    end
    on_intel do
      resource "core-program" do
        url "https://downloads.armortext.co/cli/0.16.2/armortext-client-cli-linux-x64-0.16.2.tgz"
        sha256 "aad4e3f7a0e88e36ea23aea3a73ba107d717cb9479dabc5a32d7d6b29481bb57"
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
