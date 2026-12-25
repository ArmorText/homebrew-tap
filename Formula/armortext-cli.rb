require "json"

class ArmortextCli < Formula
  desc "ArmorText command-line client and MCP server (the armortext command)"
  homepage "https://armortext.com/"
  url "https://cdn.armortext.com/development/downloads/cli/0.14.2/armortext-client-cli-0.14.2.tgz"
  sha256 "e31ddb60c17a917681bea36a49da3d136974d440bc0b1e870f88d4e1014366f7"
  license :cannot_represent

  depends_on "node"

  # armortext-core's program for this machine, which `armortext backend start --rust` runs.
  on_macos do
    on_arm do
      resource "core-program" do
        url "https://cdn.armortext.com/development/downloads/cli/0.14.2/armortext-client-cli-darwin-arm64-0.14.2.tgz"
        sha256 "151b3da87960769c65c894c1db59d1d14e720e8057a6d42c25c4373cd4ec07cf"
      end
    end
    on_intel do
      resource "core-program" do
        url "https://cdn.armortext.com/development/downloads/cli/0.14.2/armortext-client-cli-darwin-x64-0.14.2.tgz"
        sha256 "bd85fd6f8f560bb5a71b90c82140c0ddf241219c1b85f64e9707edea9eaf1260"
      end
    end
  end
  on_linux do
    on_arm do
      resource "core-program" do
        url "https://cdn.armortext.com/development/downloads/cli/0.14.2/armortext-client-cli-linux-arm64-0.14.2.tgz"
        sha256 "ed695b0f278e96f1cab529d9662f4aa35bf0c7d6b1dcc78c3840288c775a4dbf"
      end
    end
    on_intel do
      resource "core-program" do
        url "https://cdn.armortext.com/development/downloads/cli/0.14.2/armortext-client-cli-linux-x64-0.14.2.tgz"
        sha256 "5d0dcb700ad598d39c8e1467781ea44c15e881064bc0abec5b52371d7e3a87a8"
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
      A client and a backend must come from the same contract version: 0.14 doesn't talk to a
      backend that 0.9 started. Stop the backend before you upgrade, and start it again after.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/armortext --version")
    (testpath/"profile").mkpath
    assert_match "\"running\": false",
      shell_output("#{bin}/armortext backend status --profile #{testpath}/profile")
  end
end
