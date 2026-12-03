# Nix Slim

A small container image for running Nix flakes. The Dockerfile imports the Nix
and Bash runtime closures from a digest-pinned official Nix image into a
`scratch` image. Projects supply nixpkgs through their own flake inputs.

## Release 2.36.0

The Linux amd64 image uses Nix 2.36.0. Docker reported about 196 MB locally
and 47 MB of compressed content. It uses Nix in single-user root mode with
the Nix build sandbox disabled.

Pull from GitHub Container Registry:

```sh
docker pull ghcr.io/qichendev/nix-slim:2.36.0
docker run --rm -it ghcr.io/qichendev/nix-slim:2.36.0
```

You can also download the prebuilt image from [GitHub Releases](https://github.com/qichendev/nix-slim/releases/tag/2.36.0):

```sh
curl -fLO https://github.com/qichendev/nix-slim/releases/download/2.36.0/nix-slim-2.36.0-linux-amd64.tar.gz
docker load -i nix-slim-2.36.0-linux-amd64.tar.gz
docker run --rm nix-slim:2.36.0 nix --version
```

## Build locally

```sh
docker build --platform linux/amd64 -t nix-slim:2.36.0 .
docker run --rm -it nix-slim:2.36.0
```

The MIT license applies to this repository's build files and documentation.
The image contains third-party software under its respective licenses.
See the [upstream Nix release](https://github.com/NixOS/nix/tree/2.36.0)
and the [official image](https://hub.docker.com/r/nixos/nix).
