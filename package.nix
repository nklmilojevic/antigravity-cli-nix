{ lib
, stdenv
, fetchurl
, autoPatchelfHook
, makeWrapper
}:

let
  version = "1.6.7";

  platformInfo = {
    "x86_64-linux" = {
      url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/1.6.7-6098544143237120/linux-x64/cli_linux_x64.tar.gz";
      sha512 = "2de21550d8eebf98b21e7c5bbb430dadece3dc66a1ae021cab3feeab2fe42b76fc5729f446f4d7158f645225034b78465dcbdbcda4b7cab20500744de58fba6b";
    };
    "aarch64-linux" = {
      url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/1.6.7-6098544143237120/linux-arm/cli_linux_arm64.tar.gz";
      sha512 = "07912ba513449f8804faf28dccf258482a104121f1c661f517f61dba1518533abcccef3451ef7b0463648a7260745ef2f088964a1c2de82d9727aacbab57eddd";
    };
    "x86_64-darwin" = {
      url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/1.6.7-6098544143237120/darwin-x64/cli_mac_x64.tar.gz";
      sha512 = "82f23d448283f92bc55569731d0359e24e7fae4124fda866a28785f86b832ab2c68206b0227d46fdab07190d3b20f7ce9855b994ee0f98f7deaa0d7665f49144";
    };
    "aarch64-darwin" = {
      url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/1.6.7-6098544143237120/darwin-arm/cli_mac_arm64.tar.gz";
      sha512 = "09abca1355013b26cc7a711bd058c5a21318e4ba1a2f29dcef569bb3901e576088f3bcdcc30a0d680e43ce419aad9db336d89226582b897930c570ea68a75852";
    };
  };

  currentPlatform = platformInfo.${stdenv.hostPlatform.system} or (throw "Unsupported platform: ${stdenv.hostPlatform.system}");

in stdenv.mkDerivation {
  pname = "antigravity-cli";
  inherit version;

  src = fetchurl {
    inherit (currentPlatform) url sha512;
  };

  sourceRoot = ".";

  nativeBuildInputs = [ makeWrapper ] ++ lib.optionals stdenv.isLinux [ autoPatchelfHook ];

  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 antigravity $out/libexec/antigravity-cli/agy
    makeWrapper $out/libexec/antigravity-cli/agy $out/bin/agy \
      --set AGY_CLI_DISABLE_AUTO_UPDATE 1

    runHook postInstall
  '';

  meta = with lib; {
    description = "Antigravity CLI - Google's agentic coding assistant in your terminal";
    homepage = "https://antigravity.google";
    license = licenses.unfree;
    sourceProvenance = with sourceTypes; [ binaryNativeCode ];
    platforms = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
    mainProgram = "agy";
  };
}
