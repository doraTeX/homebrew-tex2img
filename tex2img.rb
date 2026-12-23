class Tex2img < Formula
  desc "Compile TeX file to various formats of image"
  homepage "https://tex2img.tech/"

  url "https://github.com/doraTeX/TeX2img/releases/download/v.4.0.3/tex2imgcMac4.0.3.zip"
  sha256 "08a862d17bbdc07db3164e2035ca822406fe9ec9101dbe2a468168f76c5d6bab"
  license "GPL-2.0-or-later"

  depends_on "ghostscript"
  depends_on :macos
  depends_on "mupdf-tools"
  depends_on "poppler"

  on_macos do
    depends_on macos: :monterey
  end

  def install
    libexec.install "tex2img"

    # TeX2imgはPATHを探す前に、GUIアプリ内のpdftopsやmudrawを見つける場合がある。
    # Homebrew版を確実に使うため、最初に探すCLI自身の近くにリンクを置く。
    # リンク先には、Homebrewが更新のたびに新しい版へ向け直すoptのパスを使う。
    # install_symlinkだと、optの先にある特定バージョンの保存先へリンクされてしまい、
    # その版の削除時にリンクが切れる。make_symlinkならoptへのリンクを作れる。
    (libexec/"pdftops").mkpath
    (libexec/"mupdf").mkpath
    (libexec/"pdftops/pdftops").make_symlink formula_opt_bin("poppler")/"pdftops"
    (libexec/"mupdf/mudraw").make_symlink formula_opt_bin("mupdf-tools")/"mudraw"

    # gsはHomebrew版が先に見つかるよう、実行時のPATHの先頭にその場所を追加する。
    # platexなども見つかるよう、ユーザーが設定したPATHをその後ろにつなげる。
    (bin/"tex2img").write_env_script libexec/"tex2img",
      PATH: "#{formula_opt_bin("ghostscript")}:$PATH"
  end

  def caveats
    <<~MSG
      A TeX distribution must be installed separately (for example, MacTeX).
      This formula does not install TeX Live.
      Add your TeX distribution's binary directory to PATH. For MacTeX:
        export PATH="/Library/TeX/texbin:$PATH"

      The default LaTeX compiler is pdflatex; epstopdf is also needed, and
      dvipdfmx when a compiler makes DVI files. Choose another compiler with
      --latex, a directive at the top of the source ("% LaTeX compiler: uplatex"),
      or the environment variable TEX2IMG_LATEX (TEX2IMG_DVIDRIVER for the DVI
      driver). To compile with platex as in 4.0 and earlier, add to your
      shell profile:
        export TEX2IMG_LATEX=platex
      See "tex2img --help" for the order in which they apply. Ghostscript,
      pdftops and mudraw are provided by this formula's Homebrew dependencies.

      The default resolution level is 5 (the actual size). For bitmap images
      with as many pixels as TeX2img 3.x and earlier made, add to your shell
      profile:
        export TEX2IMG_RESOLUTION=15
    MSG
  end

  test do
    # インストール後もリンク先がoptを経由していることを確認する。
    # 特定バージョンの保存先に固定されると、依存ツールの更新後に使えなくなるため。
    { "pdftops/pdftops" => "poppler", "mupdf/mudraw" => "mupdf-tools" }.each do |tool, dependency|
      link = libexec/tool
      assert_equal formula_opt_bin(dependency)/link.basename, link.readlink.expand_path(link.dirname)
    end
    assert_match "tex2img Ver.#{version}", shell_output("#{bin}/tex2img --version")

    # このテストはPDFを画像に変換するだけなので、TeXのコンパイルは必要ない。
    # ただしTeX2imgは起動時に、TeXコンパイラ・DVIドライバ・epstopdfがあるか確認する。
    # TeX環境をインストールせずにテストできるよう、それらの代わりにダミーを指定する。
    # ダミーは実行されるとエラーで終了する。変換が成功すれば、TeX系ツールを
    # 実際には使わずにPDFを変換できたことも確認できる。
    (testpath/"unused-tex-tool").write "#!/bin/sh\nexit 1\n"
    (testpath/"unused-tex-tool").chmod 0755
    (testpath/"epstopdf").make_symlink testpath/"unused-tex-tool"
    ENV.prepend_path "PATH", testpath

    %w[eps svg].each do |extension|
      output = testpath/"output.#{extension}"
      system bin/"tex2img", "--latex", "unused-tex-tool",
             "--dvidriver", "unused-tex-tool", "--with-text", "--no-preview",
             test_fixtures("test.pdf"), output
      assert_path_exists output
      assert_match((extension == "eps") ? "%!PS-Adobe" : "<svg", output.binread)
    end
  end
end
