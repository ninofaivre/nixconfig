{ lib,... }: {
  options.wrapperModules = with lib; mkOption {
    type = with types; attrsOf (functionTo attrs);
    default = {};
  };
}
