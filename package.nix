{ lib
, stdenv
, fetchurl
, autoPatchelfHook
, makeWrapper
}:

let
  version = "1.5.29";

  platformInfo = {
    "x86_64-linux" = {
      url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/1.5.29-4984632496750592/linux-x64/cli_linux_x64.tar.gz";
      sha512 = "c1a8daa2fba8a7e03d2281c524bf48ff8f76d83d8f91b8dda24d9638b913eed3c98a83bc7b2d3e46ca285ce908bc363ac0d04332a37b53ffa24bab989f892c26";
    };
    "aarch64-linux" = {
      url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/1.5.29-4984632496750592/linux-arm/cli_linux_arm64.tar.gz";
      sha512 = "040fbdca9f8baac95744e03d5861229745861d694ef59c5c52d24b9fc430e31f99f3a355debac8692dde8a9f260e2a85842c9611d0df4dc52cf92149b3ec1b3b";
    };
    "x86_64-darwin" = {
      url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/1.5.29-4984632496750592/darwin-x64/cli_mac_x64.tar.gz";
      sha512 = "38520edc21bed0e0a5828511ce40f858beb50b23f042dd11bbae03d6d912d4aa30dea6eba9101e02ad005c8c2d66700d4b6b1229cf9a11271ef8756947e9a763";
    };
    "aarch64-darwin" = {
      url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/1.5.29-4984632496750592/darwin-arm/cli_mac_arm64.tar.gz";
      sha512 = "262f2eaadd97abf27d27a313240c83a05179ea1904c85ab9454d8c0da13ec4ff5dc40d7d1e0ce7ea158805c8c1c5c6ac57b57361199d11f4ece618b23da590b5";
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
