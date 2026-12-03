# SPDX-FileCopyrightText: 2026 Phosphor Works Team
# SPDX-License-Identifier: LGPL-2.1-or-later
#
# The phosphor-components package: the three QML modules and the catalogs,
# built with the phosphor-libs commit
# cmake/PhosphorComponentsDependencies.cmake pins, whose libraries the package
# includes. The package builds and runs the test suite (phosphor-libs'
# included) in the sandbox, and the flake's `checks.<system>.tests` is the same
# derivation. `withTests = false` builds it with no tests.
{
  lib,
  stdenv,
  fetchurl,
  linkFarm,
  cmake,
  ninja,
  pkg-config,
  qt6,
  kdePackages,
  wayland,
  wayland-scanner,
  vulkan-headers,
  dbus,
  src,
  version,
  withTests ? true,
}:

let
  # The pinned phosphor-libs commit (cmake/PhosphorComponentsDependencies.cmake)
  # and the archives that commit pins in its cmake/PhosphorDependencies.cmake:
  # Luau and jsoncons, and the surface packs its test suite reads. The sandbox
  # has no network, so they are fetched here as fixed-output derivations and
  # handed to CMake as one directory (PHOSPHOR_DEPS_ARCHIVES), each under the
  # FILE name its pin gives it. CMake checks each against the pin's hash again
  # before unpacking it. fetchurl, not fetchFromGitHub: the pin hashes the
  # archive file itself.
  depsArchives = linkFarm "phosphor-components-deps-archives" [
    {
      name = "phosphor-libs-03f78403efbcaf210c7782fd89a7831817b472d4.tar.gz";
      path = fetchurl {
        url = "https://github.com/phosphor-works/phosphor-libs/archive/03f78403efbcaf210c7782fd89a7831817b472d4.tar.gz";
        # sha256 e4067066fa36cb65681f8d9c3d28da44ff8d6f4352c909b70d00c50a4d06fb07
        hash = "sha256-5AZwZvo2y2VoH42cPSjaRP+Nb0NSyQm3DQDFCk0G+wc=";
      };
    }
    {
      name = "luau-0.745.tar.gz";
      path = fetchurl {
        url = "https://github.com/luau-lang/luau/archive/refs/tags/0.745.tar.gz";
        # sha256 53c22773bace6cabbabaead576fbc08d11a0317fce11a3dbf9d027dda6849248
        hash = "sha256-U8Inc7rObKu6uurVdvvAjRGgMX/OEaPb+dAn3aaEkkg=";
      };
    }
    {
      name = "jsoncons-1.10.0.tar.gz";
      path = fetchurl {
        url = "https://github.com/danielaparker/jsoncons/archive/refs/tags/v1.10.0.tar.gz";
        # sha256 c829350a2eece662beb378143e2ab1c1cbb07d703687bf168626665a8a7d8bc1
        hash = "sha256-yCk1Ci7s5mK+s3gUPiqxwcuwfXA2h78WhiZmWop9i8E=";
      };
    }
    {
      name = "phosphor-shader-packs-45011e148981bfdb9ba6990786bbad9009c4bcc1.tar.gz";
      path = fetchurl {
        url = "https://github.com/phosphor-works/phosphor-shader-packs/archive/45011e148981bfdb9ba6990786bbad9009c4bcc1.tar.gz";
        # sha256 2f26ca8acb25fb64600909f95edccbbcf3c149c172a1ce35d37a850bf8c528a2
        hash = "sha256-LybKissl+2RgCQn5XtzLvPPBScFyoc4103qFC/jFKKI=";
      };
    }
  ];
in
stdenv.mkDerivation {
  pname = "phosphor-components";
  inherit version src;

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
    kdePackages.extra-cmake-modules
    wayland-scanner
    # lupdate and lrelease, for the catalogs.
    qt6.qttools
    # Its environment hook collects every Qt input's plugin and QML directories
    # (QtQuick, Controls, Kirigami, each in its own store path) into
    # qtWrapperArgs, which preCheck turns into the test environment.
    qt6.wrapQtAppsHook
  ];

  # A QML module and libraries, no applications to wrap.
  dontWrapQtApps = true;

  buildInputs = [
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtshadertools
    qt6.qtsvg
    qt6.qtwayland
    wayland
    # Qt declares QVulkanInstance only with the Vulkan headers present, and
    # phosphor-surfaces uses it when Qt has Vulkan, as nixpkgs' Qt does.
    vulkan-headers
    # The components draw through Kirigami.
    kdePackages.kirigami
    # phosphor-libs' optional lookups, so it builds the code they switch on.
    kdePackages.kglobalaccel
    kdePackages.plasma-activities
  ];

  # dbus-run-session gives each test a private session bus
  # (phosphor-libs' cmake/PhosphorTestIsolation.cmake).
  nativeCheckInputs = [ dbus ];

  cmakeFlags = [
    "-DCMAKE_BUILD_TYPE=Release"
    "-DBUILD_TESTING=${if withTests then "ON" else "OFF"}"
    "-DPHOSPHOR_DEPS_ARCHIVES=${depsArchives}"
    "-DKDE_INSTALL_QTPLUGINDIR=${placeholder "out"}/${qt6.qtbase.qtPluginPrefix}"
    "-DKDE_INSTALL_QMLDIR=${placeholder "out"}/${qt6.qtbase.qtQmlPrefix}"
  ];

  doCheck = withTests;
  # The tests run uninstalled, from the build tree, so nothing wraps them.
  # nixpkgs' Qt finds QML modules through NIXPKGS_QT6_QML_IMPORT_PATH and
  # plugins through QT_PLUGIN_PATH, and wrapQtAppsHook puts both only into the
  # wrapper arguments of installed programs. Export the same entries here, so
  # the tests that load QtQuick, Controls or Kirigami find them. Then the
  # offscreen platform for the GUI tests, and a writable HOME for the ones the
  # XDG sandbox does not cover.
  preCheck = ''
    for ((i = 0; i + 3 < ''${#qtWrapperArgs[@]}; i++)); do
      if [[ "''${qtWrapperArgs[i]}" == --prefix ]]; then
        case "''${qtWrapperArgs[i + 1]}" in
          NIXPKGS_QT6_QML_IMPORT_PATH | QT_PLUGIN_PATH)
            addToSearchPath "''${qtWrapperArgs[i + 1]}" "''${qtWrapperArgs[i + 3]}"
            ;;
        esac
      fi
    done
    export NIXPKGS_QT6_QML_IMPORT_PATH QT_PLUGIN_PATH
    export QT_QPA_PLATFORM=offscreen
    export HOME="$(mktemp -d)"
    export CTEST_OUTPUT_ON_FAILURE=1
  '';

  meta = {
    description = "QML components shared by the Phosphor apps";
    homepage = "https://github.com/phosphor-works/phosphor-components";
    license = with lib.licenses; [
      lgpl21Plus
      mit
      boost
    ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
}
