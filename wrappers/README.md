# 6e696e6f wrapperModules

This subflake is a collection of nix-wrapper-modules inside of my nixconfig but you can use it alone.

## flake.nix
```nix
  inputs.nino-wrappers.url = "github:ninofaivre/nixconfig?dir=wrappers";
  outputs = { nino-wrappers, ... }: {
    # you can now acess nino-wrappers.wrapperModules
  };
```
## real-use examples
[6e696e6f aka myself](/wrapped) *also include uses of [officials wrapperModules](https://nix-community.github.io/nix-wrapper-modules/md/wrapper-modules)*
