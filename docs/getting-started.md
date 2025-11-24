# Getting Started

This guide will help you install and configure Anthropic Claude Code skills using Nix and home-manager.

## Prerequisites

- Nix with flakes enabled
- home-manager configured in your system
- Claude Code installed and configured

## Installation

### 1. Add to Flake Inputs

Add `claude-anthropic-skills` to your flake inputs:

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    home-manager.url = "github:nix-community/home-manager";
    claude-anthropic-skills.url = "github:roman/claude-anthropic-skills.nix";
  };
}
```

### 2. Import Desired Modules

In your home-manager configuration, import the modules for the skills you want:

```nix
{ inputs, ... }:
{
  imports = [
    inputs.claude-anthropic-skills.homeManagerModules.skill-creator
    inputs.claude-anthropic-skills.homeManagerModules.mcp-builder
  ];
}
```

### 3. Enable Claude Code and Skills

Configure Claude Code and enable the desired skills:

```nix
{
  programs.claude-code = {
    enable = true;

    plugins = {
      skill-creator.enable = true;
      mcp-builder.enable = true;
    };
  };
}
```

### 4. Apply Configuration

Activate your home-manager configuration:

```bash
home-manager switch
```

## Verification

After applying your configuration, verify the skills are installed:

```bash
# Check that skills directory exists
ls -la ~/.claude/skills/

# You should see:
# skill-creator -> /nix/store/.../share/claude/skills/skill-creator
# mcp-builder -> /nix/store/.../share/claude/skills/mcp-builder

# Verify Python scripts have correct shebangs
head -1 ~/.claude/skills/skill-creator/scripts/*.py
head -1 ~/.claude/skills/mcp-builder/scripts/*.py
```

The shebangs should point to `/nix/store/...` paths (not `/usr/bin/env python3`).

## First Usage

### Using skill-creator

The skill-creator provides tools for initializing new Claude skills:

```bash
# Navigate to where you want to create a skill
cd ~/Projects

# Run the skill initialization script
~/.claude/skills/skill-creator/scripts/init_skill.py my-new-skill
```

### Using mcp-builder

The mcp-builder provides tools for working with Model Context Protocol servers:

```bash
# Check MCP connections
~/.claude/skills/mcp-builder/scripts/connections.py

# Evaluate MCP servers
~/.claude/skills/mcp-builder/scripts/evaluation.py
```

## What's Next?

- Read the [Options Reference](options.md) to learn about available configuration options
- Check out [Examples](examples.md) for more advanced configurations
- Visit the [upstream skills repository](https://github.com/anthropics/skills) for skill-specific documentation

## Troubleshooting

### Skills not appearing in ~/.claude/skills/

**Check that home-manager applied successfully:**
```bash
home-manager generations
```

**Verify the symlinks were created:**
```bash
ls -la ~/.claude/skills/
```

If symlinks are missing, ensure:
1. `programs.claude-code.enable = true` is set
2. The specific skill plugins are enabled
3. You've run `home-manager switch`

### Python import errors when running scripts

The skills use isolated Python environments from the Nix store. If you see import errors:

1. Check that the script shebangs point to Nix store paths (not system Python)
2. Verify the package built successfully: `nix build github:roman/claude-anthropic-skills.nix`
3. Check that all dependencies are included in the package derivation

### Module import errors

If you get errors like "attribute 'homeManagerModules' missing":

1. Ensure you're using a recent version of nixDir that supports modules
2. Verify flake inputs are up to date: `nix flake update`
3. Check that the module path in imports is correct

### Build failures on macOS

On macOS, ensure:
1. Xcode Command Line Tools are installed: `xcode-select --install`
2. Your Nix installation is multi-user (recommended for macOS)
3. All Python dependencies support your platform (aarch64-darwin or x86_64-darwin)
