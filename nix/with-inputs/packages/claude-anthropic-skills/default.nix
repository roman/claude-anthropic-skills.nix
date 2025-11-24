flakeInputs:
{
  lib,
  stdenv,
  python3,
  fetchFromGitHub,
}:

let
  pyproject = flakeInputs.pyproject;

  src = fetchFromGitHub {
    owner = "anthropics";
    repo = "skills";
    rev = version;
    sha256 = "sha256-/1VLJcPvhOiZOLLdhl7UyTLQjPUsP2XCloAqObex4Fk=";
  };

  skillCreatorPythonEnv = python3.withPackages (ps: [ ps.pyyaml ]);
  version = "0f77e501e6506235956d953cd2d7a2a4aa9ba133";

  mcpBuilderPythonEnv =
    let
      project = pyproject.lib.project.loadRequirementsTxt {
        projectRoot = "${src}/mcp-builder/scripts";
      };
    in
    assert project.validators.validateVersionConstraints { python = python3; } == { };
    (python3.withPackages (project.renderers.withPackages { python = python3; }));

in
stdenv.mkDerivation {
  pname = "claude-anthropic-skills";
  inherit version;

  inherit src;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    # Create output directory structure
    mkdir -p $out/share/claude/skills

    # skill-creator
    cp -r $src/skill-creator $out/share/claude/skills/
    for script in $out/share/claude/skills/skill-creator/scripts/*.py; do
      substituteInPlace $script \
        --replace '#!/usr/bin/env python3' '#!${skillCreatorPythonEnv}/bin/python3'
    done

    # mcp-builder
    cp -r $src/mcp-builder $out/share/claude/skills
    for script in $out/share/claude/skills/mcp-builder/scripts/*.py; do
      substituteInPlace $script \
        --replace '#!/usr/bin/env python3' '#!${mcpBuilderPythonEnv}/bin/python3'
    done

    # TODO: other skills

    runHook postInstall
  '';

  meta = with lib; {
    description = "Skills for claude offered by the Anthropic team";
    license = licenses.asl20;
    platforms = platforms.all;
    maintainers = [ maintainers.roman ];
  };
}
