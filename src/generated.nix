{ callPackage }:
{
  breezex-cursor = callPackage ../generated/breezex-cursor/generated.nix { };
  computer-use-linux = callPackage ../generated/computer-use-linux/generated.nix { };
  jlcone = callPackage ../generated/jlcone/generated.nix { };
  main = callPackage ../generated/main/generated.nix { };
  obscura = callPackage ../generated/obscura/generated.nix { };
  oh-my-pi = callPackage ../generated/oh-my-pi/generated.nix { };
  orca = callPackage ../generated/orca/generated.nix { };
  tern = callPackage ../generated/tern/generated.nix { };
  vscode = callPackage ../generated/vscode/generated.nix { };
}
