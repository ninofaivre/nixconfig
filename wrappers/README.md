# usage
## flake.nix
```nix
  inputs.nino-wrappers.url = "github:ninofaivre/nixconfig?dir=wrappers";
  outputs = { nino-wrappers, ... }: {
    # you can now acess nino-wrappers.wrapperModules
  };
```
# real-use example
https://github.com/ninofaivre/nixconfig/wrapped
