{
  perSystem = {
    treefmt = {
      projectRootFile = "flake.nix";
      programs = {
        rustfmt.enable = true;
        nixfmt.enable = true;
        taplo.enable = true;
      };
    };
  };
}
