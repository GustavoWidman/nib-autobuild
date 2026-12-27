# nib-autobuild

[nib](https://github.com/manic-systems/nib), compiled on github so my machines don't have to.

nib is a language server and linter for nix, written in rust. its own cache,
`cache.manic.systems`, holds no build for macs.
this repository builds it every night and puts the result in
`cache.r3dlust.com`, where my machines already look.

it isn't part of nib and changes nothing in it. bugs in nib belong
[upstream](https://github.com/manic-systems/nib/issues).

## how it works

every night at 22:17 (brt) `.github/workflows/build.yml` looks for nib's newest
release, which is its highest `x.y.z` tag, with or without a `v`. while nib has
none, it takes the newest commit on `main` instead. if `cached` already holds
that commit, the run ends there. otherwise it:

1. locks that commit, once, for every build of the run.
2. builds nib for `aarch64-darwin` and `x86_64-linux`, tests included, and nib's
   extension for zed.
3. uploads each build to the cache and pins it.
4. commits `flake.nix` and the lock to the `cached` branch.

`cached` moves last, and only if every build made it. a commit of nib that
doesn't build leaves the branch where it was, and i get an email about it.

nib is built with the nixpkgs in its own lock, so the store paths are the same
ones `github:manic-systems/nib` gives you.

## using it

```nix
{
  # don't make its nixpkgs follow yours: that gives other store paths, and you
  # get to compile them yourself
  inputs.nib.url = "github:GustavoWidman/nib-autobuild/cached";

  nixConfig = {
    extra-substituters = [ "https://cache.r3dlust.com" ];
    extra-trusted-public-keys = [
      "cache.r3dlust.com-1:Wdkf9mes2ued0P7C7CL3Jax1b4KPuJwQpM3h4G/Z+yI="
    ];
  };
}
```

- `packages.<system>.default` is nib.
- `packages.x86_64-linux.zed-extension` is the extension for zed. it's wasm, so
  the one build works on every system, macs included. link it to
  `extensions/installed/nib` in zed's data directory.

## sharp edges

- **two systems.** there's no build for `aarch64-linux`, because none of my arm
  servers edit nix.
- **old builds go away.** the cache keeps the last 14. a lock older than that
  still works, it just compiles.
- **`main` has no lock.** follow `cached`, or you may point at a nib nobody has
  built yet.
- **the cache is a usb disk in my house.** it does its best.

## running it by hand

```bash
# build now, if nib moved
gh workflow run build

# build and publish the same commit again
gh workflow run build -f rebuild=true
```

a pull request builds everything and publishes nothing.
