{
  description = "My Jekyll Website";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};

        # nixpkgs' default Ruby; pinned versions like ruby_3_3 get removed as they go EOL
        ruby = pkgs.ruby;

        # Gems are built in the nix store from nix/Gemfile, nix/Gemfile.lock and
        # nix/gemset.nix. See nix/README.md for how to regenerate them.
        gems = pkgs.bundlerEnv {
          name = "website-gems";
          inherit ruby;
          gemfile = ./nix/Gemfile;
          lockfile = ./nix/Gemfile.lock;
          gemset = ./nix/gemset.nix;
        };
      in
      {
        devShells.default = pkgs.mkShell {
          buildInputs = [ gems gems.wrappedRuby pkgs.bundix ];
        };

        packages.default = pkgs.stdenv.mkDerivation {
          name = "website";
          src = ./.;
          buildInputs = [ gems ];
          buildPhase = "jekyll build --destination $out";
          installPhase = "true";
        };
      }
    );
}
