{ lib, inputs }:
let
  generatedSources = final: prev: {
    _flakesGenerated = prev.callPackage ./generated.nix { };
  };

  vscodePackage = final: prev: {
    inherit (prev.callPackage ./vscode.nix { generated = final._flakesGenerated.vscode; })
      vscode
      vscode-insider
      ;
  };

  wallpaperPackage = final: prev: {
    inherit (final._flakesGenerated.main) pop-wallpaper nordic-wallpaper;
  };

  verusPackage =
    final: prev:
    let
      craneLib = inputs.crane.mkLib prev;
    in
    {
      verus = prev.callPackage ./verus.nix { generated = final._flakesGenerated.main; };
      verusfmt = prev.callPackage ./verusfmt.nix {
        inherit craneLib;
        generated = final._flakesGenerated.main;
      };
    };

  obscuraBrowserPackage = final: prev: {
    inherit
      (prev.callPackage ./obscura-browser.nix {
        generated = final._flakesGenerated.obscura;
      })
      obscura-browser-bin
      ;
  };

  clashxMetaPackage =
    final: prev:
    lib.optionalAttrs prev.stdenv.hostPlatform.isDarwin {
      clashx-meta = prev.callPackage ./clashx-meta.nix {
        generated = final._flakesGenerated.main;
      };
    };

  ohMyPiPackage = final: prev: {
    oh-my-pi = prev.callPackage ./oh-my-pi.nix {
      generated = final._flakesGenerated.oh-my-pi;
    };
  };

  ternPackage = final: prev: {
    tern = prev.callPackage ./tern.nix {
      generated = final._flakesGenerated.tern;
    };
  };

  orcaPackage = final: prev: {
    orca = prev.callPackage ./orca.nix {
      generated = final._flakesGenerated.orca;
    };
  };

  computerUseLinuxPackage =
    final: prev:
    lib.optionalAttrs prev.stdenv.hostPlatform.isLinux {
      computer-use-linux = prev.callPackage ./computer-use-linux.nix {
        generated = final._flakesGenerated.computer-use-linux;
      };
    };

  breezexCursorPackage =
    final: prev:
    lib.optionalAttrs prev.stdenv.hostPlatform.isLinux {
      breezex-cursor = prev.callPackage ./breezex-cursor.nix {
        generated = final._flakesGenerated.breezex-cursor;
      };
    };

  bluetoothManagerSidebarPackage =
    final: prev:
    lib.optionalAttrs (prev.stdenv.hostPlatform.system == "x86_64-linux") {
      bluetooth-manager-sidebar = prev.callPackage ./bluetooth-manager-sidebar.nix {
        generated = final._flakesGenerated.main;
      };
    };

  xcharterPackage = final: prev: {
    xcharter = prev.callPackage ./xcharter.nix {
      generated = final._flakesGenerated.main;
    };
  };

  veritPackage = final: prev: {
    verit = prev.callPackage ./verit.nix {
      generated = final._flakesGenerated.main;
      verit = prev.verit;
    };
  };

  kicadMcpPackage =
    final: prev:
    lib.optionalAttrs prev.stdenv.hostPlatform.isLinux {
      kicad-mcp = prev.callPackage ./kicad-mcp.nix {
        generated = final._flakesGenerated.main;
      };
    };

  jlconePackage =
    final: prev:
    lib.optionalAttrs
      (builtins.elem prev.stdenv.hostPlatform.system [
        "x86_64-linux"
        "aarch64-darwin"
      ])
      {
        jlcone = prev.callPackage ./jlcone.nix {
          generated = final._flakesGenerated.jlcone;
        };
      };

  withGenerated =
    overlay:
    lib.composeManyExtensions [
      generatedSources
      overlay
    ];
in
rec {
  default = lib.composeManyExtensions [
    generatedSources
    vscodePackage
    vericert
    wallpaperPackage
    openwebstart
    obscuraBrowserPackage
    clashxMetaPackage
    ohMyPiPackage
    ternPackage
    orcaPackage
    computerUseLinuxPackage
    breezexCursorPackage
    bluetoothManagerSidebarPackage
    xcharterPackage
    veritPackage
    kicadMcpPackage
    jlconePackage
  ];

  vscode = withGenerated vscodePackage;

  vericert = final: prev: {
    vericert = (prev.callPackage ./generated.nix { }).main.vericert;
  };

  wallpaper = withGenerated wallpaperPackage;

  verus = withGenerated verusPackage;

  openwebstart = final: prev: {
    openwebstart = prev.callPackage ./openwebstart.nix { };
  };

  obscura-browser = withGenerated obscuraBrowserPackage;

  clashx-meta = withGenerated clashxMetaPackage;

  oh-my-pi = withGenerated ohMyPiPackage;

  tern = withGenerated ternPackage;

  orca = withGenerated orcaPackage;

  computer-use-linux = withGenerated computerUseLinuxPackage;

  breezex-cursor = withGenerated breezexCursorPackage;

  bluetooth-manager-sidebar = withGenerated bluetoothManagerSidebarPackage;

  xcharter = withGenerated xcharterPackage;

  verit = withGenerated veritPackage;

  kicad-mcp = withGenerated kicadMcpPackage;

  jlcone = withGenerated jlconePackage;
}
