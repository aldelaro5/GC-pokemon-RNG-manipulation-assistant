# gc-rng.nix
{ stdenv, cmake, unzip, qt5, gcc, fetchurl, pkgs ? import <nixpkgs> {} }:

stdenv.mkDerivation rec {
  pname = "GC-pokemon-RNG-manip-assistant";
  version = "1.0.2";

  doWrapQtApps = true;

  src = pkgs.fetchFromGitHub {
    owner = "aldelaro5";
    repo = "GC-pokemon-RNG-manipulation-assistant";
    rev = version;
    sha256 = "1i1c0xyfqa9yfcrkhqhxy9i4saf5i577747wx96x855v288gfa1j";
  };

  coloZip = fetchurl { 
    url = "https://github.com/aldelaro5/GC-pokemon-RNG-manipulation-assistant/releases/download/${version}/colo.precalc.extract.in.program.directory.zip";
    sha256 = "0ry6l3d3iamwxxnf0bpvvdf6m59ip7wsxkp90xrdaj6n60pl71rx";
  };

  xdZip = fetchurl {
    url = "https://github.com/aldelaro5/GC-pokemon-RNG-manipulation-assistant/releases/download/${version}/xd.precalc.extract.in.program.directory.zip"; 
    sha256 = "0xs8c13qix4qw587dsk8my9yza2djfw9vkh2zgd2gh1db288d0cf";
  };

  nativeBuildInputs = [ cmake qt5.wrapQtAppsHook unzip ];
  buildInputs = [ qt5.qtbase gcc ];

  cmakeFlags = [ "-DCMAKE_BUILD_TYPE=Release" "-DCMAKE_RUNTIME_OUTPUT_DIRECTORY=$PWD/build/bin"];

  patches = [
    ./resource-path.patch
  ];
  dontApplyPatches = true; # force applied in patchPhase

  configurePhase = ''
    mkdir -p build
    cd build
    cmake ../Source
  '';

  buildPhase = ''
    make
  '';

  patchPhase = ''
    patch -p1 --ignore-whitespace --batch < ${./resource-path.patch}

    sed -i 's/#include <functional>/#include <functional>\n#include <string>/' \
      Source/PokemonRNGSystem/BaseRNGSystem.h
  '';

  installPhase = ''
    mkdir -p $out/bin
    cp GC-pokemon-RNG-manip-assistant $out/bin/
    cp "$src/Source/Resources" -r $out/bin/

    unzip -o ${coloZip} -d $out/bin/
    unzip -o ${xdZip} -d $out/bin/
  '';

  meta = {
    description = "A program to aid RTA speedrunners to manipulate the starters in Pokemon Colosseum and Pokemon XD: Gale of Darkness ";
    license = pkgs.lib.licenses.mit;
    homepage = "https://github.com/aldelaro5/GC-pokemon-RNG-manipulation-assistant";
    maintainers = with stdenv.lib.maintainers; [ ];
  };
}