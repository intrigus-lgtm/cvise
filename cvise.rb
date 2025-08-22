class Cvise < Formula
  include Language::Python::Virtualenv

  desc "C-Reduce-Nachfolger: Ein Werkzeug zur Testfall-Reduktion für C/C++"
  homepage "https://github.com/marxin/cvise"
  url "https://github.com/marxin/cvise/archive/refs/tags/v2.11.0.tar.gz"
  sha256 "7e3e473843aa79afb98f581d2e100efa47db80df3a961565b691d7b4a4ebd14b"
  license "BSD-3-Clause"

  depends_on "cmake" => :build
  depends_on "python@3.11"
  depends_on "llvm@19" # for clang
  depends_on "flex" => :build

  resource "psutil" do
    url "https://files.pythonhosted.org/packages/source/p/psutil/psutil-5.9.8.tar.gz"
    sha256 "6be126e3225486dff286a8fb9a06246a5253f4c7c53b475ea5f5ac934e64194c"
  end

  resource "chardet" do
    url "https://files.pythonhosted.org/packages/source/c/chardet/chardet-5.2.0.tar.gz"
    sha256 "1b3b6ff479a8c414bc3fa2c0852995695c4a026dcd6d0633b2dd092ca39c1cf7"
  end

  resource "zstandard" do
    url "https://files.pythonhosted.org/packages/source/z/zstandard/zstandard-0.23.0.tar.gz"
    sha256 "b2d8c62d08e7255f68f7a740bae85b3c9b8e5466baa9cbf7f57f1cde0ac6bc09"
  end

  def install
    # Create a virtualenv in `libexec`.
    venv = virtualenv_create(libexec, "python3.11")
    # Install all of the resources declared on the formula into the virtualenv.
    venv.pip_install resources

    llvm = Formula["llvm@19"]
    ENV["CC"] = llvm.opt_bin/"clang"
    ENV["CXX"] = llvm.opt_bin/"clang++"
    mkdir "build" do
      system "cmake", "..", "-DCMAKE_INSTALL_PREFIX=#{prefix}", "-DPYTHON_EXECUTABLE=#{Formula["python@3.11"].opt_bin}/python3", "-DLLVM_DIR=#{llvm.opt_lib}/cmake/llvm"
      system "make", "install"
    end

    # `pip_install_and_link` takes a look at the virtualenv's bin directory
    # before and after installing its argument. New scripts will be symlinked
    # into `bin`. `pip_install_and_link buildpath` will install the package
    # that the formula points to, because buildpath is the location where the
    # formula's tarball was unpacked.
    #venv.pip_install_and_link buildpath
  end

  test do
    system "cvise", "--help"
  end
end
