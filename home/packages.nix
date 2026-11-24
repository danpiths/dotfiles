{
  pkgs,
  nurPkgs,
}: let
  nixTools = with pkgs; [
    graphite-cli
    croc
    chafa
    imagemagick
    ghostscript
    tectonic
    mermaid-cli
    devenv
    nodejs
    go
    beamPackages.erlang
    gleam
    bruno
    gum
    fladder
    orbstack
    kubernetes-helm
  ];
in
  nixTools
