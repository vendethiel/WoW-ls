{
  inputs = {
    flake-utils.url = "github:numtide/flake-utils";
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
  };
  outputs = {flake-utils, nixpkgs, ...}:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs { inherit system; };
        perl = pkgs.perl;
      in {
        devShells = {
          default = pkgs.mkShell {
            packages = with pkgs; [
              perl
              perl.pkgs.Appcpanminus
            ];

            # CPAN deps (Zydeco & co aren't in nixpkgs) go into a project-local lib,
            # (re)installed whenever cpanfile is newer than the stamp.
            shellHook = ''
              # mkShell exports LD=ld, which ExtUtils::CBuilder prefers over Perl's own
              # linker (cc); bare ld rejects -mmacosx-version-min, so every XS build fails.
              unset LD
              export PERL5LIB="$PWD/local/lib/perl5''${PERL5LIB:+:$PERL5LIB}"
              export PATH="$PWD/local/bin:$PATH"
              if [ cpanfile -nt local/.cpanfile.stamp ]; then
                cpanm --notest -L local --installdeps . >&2 && touch local/.cpanfile.stamp
              fi
            '';
          };
        };
      });
}


