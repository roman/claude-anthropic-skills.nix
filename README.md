# claude-anthropic-skills.nix

Home-manager modules for official Anthropic Claude Code skills.

This flake packages the official Claude Code skills from Anthropic's [skills
repository](https://github.com/anthropics/skills) as Nix derivations and provides
home-manager modules for declarative installation.

---

**Documentation**: [Getting Started](docs/getting-started.md) | [Options Reference](docs/options.md) | [Examples](docs/examples.md)

---

## Why Nix?

Managing Claude Code skills declaratively ensures:

- **Reproducibility**: All Python dependencies pinned and isolated
- **Declarative**: Skills configured alongside your system/user configuration
- **Modular**: Enable only the skills you need
- **Standards-based**: Follows nixDir and home-manager conventions

## Features

- **skill-creator**: Tools for creating new Claude Code skills with proper structure
- **mcp-builder**: Tools for building and testing Model Context Protocol (MCP) servers
- Automatic shebang patching for reproducible script execution

  ## Quick Start

  Add to your flake inputs and enable the desired skills:

```nix
  {
    inputs.claude-anthropic-skills.url = "github:roman/claude-anthropic-skills.nix";

    # In your home-manager configuration
    imports = [
      inputs.claude-anthropic-skills.homeManagerModules.skill-creator
      inputs.claude-anthropic-skills.homeManagerModules.mcp-builder
    ];

    programs.claude-code = {
      enable = true;
      plugins = {
	    skill-creator.enable = true;
	    mcp-builder.enable = true;
      };
    };
}
```

See [Getting Started](docs/getting-started.md) for detailed installation instructions.

## Options Reference

Each skill provides a home-manager module with options under `programs.claude-code.plugins.<skill-name>`.

See the [Options Reference](docs/options.md) for complete documentation.

## Examples

- [Enable specific skills](docs/examples.md#enable-specific-skills)
- [Standalone package usage](docs/examples.md#standalone-package-usage)

## Project Structure

```
.
├── nix/with-inputs/
│   ├── packages/claude-anthropic-skills/    # Package derivation
│   └── modules/home-manager/                # Home-manager modules
│       ├── skill-creator/
│       └── mcp-builder/
└── docs/                                    # Documentation
```

Uses [nixDir](https://github.com/roman/nixDir) for automatic discovery of packages and modules.

## Contributing

Contributions welcome! See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

## Related Projects

- [anthropics/skills](https://github.com/anthropics/skills) - Official Anthropic Claude Code skills
- [nixDir](https://github.com/roman/nixDir) - Directory-based Nix flake conventions
- [home-manager](https://github.com/nix-community/home-manager) - Declarative user environment management

## License

Apache 2.0 (matching upstream skills repository)
