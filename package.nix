{ lib
, stdenv
, fetchurl
, autoPatchelfHook
, makeWrapper
}:

let
  version = "1.5.31";

  platformInfo = {
    "x86_64-linux" = {
      url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/1.5.31-6688508300099584/linux-x64/cli_linux_x64.tar.gz";
      sha512 = "b9ac5518d117a83a2e785a9d8e82f923a3b90fc2babf412fce90d374d82627a1b40e3b54896420e70b2cb2ecbdd92ba83f14b1400ca543d377da1ade3437bb9b";
    };
    "aarch64-linux" = {
      url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/1.5.31-6688508300099584/linux-arm/cli_linux_arm64.tar.gz";
      sha512 = "1d9356f01104f43ad851009ad0afd28edf909fe8e3d217469714841a44e38f788617468fa46990b95a53d3e56b7fe3602b76dc8781364215ddd6d498cd1527b9";
    };
    "x86_64-darwin" = {
      url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/1.5.31-6688508300099584/darwin-x64/cli_mac_x64.tar.gz";
      sha512 = "02c0d1ba73a8f0b8f5971463d8188aad4f9a21cf29d159b90ec0f3f2166e4ecbb8943734b3dbd4c29255f7882eb524ddde77fabd82be305334e7b7093ed5dcf4";
    };
    "aarch64-darwin" = {
      url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/1.5.31-6688508300099584/darwin-arm/cli_mac_arm64.tar.gz";
      sha512 = "2020075cd98915b64e9dbeb2344ad774e6b1119b568473b492e94c7943f2524d80d2f9b31f685b1c1a84e55d89c8648d9ef8dc6b25221bd3e3968b7b01fce76b";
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
