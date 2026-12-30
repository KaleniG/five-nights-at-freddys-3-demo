{ lib
, stdenv
, fetchurl
, makeWrapper
, makeDesktopItem
, copyDesktopItems
, qemu_kvm
, libarchive
, cpio
, coreutils
, e2fsprogs
, gnugrep
, libnotify
, util-linux
, zenity
  # Where the game and its progress are kept, e.g. "$HOME/Games/FiveNightsAtFreddys3Demo".
  # null: ~/.local/share/five-nights-at-freddys-3-demo
, gameFolder ? null
}:

let
  # A free Android for PCs. Version 7.1, the newest one there is for 32-bit
  # processors: the game has no 64-bit code.
  android = fetchurl {
    url = "https://downloads.sourceforge.net/project/android-x86/Release%207.1/android-x86-7.1-r5-k419.iso";
    name = "android-x86-7.1-r5-k419.iso";
    hash = "sha256-zBGDpWYUa1c69LbMSmbIcOngrssYuqAYNFYBNFC2Htg=";
  };

  wrapperArgs = [
    "--set" "FIVENIGHTSATFREDDYS3DEMO_PACKAGED" "1"
    "--prefix" "PATH" ":" (lib.makeBinPath [ qemu_kvm coreutils e2fsprogs gnugrep libnotify util-linux zenity ])
  ] ++ lib.optionals (gameFolder != null) [
    # Double quotes, so that $HOME in it works.
    "--run" ''export FIVENIGHTSATFREDDYS3DEMO_DIR="''${FIVENIGHTSATFREDDYS3DEMO_DIR:-${gameFolder}}"''
  ];
in
stdenv.mkDerivation {
  pname = "five-nights-at-freddys-3-demo";
  version = "1.0.0";

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [ ./five-nights-at-freddys-3-demo ./icon.png ./android ];
  };

  nativeBuildInputs = [ makeWrapper copyDesktopItems libarchive cpio ];
  hardeningDisable = [ "all" ]; # controls.c has no C library to go with it
  dontConfigure = true;

  desktopItems = [
    (makeDesktopItem {
      name = "five-nights-at-freddys-3-demo";
      desktopName = "Five Nights at Freddy's 3 Demo";
      comment = "The demo of the third night watch";
      exec = "five-nights-at-freddys-3-demo choose";
      icon = "five-nights-at-freddys-3-demo";
      categories = [ "Game" ];
      startupWMClass = "qemu";
      actions.full = { name = "Play in Full Screen"; exec = "five-nights-at-freddys-3-demo play"; };
      actions.window = { name = "Play in a Small Window"; exec = "five-nights-at-freddys-3-demo window"; };
    })
  ];

  buildPhase = ''
    runHook preBuild
    mkdir system
    bsdtar -xf ${android} -C system kernel initrd.img
    chmod u+w system/*
    mv system/initrd.img system/initrd-android.img
    CC=$CC TIME=1 bash android/build.sh system
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 five-nights-at-freddys-3-demo $out/bin/five-nights-at-freddys-3-demo
    install -Dm644 icon.png $out/share/icons/hicolor/256x256/apps/five-nights-at-freddys-3-demo.png
    system=$out/share/five-nights-at-freddys-3-demo
    install -Dm644 -t $system system/kernel system/initrd.img
    install -Dm755 -t $system system/gamepad system/window.so
    ln -s ${android} $system/android.iso
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram $out/bin/five-nights-at-freddys-3-demo --set FIVENIGHTSATFREDDYS3DEMO_SYSTEM $out/share/five-nights-at-freddys-3-demo ${lib.escapeShellArgs wrapperArgs}
  '';

  meta = {
    description = "Plays the Android game Five Nights at Freddy's 3 Demo on a PC, with keyboard, mouse or gamepad; the game itself is not included";
    homepage = "https://github.com/KaleniG/five-nights-at-freddys-3-demo";
    license = lib.licenses.mit;
    mainProgram = "five-nights-at-freddys-3-demo";
    platforms = [ "x86_64-linux" ];
  };
}
