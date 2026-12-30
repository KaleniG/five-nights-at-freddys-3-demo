{
  description = "Five Nights at Freddy's 3 Demo, an Android game, on a PC with keyboard, mouse or gamepad";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      packages.${system} = rec {
        five-nights-at-freddys-3-demo = pkgs.callPackage ./package.nix { };
        default = five-nights-at-freddys-3-demo;
      };

      overlays.default = final: _prev: {
        five-nights-at-freddys-3-demo = final.callPackage ./package.nix { };
      };

      # programs.five-nights-at-freddys-3-demo.enable = true;
      nixosModules.default = import ./nix/module.nix [ "environment" "systemPackages" ];
      homeManagerModules.default = import ./nix/module.nix [ "home" "packages" ];

      checks.${system} = {
        build = self.packages.${system}.default;
        shellcheck = pkgs.runCommand "shellcheck" { } ''
          ${pkgs.shellcheck}/bin/shellcheck ${./five-nights-at-freddys-3-demo} ${./make-zip} ${./android/build.sh}
          touch $out
        '';
      };
    };
}
