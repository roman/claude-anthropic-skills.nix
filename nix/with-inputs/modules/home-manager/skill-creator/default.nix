flakeInputs:
{
  config,
  lib,
  pkgs,
  ...
}:

let
  claudeCfg = config.programs.claude-code;
  cfg = config.programs.claude-code.plugins.skill-creator;
in
{
  options.programs.claude-code.plugins.skill-creator = {
    enable = lib.mkEnableOption "skill-creator plugin for Claude Code";

    package = lib.mkOption {
      type = lib.types.package;
      default = flakeInputs.self.packages.${pkgs.system}.claude-anthropic-skills;
      defaultText = lib.literalExpression "pkgs.claude-anthropic-skills";
      description = "The claude-anthropic-skills package to use.";
    };
  };

  config = lib.mkIf (claudeCfg.enable && cfg.enable) {

    # Install the skill-creator from the package output
    home.file.".claude/skills/skill-creator" = {
      source = "${cfg.package}/share/claude/skills/skill-creator";
      recursive = true;
    };

    assertions = [
      {
        assertion = cfg.enable -> (cfg.package != null);
        message = "skill-creator package must be provided when enabled";
      }
    ];

  };

}
