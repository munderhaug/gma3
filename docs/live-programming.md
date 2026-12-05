# Live programming: Claude on the console's session

Status: **draft, not tested yet** (Martin asked for it 2026-12-04). Until the one-time test below has passed, the default rule in `CLAUDE.md` holds: onPC standalone, a copy of the show, never a live console.

## What it is
During a programming session (no show, no rehearsal with an audience), onPC on the Mac joins the console's session as its own user. Claude keeps sending commands to onPC over loopback (`tools/ma3cmd.py`, 127.0.0.1:8000), and onPC passes each change into the session, so it lands in the live show and is visible on the console at once. Nothing is sent over the network to the console itself.

```
Claude ──OSC loopback──▶ onPC (user CLAUDE, in session) ──MA-Net──▶ console (master, user Martin)
                           │
                           └─ plugin reports ─▶ ~/MALightingTechnology/gma3_library/ma3-show-tools/
```

## When it is allowed
All of these, every time:
- [ ] Martin says in the chat that this is a live programming session. A permission from an earlier session does not carry over.
- [ ] No show and no rehearsal with an audience.
- [ ] The show is saved on the console just before Claude's first apply (Martin), so there is a way back besides Oops.
- [ ] Closed network: a cable or Martin's own switch, no venue network or Wi-Fi.
- [ ] onPC is logged in as the user **CLAUDE**, not as Martin's user.

## One-time setup on the console
1. Create a user **CLAUDE** with its own user profile (Menu → User Configuration → Users). Its own programmer, selection and Oops then never touch Martin's.
2. Set onPC to the console's software version (2.5.1.1 today). A session needs the same version.
3. In the show, add an OSC line (Menu → In & Out → OSC): Interface lo0, Destination IP 127.0.0.1, port 8000, no prefix, Receive and Receive Command **on**. In a session onPC uses the show's OSC settings, so this line lives in the show; check which station runs it (step 4 of the test).
4. Check that `WOT_Tools` is in the show's plugin pool (slot 4) with Installed = Yes, so onPC loads `WOT_Tools.lua` from the Mac's library.
5. Save the show.

## One-time test (about 15 minutes)
1. Mac and console on the closed network, network enabled in onPC (Leave Session is not what is wanted here; see `CLAUDE.md`, Standalone).
2. onPC joins the console's session; log in as CLAUDE.
3. `lsof -nP -iUDP:8000`: onPC must listen on port 8000.
4. Claude sends a harmless read-only run and waits for its report:
   `python3 tools/ma3cmd.py 'ReloadAllPlugins' 'Plugin "WOT_Tools" "help"' --wait 'ma3-show-tools/WOT_tools_help_*.json'` (`help` only lists the tools and reads the show status; it changes nothing)
   - Report written on the Mac: commands and plugins work through onPC in the session. Go on.
   - No report: check onPC's System Monitor; it is either the OSC line (step 3 of the setup) or the plugin file (step 4). Write down what was wrong here.
5. Check that the console does **not** receive OSC from the Mac directly (the console's own OSC lines must not listen on the closed network unless Martin wants that).
6. Test Oops: Claude sends one harmless change under an undo (for example a group label and back), then `Oops` through onPC as CLAUDE. Check on the console that it is back, and that Martin's own Oops list did not change.
7. Write the result in this file (date, what worked, what had to change) and in `CLAUDE.md`.

## Rules while live
- Everything from `CLAUDE.md` still holds: `DRY_RUN` by default, a dry run before every apply, one undo per apply (`CreateUndo` + `Cmd(cmd, undo)`), a JSON report for every run, Confirm in onPC before an apply.
- Say which commands are sent before sending them, and ask before every apply: Martin's yes in the chat, then his OK in onPC's Confirm dialog.
- **Oops is per user.** Martin's Oops on the console does not undo Claude's run. To take a run back, Claude sends `Oops` through onPC (user CLAUDE), or Martin presses Oops in onPC.
- Selection and programmer: tools that select or load cues (`cuelit`, `strobes`, `fxform`) work in user CLAUDE's programmer and end with `ClearAll`. They don't touch Martin's programmer, but values Claude puts in its programmer are output on stage while they are there. Keep that in mind when the rig is live.
- Plugins that yield stall while onPC is in the background (`CLAUDE.md`). Keep onPC visible, never resend a run that hasn't reported.
- One writer at a time: Claude does not apply while Martin is storing in the same sequence or group.
- At the end: turn Receive Command off, leave the session.

## Not covered
- Claude sending OSC straight to the console's IP. `tools/ma3cmd.py` refuses any host but loopback, and that stays.
- Anything during a show.
