# Original Source: https://gist.github.com/piousdeer/b29c272eaeba398b864da6abf6cb5daa 
# Current time of writing: Saturday, December 12, 2026
# This module extends home.file, xdg.configFile and xdg.dataFile with the `mutable` option.
{ config, lib, ... }:
let
  fileOptionAttrPaths =
    [ [ "home" "file" ] [ "xdg" "configFile" ] [ "xdg" "dataFile" ] ];
in {
  options = let

    mergeAttrsList = builtins.foldl' (lib.recursiveUpdate) { }; #mergeAttrsList = builtins.foldl' (lib.mergeAttrs) { }; Line Changed

    fileAttrsType = lib.types.attrsOf (lib.types.submodule ({ config, ... }: {
      options.mutable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = ''
          Whether to copy the file without the read-only attribute instead of
          symlinking. If you set this to `true`, you must also set `force` to
          `true`. Mutable files are not removed when you remove them from your
          configuration.
          This option is useful for programs that don't have a very good
          support for read-only configurations.
        '';
      };
      config.enable = lib.mkIf config.mutable false; # Line Added
    }));

  in mergeAttrsList (map (attrPath:
    lib.setAttrByPath attrPath (lib.mkOption { type = fileAttrsType; }))
    fileOptionAttrPaths);

  config = {
    home.activation.mutableFileGeneration = let

      allFiles = (builtins.concatLists (map
        (attrPath: builtins.attrValues (lib.getAttrFromPath attrPath config))
        fileOptionAttrPaths));

      filterMutableFiles = builtins.filter (file:
        (file.mutable or false) && lib.assertMsg file.force
        "if you specify `mutable` to `true` on a file, you must also set `force` to `true`");

      mutableFiles = builtins.filter (file: file.mutable or false) allFiles; #mutableFiles = filterMutableFiles allFiles; Line Changed

      toCommand = (file:
        let
          source = lib.escapeShellArg file.source;
          target = lib.escapeShellArg "${config.home.homeDirectory}/${file.target}"; #target = lib.escapeShellArg file.target; Line Changed
          chmodMode = if file.executable then "u+wx" else "u+w"; # Line Added
        in ''
        if [ ! -e ${target} ]; then # Line Added
          $VERBOSE_ECHO "${source} -> ${target}"
          $DRY_RUN_CMD mkdir -p "$(dirname ${target})" # Line Added
          $DRY_RUN_CMD cp --remove-destination --no-preserve=mode ${source} ${target}
          $DRY_RUN_CMD chmod ${chmodMode} ${target} # Line Added
        fi # Line Added
        '');

      command = ''
        echo "Copying mutable home files for $HOME"
      '' + lib.concatLines (map toCommand mutableFiles);

	in (lib.hm.dag.entryAfter [ "writeBoundary" ] command); #in (lib.hm.dag.entryAfter [ "linkGeneration" ] command); Line Cnhanged
  };
}
