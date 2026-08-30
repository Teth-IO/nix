{
  lib,
  pkgs,
  ...
}:
let
  noBintools = {
    bootBintools = null;
    bootBintoolsNoLibc = null;
  };
  kernLLVM = pkgs.llvmPackages_22.override noBintools;
in
{
 boot.kernelPackages = pkgs.linuxPackagesFor
  (pkgs.linuxKernel.kernels.linux_7_2.override {
    argsOverride = {
      stdenv = kernLLVM.stdenv;
      extraMakeFlags = [
        "LLVM=1"
        "CC=${kernLLVM.clangUseLLVM}/bin/clang"
        "HOSTCC=${kernLLVM.clangUseLLVM}/bin/clang"
        "HOSTCXX=${kernLLVM.clangUseLLVM}/bin/clang++"
        "LD=${kernLLVM.lld}/bin/ld.lld"
        "HOSTLD=${kernLLVM.lld}/bin/ld.lld"
        "AR=${kernLLVM.llvm}/bin/llvm-ar"
        "HOSTAR=${kernLLVM.llvm}/bin/llvm-ar"
        "NM=${kernLLVM.llvm}/bin/llvm-nm"
        "STRIP=${kernLLVM.llvm}/bin/llvm-strip"
        "OBJCOPY=${kernLLVM.llvm}/bin/llvm-objcopy"
        "OBJDUMP=${kernLLVM.llvm}/bin/llvm-objdump"
        "READELF=${kernLLVM.llvm}/bin/llvm-readelf"
        "KCFLAGS+=-march=native"
        "KCFLAGS+=-flto"
        "KCFLAGS+=-O3"
        "NIX_ENFORCE_NO_NATIVE=0"
        # Fix `--target` spam.
        "NIX_CC_WRAPPER_SUPPRESS_TARGET_WARNING=1"
      ];
      ignoreConfigErrors = true;
      structuredExtraConfig = with lib.kernel; {
        LTO_CLANG_FULL = yes;
        X86_NATIVE_CPU = yes;
        ARCH_SUPPORTS_CFI_CLANG = yes;
        CFI_CLANG = yes;
        CFI_AUTO_DEFAULT = yes;
      };
    };
  });
}
