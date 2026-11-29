class Skillator < Formula
  desc "Terminal UI and CLI for managing agent skills across Git repositories"
  homepage "https://github.com/commandzero/skillator"
  url "https://github.com/commandzero/skillator/releases/download/v0.1.1/skillator-v0.1.1-aarch64-apple-darwin.tar.gz"
  sha256 "f2492ab2230b12af46616bd15a5cdf4f93a36b16e82fe68b16683270d583dc9a"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    depends_on macos: :sonoma
  end

  on_linux do
    on_arm do
      url "https://github.com/commandzero/skillator/releases/download/v0.1.1/skillator-v0.1.1-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "28bcd13fecf9991e6f7b097de7cde55c9e425d607fd2464b648b4164c9d478d6"
    end
    on_intel do
      url "https://github.com/commandzero/skillator/releases/download/v0.1.1/skillator-v0.1.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "9eb399d8bcf941b1c78649397623ed9ed124a715205be57064160d7a874df055"
    end
  end

  def install
    bin.install "skillator"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/skillator --version")
    assert_match "--hosts", shell_output("#{bin}/skillator library rsync --help")
    (testpath/"library/example/SKILL.md").write <<~EOS
      ---
      name: example
      description: Example skill for the Homebrew test
      ---
      Follow the example instructions.
    EOS
    system bin/"skillator", "library", "add", testpath/"library"
    assert_match "example", shell_output("#{bin}/skillator library list")
  end
end
