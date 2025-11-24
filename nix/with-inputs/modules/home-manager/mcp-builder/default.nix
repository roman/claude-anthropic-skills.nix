flakeInputs:
{
  config,
  lib,
  pkgs,
  ...
}:

let
  claudeCfg = config.programs.claude-code;
  cfg = config.programs.claude-code.plugins.mcp-builder;
in
{
  options.programs.claude-code.plugins.mcp-builder = {
    enable = lib.mkEnableOption "mcp-builder plugin for Claude Code";

    package = lib.mkOption {
      type = lib.types.package;
      default = flakeInputs.self.packages.${pkgs.system}.claude-anthropic-skills;
      defaultText = lib.literalExpression "pkgs.claude-anthropic-skills";
      description = "The claude-anthropic-skills package to use.";
    };
  };

  config = lib.mkIf (claudeCfg.enable && cfg.enable) {

    # Install the mcp-builder from the package output
    home.file.".claude/skills/mcp-builder" = {
      source = "${cfg.package}/share/claude/skills/mcp-builder";
      recursive = true;
    };

    assertions = [
      {
        assertion = cfg.enable -> (cfg.package != null);
        message = "mcp-builder package must be provided when enabled";
      }
    ];

  };

}
