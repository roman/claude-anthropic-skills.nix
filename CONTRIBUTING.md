# Contributing

Thank you for considering contributing to claude-anthropic-skills.nix!

## How to Contribute

### Reporting Issues

- Check existing issues before creating a new one
- Include your Nix version, platform (OS and architecture), and home-manager version
- Provide reproduction steps if reporting a bug
- For feature requests, explain the use case and motivation

### Pull Requests

1. Fork the repository
2. Create a feature branch from `main`
3. Make your changes
4. Test on at least one platform (Linux or macOS)
5. Update documentation if needed
6. Submit a pull request

## Development Setup

### Building Locally

```bash
# Clone the repository
git clone https://github.com/roman/claude-anthropic-skills.nix
cd claude-anthropic-skills.nix

# Build the package
nix build

# Verify package output
ls -la result/share/claude/skills/

# Check available modules
nix eval .#homeManagerModules --apply builtins.attrNames
```

### Testing Changes

```bash
# Test package build
nix build -L

# Test with different nixpkgs versions
nix build --override-input nixpkgs github:NixOS/nixpkgs/nixos-24.11

# Test module evaluation
nix eval .#homeManagerModules.skill-creator
nix eval .#homeManagerModules.mcp-builder

# Test in a home-manager configuration
home-manager build --flake .#test
```

## Code Style

### Nix Code

- Use 2-space indentation (no tabs)
- Follow nixpkgs style conventions
- Use meaningful variable names
- Add comments for non-obvious logic
- Keep derivations simple and maintainable

### Module Options

- Provide clear descriptions for all options
- Use appropriate types (`types.bool`, `types.package`, etc.)
- Include default values when sensible
- Add assertions to validate configuration

### Documentation

- Keep README.md concise (< 200 lines)
- Use progressive disclosure - simple things simple, complex things possible
- Provide working, tested examples
- Update all relevant docs when changing behavior
- Follow markdown conventions (use `**bold**`, not ALL CAPS)

## Adding New Skills

To add a new skill from the upstream anthropics/skills repository:

### 1. Update Package Derivation

Edit `nix/with-inputs/packages/claude-anthropic-skills/default.nix`:

```nix
# Add Python environment for the new skill
newSkillPythonEnv = python3.withPackages (ps: [
  # List dependencies
  ps.somepackage
]);

# In installPhase, add:
cp -r $src/new-skill $out/share/claude/skills
for script in $out/share/claude/skills/new-skill/scripts/*.py; do
  substituteInPlace $script \
    --replace '#!/usr/bin/env python3' '#!${newSkillPythonEnv}/bin/python3'
done
```

### 2. Create Home-Manager Module

Create `nix/with-inputs/modules/home-manager/new-skill/default.nix`:

```nix
flakeInputs:
{ config, lib, pkgs, ... }:
let
  claudeCfg = config.programs.claude-code;
  cfg = config.programs.claude-code.plugins.new-skill;
in
{
  options.programs.claude-code.plugins.new-skill = {
    enable = lib.mkEnableOption "new-skill plugin for Claude Code";
    package = lib.mkOption {
      type = lib.types.package;
      default = flakeInputs.self.packages.${pkgs.system}.claude-anthropic-skills;
      defaultText = lib.literalExpression "pkgs.claude-anthropic-skills";
      description = "The claude-anthropic-skills package to use.";
    };
  };

  config = lib.mkIf (claudeCfg.enable && cfg.enable) {
    home.file.".claude/skills/new-skill" = {
      source = "${cfg.package}/share/claude/skills/new-skill";
      recursive = true;
    };

    assertions = [{
      assertion = cfg.enable -> (cfg.package != null);
      message = "new-skill package must be provided when enabled";
    }];
  };
}
```

### 3. Update Documentation

- Add the skill to README.md features list
- Document the module in `docs/options.md`
- Add usage examples to `docs/examples.md`
- Update `docs/getting-started.md` if installation changes

### 4. Test

```bash
# Build package
nix build

# Verify new skill is included
ls -la result/share/claude/skills/new-skill/

# Test module
nix eval .#homeManagerModules.new-skill

# Test in home-manager config
```

## Updating Upstream Skills

To update to a newer version of anthropics/skills:

1. Find the commit hash from [anthropics/skills](https://github.com/anthropics/skills)
2. Update `version` and `sha256` in the package derivation
3. Get correct hash by building with a fake hash first
4. Test that all skills still build correctly
5. Update version references in documentation

## Review Process

- PRs require review before merging
- Maintainers will test on multiple platforms when possible
- CI checks must pass (when configured)
- Documentation must be updated for user-facing changes
- Breaking changes require clear communication

## Questions?

- Open an issue for general questions
- Check the [discussions](https://github.com/roman/claude-anthropic-skills.nix/discussions) for community support
- Refer to [Getting Started](docs/getting-started.md) for usage help

## License

By contributing, you agree that your contributions will be licensed under the Apache 2.0 License.
