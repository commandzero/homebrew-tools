cask "pxvt" do
  version "0.1.0-beta5"
  sha256 "7b2486ecad4f846a425ee40a5b61f6727d9f2151e30e1efcf1f8a4b9d1a7c0c7"

  url "https://commandzero.com/pxvt/pxvt-#{version}-macos-arm64.dmg"
  name "pxvt"
  desc "GPU-accelerated terminal emulator with pixel-perfect bitmap fonts"
  homepage "https://commandzero.com/pxvt/"

  livecheck do
    url :homepage
    regex(/href=.*?pxvt[._-]v?(\d+(?:\.\d+)+(?:-beta\d+)?)-macos-arm64\.dmg/i)
  end

  depends_on arch: :arm64
  depends_on :macos

  app "pxvt.app"
end
