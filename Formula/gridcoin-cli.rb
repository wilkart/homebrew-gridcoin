class GridcoinCli < Formula
  desc "Gridcoin Research CLI for macOS"
  homepage "https://gridcoin.us/"

  stable do
    url "https://github.com/gridcoin-community/Gridcoin-Research/archive/refs/tags/5.5.3.0.tar.gz"
    sha256 "e1fc18fdb3adff7862a0fe9836f52467e7d0ffa298b50058e1b15d2d50b300e8"
    patch <<-EOS
      diff --git a/src/clientversion.cpp b/src/clientversion.cpp
      index c0729302d..8735ebfe1 100644
      --- a/src/clientversion.cpp
      +++ b/src/clientversion.cpp
      @@ -13,7 +13,7 @@
        * for both gridcoinresearchd and gridcoinresearch-qt, to make it harder for attackers to
        * target servers or GUI users specifically.
        */
      -const std::string CLIENT_NAME("Halford");
      +const std::string CLIENT_NAME("Natasha");
    EOS
  end

  revision 1

  bottle do
    root_url "https://link.storjshare.io/raw/jupustiwoehjm3ykmvynoa4uq6la/bottles"
    sha256 cellar: :any, arm64_tahoe: "073a2b0b94db226ef4bc0f4f876110579256ed3f77ffd0a021ba76e77063b26a"
    sha256 cellar: :any, arm64_golden_gate: "d06f29ed3af1c5a2205eb50f00a3aa57469d10230e1743373358e21dce091ee9"
  end

  depends_on "boost"
  depends_on "openssl@3"
  depends_on "miniupnpc"
  depends_on "libzip"
  depends_on "icu4c@79"
  depends_on "pkg-config" => :build
  depends_on "libtool" => :build
  depends_on "cmake" => :build

  def install
    cmake_args = %w[
      -DCMAKE_PREFIX_PATH=#{Formula["icu4c@79"].opt_prefix}
      -DENABLE_GUI=off
      -DENABLE_TESTS=off
      -DCMAKE_BUILD_TYPE=Release
      -DENABLE_PIE=on
      -DENABLE_UPNP=on
      -DDEFAULT_UPNP=on
      -DOPENSSL_ROOT_DIR=#{Formula["openssl@3"].opt_prefix}
    ]

    system "grep", "CLIENT_NAME", "src/clientversion.cpp"
    system "cmake", "-B", "build", *std_cmake_args, *cmake_args
    system "cmake", "--build", "build", "--clean-first", "--parallel", ENV.make_jobs
    system "strip", "build/bin/gridcoinresearchd"
    bin.install "build/bin/gridcoinresearchd"
    man1.install ["doc/gridcoinresearchd.1"]
  end

  def caveats
    <<~EOS
      Gridcoin is a peer-to-peer cryptocurrency that rewards users for contributing to BOINC distributed computing projects.
      See also:
      - man 1 gridcoinresearchd
      - gridcoinresearchd --help
      - gridcoinresearchd help
    EOS
  end

  service do
    run [opt_bin/"gridcoinresearchd", "--daemon=0", "--synctime=1", "--disableupdatecheck=1"]
    keep_alive true
    require_root false
  end

  test do
    system "false"
  end
end
