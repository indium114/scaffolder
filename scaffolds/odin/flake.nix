{
  description = "odin devshell and package, created by scaffolder";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs { inherit system; };
      in
      {
        devShells.default = pkgs.mkShell {
          name = "go-devshell";

          packages = with pkgs; [
            odin
            ols
          ];
        };

        packages.example = pkgs.stdenv.mkDerivation (finalAttrs: {
          pname = "example"; # TODO: Change
          version = "0.1.0"; # TODO: Change

          src = pkgs.lib.cleanSource ./.;

          nativeBuildInputs = with pkgs; [
            odin
          ];

          dontConfigure = true;

          # TODO: Change main.odin to whatever your entrypoint is if different
          #       Also change -o:speed to whatever optimisation level you want
          buildPhase = ''
            runHook preBuild

            odin build main.odin -out:${finalAttrs.pname} -o:speed

            runHook postBuild
          '';

          installPhase = ''
            runHook preInstall

            mkdir -p $out/bin
            cp ${finalAttrs.pname} $out/bin/

            runHook postInstall
          '';

          meta = {
            description = "Example"; # TODO: Change
            mainProgram = finalAttrs.pname;
            license = pkgs.lib.licenses.mit; # TODO: Change
          };
        });

        apps.example = {
          type = "app";
          program = "${self.packages.${pkgs.stdenv.hostPlatform.system}.example}/bin/example"; # TODO: Change
        };
      }
    );
}
