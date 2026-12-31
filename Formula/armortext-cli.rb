require "json"

class ArmortextCli < Formula
  desc "ArmorText command-line client and MCP server (the armortext command)"
  homepage "https://armortext.com/"
  url "https://downloads.armortext.co/cli/0.16.0/armortext-client-cli-0.16.0.tgz"
  sha256 "d1439b826ed496eb32191722203e92c8fb70709c4e03b652da26f37c4befa7a5"
  license :cannot_represent

  depends_on "node"

  # armortext-core's program for this machine, which `armortext backend start --rust` runs.
  on_macos do
    on_arm do
      resource "core-program" do
        url "https://downloads.armortext.co/cli/0.16.0/armortext-client-cli-darwin-arm64-0.16.0.tgz"
        sha256 "449cadeb512ac418a2e7496ab76052b84e959b089e3743911e444ddcbd7ccf6f"
      end
    end
    on_intel do
      resource "core-program" do
        url "https://downloads.armortext.co/cli/0.16.0/armortext-client-cli-darwin-x64-0.16.0.tgz"
        sha256 "02261e5fba60ce1d1a2de12fc0d6036a8a7f83385e4f7445373b1185ceb71b4e"
      end
    end
  end
  on_linux do
    on_arm do
      resource "core-program" do
        url "https://downloads.armortext.co/cli/0.16.0/armortext-client-cli-linux-arm64-0.16.0.tgz"
        sha256 "fe55f694e9a4286f03c8d9312082b0b707afc058418a8fca70843693e9e3af42"
      end
    end
    on_intel do
      resource "core-program" do
        url "https://downloads.armortext.co/cli/0.16.0/armortext-client-cli-linux-x64-0.16.0.tgz"
        sha256 "715308bfc2ad6a2a1380bbf6d5695da99f8d3b9a6fdae592f13d86af60d7fed2"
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
