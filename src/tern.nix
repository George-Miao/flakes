{
  generated,
  lib,
  stdenv,
  stdenvNoCC,
  unzip,
  autoPatchelfHook,
  makeWrapper,
  alsa-lib,
  libglvnd,
  libpulseaudio,
  libxcb,
  libxkbcommon,
  pam,
  pipewire,
  vulkan-loader,
  wayland,
  webkitgtk_4_1,
  xdg-utils,
  zenity,
}:
let
  sources = {
    x86_64-linux = generated.tern-linux-x64;
    aarch64-linux = generated.tern-linux-arm64;
    x86_64-darwin = generated.tern-darwin-x64;
    aarch64-darwin = generated.tern-darwin-arm64;
  };
  source = sources.${stdenv.hostPlatform.system};
in
stdenvNoCC.mkDerivation (
  {
    pname = "tern";
    # The build service returns a build-specific URL ending in Tern-VERSION-OS-ARCH.
    version = builtins.elemAt (lib.splitString "-" (baseNameOf source.version)) 1;
    inherit (source) src;
    dontConfigure = true;
    dontBuild = true;

    meta = {
      description = "Stencil's terminal emulator with persistent sessions and remote workspaces";
      homepage = "https://github.com/stencil-hq/tern";
      license = lib.licenses.mit;
      sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
      platforms = builtins.attrNames sources;
      mainProgram = "tern";
    };
  }
  // (
    if stdenv.hostPlatform.isDarwin then
      {
        nativeBuildInputs = [ unzip ];
        sourceRoot = ".";
        dontFixup = true;
        installPhase = ''
          runHook preInstall
          mkdir -p $out/Applications $out/bin
          mv Tern.app $out/Applications/
          ln -s $out/Applications/Tern.app/Contents/MacOS/tern $out/bin/tern
          runHook postInstall
        '';
      }
    else
      {
        nativeBuildInputs = [
          autoPatchelfHook
          makeWrapper
        ];
        buildInputs = [ stdenv.cc.cc.lib ];
        # Tern loads these at runtime. Keep them on the executable's RUNPATH,
        # not in LD_LIBRARY_PATH inherited by shells running in the terminal.
        runtimeDependencies = map lib.getLib [
          alsa-lib
          libglvnd
          libpulseaudio
          libxcb
          libxkbcommon
          pam
          pipewire
          vulkan-loader
          wayland
          webkitgtk_4_1
        ];
        installPhase = ''
          runHook preInstall
          install -Dm755 tern $out/libexec/tern/tern
          install -Dm644 LICENSE THIRD-PARTY-NOTICES.txt -t $out/libexec/tern
          makeWrapper $out/libexec/tern/tern $out/bin/tern \
            --suffix PATH : ${
              lib.makeBinPath [
                xdg-utils
                zenity
              ]
            }
          runHook postInstall
        '';

        # The patched executable supplies the icons, launchers and XFCE helper.
        postPhases = [ "registerPhase" ];
        registerPhase = ''
          export HOME="$TMPDIR/home" XDG_DATA_HOME="$TMPDIR/data"
          mkdir -p "$HOME" $out/share
          $out/libexec/tern/tern register
          mv "$XDG_DATA_HOME"/{applications,icons,xfce4} $out/share/
          substituteInPlace $out/share/{applications,xfce4/helpers}/*.desktop \
            --replace-fail "$out/libexec/tern/tern" "$out/bin/tern"
        '';
      }
  )
)
