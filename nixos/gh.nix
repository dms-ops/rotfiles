{
  config,
  lib,
  pkgs,
  user,
  ...
}:
lib.mkMerge [
  {
    hm = {
      programs.gh = {
        enable = true;

        # https://github.com/nix-community/home-manager/issues/4744#issuecomment-1849590426
        settings = {
          version = 1;
        };
      };

      custom.persist = {
        home.directories = [ ".config/gh" ];
      };
    };
  }

  # setup auth token for gh if sops is enabled
  (lib.mkIf config.custom.sops.enable {
    sops.secrets.github_token.owner = user;
    sops.secrets."github_token-ds".owner = user;

    # wrap gh to set GITHUB_TOKEN, picking the account by GH_ACCOUNT
    # (default: ds; "alt" = the second account).
    # A token that is already set (GITHUB_TOKEN or GH_TOKEN) is never overridden.
    hm.programs.gh.package = pkgs.symlinkJoin {
      name = "gh";
      paths = [ pkgs.gh ];
      buildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/gh --run '
          if [ -z "$GITHUB_TOKEN" ] && [ -z "$GH_TOKEN" ]; then
            case "''${GH_ACCOUNT:-ds}" in
              alt)     f=${config.sops.secrets.github_token.path} ;;
              *)       f=${config.sops.secrets."github_token-ds".path} ;;
            esac
            export GITHUB_TOKEN=$(cat "$f")
          fi'
      '';
      meta.mainProgram = "gh";
    };
  })
]

