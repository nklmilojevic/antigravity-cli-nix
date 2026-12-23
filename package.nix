{ lib
, stdenv
, fetchurl
, autoPatchelfHook
, makeWrapper
}:

let
  version = "1.6.3";

  platformInfo = {
    "x86_64-linux" = {
      url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/1.6.3-6436761342181376/linux-x64/cli_linux_x64.tar.gz";
      sha512 = "f54007ef7aaafea36535459780c4450f86bf37c402503a87d880363645400eab63fda19fcf2deb55e451bbf901968ece1590e648a91e43be3ac072314ce1104f";
    };
    "aarch64-linux" = {
      url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/1.6.3-6436761342181376/linux-arm/cli_linux_arm64.tar.gz";
      sha512 = "2dfabab22d081f94d9b6abfddd2a06dc2afacbd64fc13889d128f644c1cdc1742db510351c38925a12d1f5da2c7c9bab5ce88f938df62517d8205e4e25b741a6";
    };
    "x86_64-darwin" = {
      url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/1.6.3-6436761342181376/darwin-x64/cli_mac_x64.tar.gz";
      sha512 = "ddf391a886e021effcdbeee9eabaee4650c76c6211a42c7b0031596a04fe36709b34b8a626974e2b4c832851b6f92b8d6ab4487a7eeeb896bdd5bf5f478dd4b1";
    };
    "aarch64-darwin" = {
      url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/1.6.3-6436761342181376/darwin-arm/cli_mac_arm64.tar.gz";
      sha512 = "715a299e17b68ae6231e33f5759cc96d8f96294bee14b2774d62559e42a97e65cb9663bf8aeb79f50aaadf0277fc1a013a750a180f8fbe42e607bcf22f65e78d";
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
