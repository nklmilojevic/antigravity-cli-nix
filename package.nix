{ lib
, stdenv
, fetchurl
, autoPatchelfHook
, makeWrapper
}:

let
  version = "1.6.6";

  platformInfo = {
    "x86_64-linux" = {
      url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/1.6.6-5246849309868032/linux-x64/cli_linux_x64.tar.gz";
      sha512 = "c094bc26f28e5fe1808ad9dc68362cb1e3d3baa02ddbc7431da85aee76a240887556cb34f412810cc953851b32e5cb9667013795d574b1bcfbb637c89f49c96a";
    };
    "aarch64-linux" = {
      url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/1.6.6-5246849309868032/linux-arm/cli_linux_arm64.tar.gz";
      sha512 = "cadbc20a94043e7fd7d0c5441bdb98f8545171e8f9aa4f6cd68656278e12d6a9b1853928e26e334133bd6f0ecf25aaa74622f2f76960ee92f308c342e648e900";
    };
    "x86_64-darwin" = {
      url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/1.6.6-5246849309868032/darwin-x64/cli_mac_x64.tar.gz";
      sha512 = "88f5fd32f372ec3e2dff68422e1348b72e645546c633e53828d42b2741ebdd8e6d4d16bd8e2907909337c3f6345aa9b96dadc840b4796867f7d5f292e9e651ea";
    };
    "aarch64-darwin" = {
      url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/1.6.6-5246849309868032/darwin-arm/cli_mac_arm64.tar.gz";
      sha512 = "664171a394974cad3fe068cc7bb3b3885afe2e4faf3bb65f1f3c296b9d2d764a984d763c5d7920ad107ebd30a49f9fe58761222b8d0d5bc9c38315f2eb69af4c";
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
