# Options Reference

Complete reference for all configuration options provided by the claude-anthropic-skills home-manager modules.

## Common Options

These options apply to all skill modules.

### programs.claude-code.enable

Enable Claude Code support in home-manager.

**Type**: `boolean`

**Default**: `false`

**Example**:
```nix
programs.claude-code.enable = true;
```

**Note**: This option must be enabled for any skill plugins to work.

---

## skill-creator Module

Home-manager module for the skill-creator skill.

**Import**: `inputs.claude-anthropic-skills.homeManagerModules.skill-creator`

### programs.claude-code.plugins.skill-creator.enable

Enable the skill-creator plugin for Claude Code.

**Type**: `boolean`

**Default**: `false`

**Example**:
```nix
programs.claude-code.plugins.skill-creator.enable = true;
```

**Effect**: When enabled, creates a symlink at `~/.claude/skills/skill-creator` pointing to the skill in the Nix store.

### programs.claude-code.plugins.skill-creator.package

The claude-anthropic-skills package to use for skill-creator.

**Type**: `package`

**Default**: `flakeInputs.self.packages.${pkgs.system}.claude-anthropic-skills`

**Example**:
```nix
programs.claude-code.plugins.skill-creator.package = pkgs.callPackage ./my-custom-skills.nix { };
```

**Use case**: Override this to use a custom or pinned version of the skills package.

---

## mcp-builder Module

Home-manager module for the mcp-builder skill.

**Import**: `inputs.claude-anthropic-skills.homeManagerModules.mcp-builder`

### programs.claude-code.plugins.mcp-builder.enable

Enable the mcp-builder plugin for Claude Code.

**Type**: `boolean`

**Default**: `false`

**Example**:
```nix
programs.claude-code.plugins.mcp-builder.enable = true;
```

**Effect**: When enabled, creates a symlink at `~/.claude/skills/mcp-builder` pointing to the skill in the Nix store.

### programs.claude-code.plugins.mcp-builder.package

The claude-anthropic-skills package to use for mcp-builder.

**Type**: `package`

**Default**: `flakeInputs.self.packages.${pkgs.system}.claude-anthropic-skills`

**Example**:
```nix
programs.claude-code.plugins.mcp-builder.package = pkgs.callPackage ./my-custom-skills.nix { };
```

**Use case**: Override this to use a custom or pinned version of the skills package.

---

## Package Details

Both modules use the same underlying package: `claude-anthropic-skills`.

**Package name**: `claude-anthropic-skills`

**Version**: `0f77e501e6506235956d953cd2d7a2a4aa9ba133` (git commit from anthropics/skills)

**Source**: [https://github.com/anthropics/skills](https://github.com/anthropics/skills)

**Installation paths**:
- skill-creator: `$out/share/claude/skills/skill-creator/`
- mcp-builder: `$out/share/claude/skills/mcp-builder/`

**Dependencies**:
- **skill-creator**: Python 3 with pyyaml
- **mcp-builder**: Python 3 with anthropic, mcp, pydantic, httpx, starlette, and other MCP dependencies

**Platforms**: `all` (tested on x86_64-linux, aarch64-linux, x86_64-darwin, aarch64-darwin)

---

## Module Assertions

Each module includes assertions to validate the configuration:

### skill-creator assertions

1. **Package must be provided when enabled**
   ```
   assertion: cfg.enable -> (cfg.package != null)
   message: "skill-creator package must be provided when enabled"
   ```

### mcp-builder assertions

1. **Package must be provided when enabled**
   ```
   assertion: cfg.enable -> (cfg.package != null)
   message: "mcp-builder package must be provided when enabled"
   ```

---

## Configuration Hierarchy

The module system follows this evaluation order:

1. `programs.claude-code.enable` must be `true`
2. Individual plugin enable options (`programs.claude-code.plugins.<skill>.enable`)
3. Package selection (`programs.claude-code.plugins.<skill>.package`)
4. Home file creation (symlinks to `~/.claude/skills/<skill>`)

---

## Examples by Use Case

### Minimal Configuration

Enable all skills with defaults:

```nix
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

### Selective Skills

Enable only mcp-builder:

```nix
{ inputs, ... }:
{
  imports = [ inputs.claude-anthropic-skills.homeManagerModules.mcp-builder ];

  programs.claude-code = {
    enable = true;
    plugins.mcp-builder.enable = true;
  };
}
```

### Custom Package

Use a custom or modified package:

```nix
{ inputs, pkgs, ... }:
{
  imports = [ inputs.claude-anthropic-skills.homeManagerModules.skill-creator ];

  programs.claude-code = {
    enable = true;
    plugins.skill-creator = {
      enable = true;
      package = pkgs.callPackage ./custom-anthropic-skills.nix {
        # Custom package arguments
      };
    };
  };
}
```

---

## See Also

- [Getting Started Guide](getting-started.md) - Installation and first usage
- [Examples](examples.md) - More comprehensive configuration examples
- [upstream skills documentation](https://github.com/anthropics/skills) - Documentation for each skill's functionality
