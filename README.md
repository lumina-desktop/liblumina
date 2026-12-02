# liblumina

liblumina is the library used by the Lumina desktop and by the Lumina programs. The programs that are built from their own repositories (lumina-terminal, lumina-photo, lumina-fm2, lumina-sudo) need it installed before they can be built.

This repository is a temporary home for the library. It exists so that the programs can be built and tested before the Lumina desktop repository is published. The library will move to its permanent repository later.

The license is the 3-clause BSD license. Refer to the `LICENSE` file.

## What is installed

| Item | Location under the install prefix |
| --- | --- |
| Static library `liblumina.a` | `lib/` |
| Headers | `include/liblumina/` |
| CMake package `LibLumina` | `lib/cmake/LibLumina/` |

The library is static. Each program holds the copy it was built with, so there is no runtime package to install and an update of the library never breaks a program that is already installed. To get a library change into a program, build the program again.

## Requirements

| Item | Version |
| --- | --- |
| C++ compiler | C++17 |
| CMake | 3.16 or later |
| Qt6 | 6.5 or later: Concurrent, Core, Core5Compat, Gui, MultimediaWidgets, Svg, Widgets |

Packages by system:

| System | Packages |
| --- | --- |
| Arch Linux | `cmake qt6-base qt6-multimedia qt6-svg qt6-5compat` |
| Debian, Ubuntu | `cmake g++ qt6-base-dev qt6-multimedia-dev qt6-svg-dev qt6-5compat-dev` |
| FreeBSD | `cmake qt6-base qt6-multimedia qt6-svg qt6-5compat` |

## Build and install

Run these commands in the directory of this repository:

```
cmake -S . -B build -DCMAKE_INSTALL_PREFIX=/usr/local
cmake --build build -j
sudo cmake --install build
```

On FreeBSD, use `doas` in place of `sudo` if that is what your system has.

### Install without administrator rights

The library can be installed in any directory. This example uses `$HOME/lumina-dev`:

```
cmake -S . -B build -DCMAKE_INSTALL_PREFIX=$HOME/lumina-dev
cmake --build build -j
cmake --install build
```

### Install with the script

`dev-install.sh` does the build and the install in one step. Without an argument it installs the library in `$HOME/lumina-dev`, which is where the `dev-install.sh` scripts of the Lumina programs look for it:

```
./dev-install.sh
```

To use a different prefix, give it as the argument, for example `./dev-install.sh /usr/local`. The script uses `sudo` or `doas` for the install step only when you cannot write to the prefix. The build directory is `$HOME/build/liblumina-install`.

## Build a program with the library

A program finds the library through its CMake package. Give the install prefix of the library with `CMAKE_PREFIX_PATH`:

```
cmake -S <program source directory> -B build -DCMAKE_PREFIX_PATH=/usr/local
cmake --build build -j
sudo cmake --install build
```

If the library is in `$HOME/lumina-dev`, use `-DCMAKE_PREFIX_PATH=$HOME/lumina-dev`.

In the `CMakeLists.txt` of a program:

```
find_package(LibLumina 6.0 REQUIRED)
target_link_libraries(<program> PRIVATE libLumina ${QT}::Widgets)
```

The package also sets the common build settings of the Lumina projects (C++17, AUTOMOC, AUTOUIC, the install directories, the variables `QT` and `QT_MIN_VERSION`) and gives the function `lumina_add_manpage()`. Refer to `cmake/LuminaBuild.cmake`.

## Options

| Option | Default | Meaning |
| --- | --- | --- |
| `CMAKE_INSTALL_PREFIX` | `/usr/local` | Install prefix. It also sets the data directory that the library reads, `<prefix>/share`. |
| `L_ETCDIR` | `<prefix>/etc` | Directory of the global configuration files of Lumina. |

## Remove

`cmake --install` writes the list of installed files to `build/install_manifest.txt`. To remove the library, delete the files in that list.
