# Venue rules file – draft schema

`venues/<venue>/rules.yaml` describes how a venue differs from the base show. The rules engine plugin reads a JSON or Lua conversion of it. This is a **draft**: refine it once the inventory plugin has confirmed the real property names.

```yaml
show: WOT_CLEANUP2
venue: next

roles:                       # one entry per role in docs/conventions.md
  WASH:
    design_count: 6          # the count the effects were tuned for
    fixtures: [101, 102, 103, 104, 105, 106, 107, 108]   # left to right on stage
    type: "Clay Paky Mini-B"
    rows: {LX: [101, 102, 103, 104, 105, 106, 107, 108]}
  SPOT:
    design_count: 6
    fixtures: [201, 202, 203, 204, 205, 206]
    dummies: [204]           # unpatched, keeps mirrored effects even
    centre: 203

group_select:                # what a group selects per unit, all in the unit's grid cell
  STROBE: [1]                # fixture = the fixture, 1 / 2 = its parts .1 / .2; default [fixture]
  BLINDER: [fixture, 1, 2]

groups:                      # what each group family contains at this venue; first match wins
  - match: "WASH (LIN|GRID|XY|SYM|LX)"   # regex (full match) on the group name, NBSP read as a space
    fixtures: role:WASH
    layout: lin              # lin | grid | sym (tools/rig.py group_cells); none = lin
  - match: "SPOT LEFT"
    fixtures: role:SPOT
    side: left               # left / right of the centre column; centre and dummies in neither
    layout: lin
  - match: "WASH FLOOR"
    fixtures: []
  - new: "STROBE ALL"        # a group the show doesn't have yet
    pool_no: 67              # its pool number (not "no": YAML reads no as false)
    fixtures: [role:STROBE, role:BLINDER]
    layout: grid

effects:                     # MAtricks/speed adaptation when a count changes
  - id: wash-width
    role: WASH
    where: {groups: ["WASH XY", "WASH SYM"], matricks: {XGroup: 3, XWings: 2}}
    set: {XGroup: 4}
    speed_scale: 0.75        # old steps / new steps
    apply_speed_to: step_locked   # needs a per-effect tag or a human list

colour_by_role:
  - role: BLINDER
    groups: "BLINDER .*"
    add_line: {preset: 'Preset 4."AMBER"'}   # to every cue part with a BLINDER line
```

The engine's job:
1. Match.
2. Report a diff when dry-running.
3. Apply under one undo.
4. Write a report.

Rules must be idempotent: running them twice changes nothing the second time.
