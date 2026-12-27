{
  description = "nib, the nix language server, built ahead of time for a binary cache";

  # nib is built with the nixpkgs it locks. another nixpkgs would give other
  # store paths, which the cache does not hold
  inputs.nib.url = "github:manic-systems/nib";

  # only what the workflow builds and publishes
  outputs =
    { nib, ... }:
    {
      packages = {
        aarch64-darwin = { inherit (nib.packages.aarch64-darwin) default; };
        # the zed extension is wasm, so this one build serves every system
        x86_64-linux = { inherit (nib.packages.x86_64-linux) default zed-extension; };
      };
    };
}
