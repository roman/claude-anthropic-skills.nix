# Configuration Examples

Practical examples for common use cases with claude-anthropic-skills.

## Enable Specific Skills

### Only skill-creator

If you only need the skill creation tools:

```nix
# home-manager module
{ inputs, ... }:
{
  imports = [
    inputs.claude-anthropic-skills.homeManagerModules.skill-creator
  ];

  programs.claude-code = {
    enable = true;
    plugins.skill-creator.enable = true;
  };
}
```

### Only mcp-builder

If you only need MCP development tools:

```nix
# home-manager module
{ inputs, ... }:
{
  imports = [
    inputs.claude-anthropic-skills.homeManagerModules.mcp-builder
  ];

  programs.claude-code = {
    enable = true;
    plugins.mcp-builder.enable = true;
  };
}
```

### All Skills

Enable everything:

```nix
# home-manager module
{ inputs, ... }:
{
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

---

## Standalone Package Usage

### Build and Inspect

Build the package without home-manager:

```bash
# Build from flake
nix build github:roman/claude-anthropic-skills.nix

# Inspect contents
ls -la result/share/claude/skills/

# Check skill-creator structure
tree result/share/claude/skills/skill-creator/

# Check mcp-builder structure
tree result/share/claude/skills/mcp-builder/
```

### Manual Installation

Install without home-manager (not recommended for daily use):

```bash
# Build the package
nix build github:roman/claude-anthropic-skills.nix

# Create skills directory if needed
mkdir -p ~/.claude/skills

# Copy skills manually
cp -r result/share/claude/skills/skill-creator ~/.claude/skills/
cp -r result/share/claude/skills/mcp-builder ~/.claude/skills/

# Verify scripts are executable
chmod +x ~/.claude/skills/*/scripts/*.py
```

---

## Integration with Other Configurations

### With NixOS

Use in a NixOS configuration via home-manager:

```nix
# /etc/nixos/configuration.nix or flake-based config
{ inputs, ... }:
{
  home-manager.users.myuser = {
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
  };
}
```

### With nix-darwin

Use on macOS with nix-darwin:

```nix
# darwin-configuration.nix or flake-based config
{ inputs, ... }:
{
  home-manager.users.myuser = {
    imports = [
      inputs.claude-anthropic-skills.homeManagerModules.mcp-builder
    ];

    programs.claude-code = {
      enable = true;
      plugins.mcp-builder.enable = true;
    };
  };
}
```

### Standalone home-manager

Use with standalone home-manager (no NixOS/nix-darwin):

```nix
# ~/.config/home-manager/home.nix
{ inputs, ... }:
{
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

---

## Troubleshooting Examples

### Debug Package Build

Inspect the package derivation:

```bash
# Show package attributes
nix eval github:roman/claude-anthropic-skills.nix#packages.x86_64-linux.claude-anthropic-skills.meta

# Show package dependencies
nix-store -q --tree $(nix build github:roman/claude-anthropic-skills.nix --print-out-paths)

# Build with verbose output
nix build github:roman/claude-anthropic-skills.nix -L --show-trace
```

### Verify Module Configuration

Check your configuration evaluates correctly:

```bash
# Dry-run home-manager activation
home-manager build --flake .#myuser

# Show what will be activated
home-manager build --flake .#myuser && \
  nix-store -q --tree ./result
```

### Check Symlink Targets

Verify symlinks point to correct locations:

```bash
# List symlinks with targets
ls -la ~/.claude/skills/

# Check if skills are from Nix store
readlink ~/.claude/skills/skill-creator
readlink ~/.claude/skills/mcp-builder

# Should output paths like:
# /nix/store/...-claude-anthropic-skills-.../share/claude/skills/skill-creator
```

---

## See Also

- [Getting Started](getting-started.md) - Basic installation
- [Options Reference](options.md) - Complete option documentation
- [anthropics/skills](https://github.com/anthropics/skills) - Upstream skill documentation
