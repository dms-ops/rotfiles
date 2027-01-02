{
  config,
  pkgs,
  lib,
  ...
}: {
  config = lib.mkIf config.custom.blender.enable {
    home.packages = [
      # (lib.lowPrio pkgs.blender)
      pkgs.blender
      # (lib.meta.lowPrio pkgs.custom.goo-engine) # TODO! compiled already

      pkgs.unityhub
      pkgs.vrc-get
      pkgs.openseeface
      pkgs.fspy

      # for the MCP for Blender addon (ahujasid/mcp-for-blender), which lets
      # Claude Code drive an open Blender session directly
      pkgs.uv

      # pkgs.gimp
    ];

    custom.persist = {
      home.directories = [
        ".config/blender"
        ".config/unityhub"
        ".config/unity3d"
        ".cache/unityhub"
        "Unity"
      ];
    };
  };
}
