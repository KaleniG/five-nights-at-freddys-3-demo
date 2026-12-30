# The same module for NixOS and Home Manager; they only differ in where packages go.
packagesPath:
{ config, lib, pkgs, ... }:

let
  cfg = config.programs.five-nights-at-freddys-3-demo;
in
{
  options.programs.five-nights-at-freddys-3-demo = {
    enable = lib.mkEnableOption "Five Nights at Freddy's 3 Demo, an Android game, in a small Android machine. The game itself is installed afterwards, with `five-nights-at-freddys-3-demo install`";

    gameFolder = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "$HOME/Games/FiveNightsAtFreddys3Demo";
      description = "The folder the game and its progress are kept in. null means ~/.local/share/five-nights-at-freddys-3-demo.";
    };

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.callPackage ../package.nix { inherit (cfg) gameFolder; };
      defaultText = lib.literalExpression "pkgs.callPackage ./package.nix { inherit (config.programs.five-nights-at-freddys-3-demo) gameFolder; }";
      description = "The package with the launcher, the app menu entry and the icon.";
    };
  };

  config = lib.mkIf cfg.enable (lib.setAttrByPath packagesPath [ cfg.package ]);
}
