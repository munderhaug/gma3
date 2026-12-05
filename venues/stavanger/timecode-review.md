# Timecode review: empty cues, natural additions, improvements (2026-12-05)

Read-only review of `WOT_Stavanger_26-4`. **Nothing was changed in onPC.** No commands were sent to it.

## Method
- **Sources:** today's reports (structure 163400, inventory 163450, stored 163401, colourtable 165748).
- **Event table:** every timecode event joined with the cue it fires.
- **Analysis:** 7 analysts (one per song, plus 3 improvement lenses), each checked by an adversarial verifier. A completeness critic ran last.
- **Re-checks:** the main claims were re-checked by hand against the raw JSON.
- **Scope:** timecodes 1–4. The old ones (7, 8, 17, 38, 41) are out of scope, but were used as evidence of intent.

## Short answer
- **Timecode markers:** none. All "marks" are main-sequence Go+ events.
- **Empty main cues:** 67 of the main-sequence Go+ events fire an empty cue (no lines, no stored values, no command).
  - **Section markers (fine):** most are carried by a sub-sequence that starts at the same moment.
  - **Truly dead:** 33. Nothing changes at the mark. 17 of them are GUILTY FINALE [08] cues 26–42.
- **Empty sub-sequences:** 3 that the timecode fires: 248, 593 and 597 (48 hits that show nothing).
- **Base show:** every empty cue and empty sub was already empty there. Our tools didn't cause any of it.

| Song (TC) | Empty cues fired | Dead (no change) |
| --- | --- | --- |
| NORSK CABARET DEL1 [01] (1) | 13 | 17, 26, 27, 28, 29 |
| NORSK CABARET DEL2 [01] (2) | 16 | 3, 4, 5, 7, 8, 9, 10, 12, 22 (7–9 only nominally carried, see B2) |
| SYNTH WAVE [07] (3) | 13 | 25 (32: low) |
| GUILTY FINALE [08] (4) | 25 | 26–42 (8:01 → end, 6:16) |

---

## A. Bugs found on the way (fix first)

### A1. GUILTY FINALE [08]: `FREESTYLA INTRO STROBE 1 [08]` (699) is never switched off ★
- **Evidence:** the track has only Go+ Cue 1 'FULL SHUTTER' at 0:34.200 and Go+ Cue 2 'RND' at 0:35.040, and no Off. Every other sub in the four songs ends with an Off, except 196 (harmless, it follows to 0).
- **Why it matters:** 699 is HTP, as is the main sequence 104, so it can't be pulled down.
  - The spots stay at SPOT LIN 100 / RND FAST from 0:35 to the end of the song.
  - The spot dimmer 0 in BREAK 7 (2:27), cue 16, BREAK 18 (5:47) and BREAK 22 (6:58) does nothing.
  - It masks 697 FADE UP FREESTYLA, 704 STROBE2 FREESTYLA and the HTP spot phasers.
  - Through LTP, it keeps the spot shutter at SHUTTER MED until cue 19 (5:51).
  - It has no executor, so it can't be killed by hand. Only the next START_SONG or OFF TC stops it.
- **Old show:** the same moment in TC 8 was PERK 1/PERK 2, switched off within 1 s (0:33.859–0:34.797).
- **Fix:** an Off on track 699 at about 0:35.1–0:36, by ear. Then check whether the spots should be SHUTTER OPEN from 0:35 to 5:51.
- **onPC check first:** cues 1 and 2 of 699 have RELEASE Yes, and that flag is not checked. Play from 2:20 and see whether the spots go dark in BREAK at 2:27.258.

### A2. HTP phasers that the main sequence masks at 100 %
- **CHORUS CRAZY [08] (710):** both CRAZY choruses (cues 9 and 11). WASH LIN 100 from cue 6/8 masks the wash Sine, and 699 masks the spot Sine. The verse phaser DIM1 CRAZY (709) has the same line but is Swap, and it shows.
- **FEM FINE PRE CHORUS 2 [01] (249):** PRE CHORUS 2 and CHORUS 2 in DEL2 (2:27–2:54). SPOT LIN 100 from cue 1 masks it.
- **Everything else:** every other dimmer phaser in the four songs is Swap. These two are the only masked ones (scan of all four TCs).
- **Fix:** Priority Swap on 710 and 249. Note that with Swap, their Off fades go back UP to the main's 100. So if cue 10 FADE DOWN (104) or cue 9 FADE DOWN (102) should actually go down, the main cue needs a dimmer line. Watch it once in onPC.

### A3. DEL2 intro spots: CTO (1/2) changed to WHITE by hand
- **Evidence:** Seq 102 cue 1 line 4 was `[3 'SPOT LIN'/14 'CTO (1/2)']` in every inventory up to 12-04 14:43. Now it is `[3 'SPOT LIN'/1 'WHITE']`.
- **Why it matters:** WHITE has no Viper values, so DEL2 has no working spot colour line at all now. Our tools never touched 102.
- **Ask Martin:** was this on purpose?
  - **Yes:** the WHITE re-store (with Viper) fixes it.
  - **No:** `Assign Preset 4.14 At Sequence 102 Cue 1 Part 0.4`.

### A4. Where the known WHITE 4.1 gap shows in the songs (until Martin re-stores it with Mini-B + Viper)
- **INTRO DRUMS FAST [01] (192):** 21 hits, 0:08–1:40. The washes flash RED.
- **FYFAEN FLICKER STROBE (198):** the spots stay CTO (1/2).
- **DEL2:** see A3.
- **SYNTH WAVE cue 16 SANG 3:** the spots stay CTO (1/2) from 5:13 to 10:55.
- **SYNTH WAVE cue 7 BREAK/BLACK:** the 0.75 s RND wash flash stays RED.
- **BUMP1 KEYS SANG 3 [07] (589):** 63 hits. The washes flash CYAN.
- **GUILTY FINALE [08]:** uses no WHITE.

---

## B. Natural additions (dead marks), strongest first

### B1. GUILTY FINALE [08] cues 26–42: MAKING MY WAY and OUT OF LOVE have no timecode content ★
- **What's dark:** 17 empty cues from 8:01.881 to 14:17.747. No sub event after 7:44.317. Only 699 lights anything (A1).
- **The old block had content here:** old TC 8 / seq 107 fires the same sections within 0.1–2 s (e.g. `45 NY SANG` 8:10.420 against 27 MAKING MY WAY 8:08.716, `62 CHORUS` 13:46.608 against 39 CHORUS 13:46.614). Its cues 42/43/50/52/59 held stored looks. **The [08] port looks unfinished:** subs exist for the first four songs only.
- **Busking:** page 14 has 43 busking executors, and cue 16 is called 'MANUELL BLINDER', so this may be busked on purpose.
- **Question for Martin:** is this busked?
- **If it should run from timecode:**
  - **Read old 107 first (read-only):** its cues 42/43/50/52/59 hold the looks for these songs.
  - **Song start (cues 27, 32):** colour, position and `Master 3."SONG" At BPM <n>`, like cue 12.
  - **VERSE 28:** the lines of cue 14.
  - **BREAK 33, 38:** the lines of cue 22.
  - **Choruses 30/35/39:** a TC On/Off of an existing phaser pair (CHORUS CRAZY or CIRCLE1 + DIM1 LETS GET).
  - **Builds 34/37:** FADE UP FREESTYLA.
  - **END STROBES 40:** STROBE1 SHE BANGS (721) or the cue 20 STROBE LIN RND line.
  - **END 41:** blackout. Today that needs only the 699 Off.
- **ENDING STROBES (cue 25, 7:46):** it holds only SHUTTER OPEN lines and has no strobe source. Same fix as END STROBES.

### B2. DEL2 FEM FINE: 84 s of one static look ★
- **What's dark:** cues 3 PRE-CHORUS, 4 CHORUS and 5 FADE DOWN (1:09–1:47). No event on any track, and the cue 2 Verse look holds from 0:23 to 1:47.
- **Pattern to copy:** PRE CHORUS 2 has its own sub, 249.
- **Suggestion:**
  - Fire 249 also at PRE-CHORUS 1: On at 1:09.1, Off at about 1:42 (after A2).
  - Program CHORUS once (cue 4) and copy it to cue 8. The song has no chorus material yet, so this is Martin's design.
  - Give FADE DOWN (5 and 9) a real dimmer change.
- **HITS (cue 10, 3:01.6):** has no hit. Use FREAG STROBES (252, First Cue) or a blinder hit like cue 23. Don't add hits on 256: they shift its 4:21 steps.
- **BUILD END (cue 12):** the build sub stops just before it. Option: BUILD CHASE 2 (246) On/Off from 3:38.84 to 3:44.43.

### B3. DEL1 second pass of DANS PÅ BORDET: cues 26–29 empty, 61.5 s ★
- **What's dark:** 26 BUILD, 27 FADE UP, 28 BREAK and 29 CHORUS are empty. The first pass (cues 20–23) has nearly the same section lengths and is programmed.
- **Visible faults:**
  - The spots never fade up for chorus 2. They stay on II STAGE with no RND MED generator.
  - The washes pop to full twice: 4:07.2–4:09.2, when the Swap BUILD goes Off and the BREAK has no WASH LIN 0, and 4:38.5–4:39.8, when CHORUS DANS goes Off before END.
- **Suggestion:**
  - Put the lines of 20 → 26, 21 → 27 (keep FADEX 7/3), 22 → 28 (RND MED + WASH LIN 0) and 23 → 29.
  - `WASH LIN 0` must be in cue 28. It covers both pops.
  - Copying onto an existing cue isn't verified: probe it first, or use Append + Assign (the generator line needs a probe).
- **END NY SANG (cue 17, 2:17.5):** empty, and the washes pop to full RED for 2.2 s. Add `[1 'WASH LIN'/1 '0']` with a fade of about 1 s, as cue 30 END has.

### B4. SYNTH WAVE [07]: two empty bumps and the song-4 chorus
- **SYNTH BUMP SANG 4 (597): strong.** It is fired 34 times in the song-4 verse (8:44–9:14), and its cue is empty. The old TC 7 put SNARE 3 [07] (632: `[27 'STROBE XY'/11 '100']`) on the same hits. Put that line in 597 before 632 is archived.
- **BUMP3 KEYS SANG 3 [07] (593): medium.** 12 hits in the song-3 chorus (6:22–6:48), and its cue is empty. The VDOs are free there (0 from cue 15.1 to cue 26), and the spots are already at 100. Natural content: 4 cues of `[25 'PLATE XY'/11 '100']` by column (as KEY BUMPS [07]), Next Cue + Wrap.
- **CHORUS (cue 25, song 4, 9:18–9:36): medium.** No event on any track for 21.5 s. Options:
  - WASH LIN 100, as the song-5 chorus has.
  - SANG5 CHOURS [07] On/Off.
  - Leave it if VOKAL means "keep it still". The old TC 7 was empty here too.
- **Strobe fills before sections: medium.** Songs 1–3 kept the old STROBE TOMS fills (574), but the six in songs 4–5 were not ported. Add 574 On/Off pairs at about 9:54.5, 10:10.0, 10:53.6, 12:59.5, 13:22.0 and 13:44.8, by ear. 574 is First Cue, so this is safe.
- **Low:**
  - Cue 32 VERSE (song 5) shows no change at its mark.
  - The old blinder snare layer (628/631) has no counterpart in SANG 2 intro, SANG 3 intro or WONT YOU SHOW.

### B5. Smaller, by eye
- **DEL2 CRAZY (cue 22):** its sub 248 CRAZY FREDAG [01] is empty. Use a random strobe like 252, or 711 STROBE2 CRAZY.
- **GUILTY CRAZY chorus 1:** it lacks the end-of-chorus strobe fill that chorus 2 has. Add 711 On/Off at about 3:11.2–3:12.2.
- **DEL1 ROLIG / FADE UP (cues 13/15):** the washes sit at static full from 1:24 to 2:19.
- **DEL2 end of FREDAG verse 1:** the washes snap to full for about 5 s (251 Off at 4:46.3, 247 On at 4:51.2). It may be the intended lift.
- **DEL2 after END:** the washes stay at 20 %. It may be the walk-off light.
- **DEL2 FREDAG spots:** dark through INTRO ARTISTER and BUILD.

---

## C. Other improvements

### C1. Next Cue bumps don't start on cue 1 at the next show
- **Cause:** the bumps are fired Go+/Off with Next Cue + Wrap. START_SONG only switches them Off, and Off keeps the pointer (manual 2.5, `cue_sequence_settings.html`). So when the hit count isn't a multiple of the cue count, the next show starts mid-cycle. Rotation across phrases inside a run is the design (`bumps.md`); only the start point moves.
- **Most visible:**
  - 598 INTRO BUMPS SANG 4 [07]: outside-in, 109 hits on 8 cues. The first hit lands on 101, 106, 102, 105… show by show.
  - 199 PRE INTRO BUMPS [01]: every other show starts in the right half.
  - 720 BUMP2 SHE BANGS [08]: 10 hits on 12 cues.
  - 723 INTRO BUMP LETS GET [08]: 33 on 13.
- **Mild:** 201, 206, 576 and 577.
- **New since Stavanger:** 589 BUMP1 KEYS SANG 3 [07]. 3 cues became 4, and its hits come as 3-hit KEYS figures. The figures now play 1-2-3, 4-1-2, 3-4-1… inside every show, not only between shows. **Martin decides:** back to 3 steps (centre / middle pairs / outer, X1 / X2+X3 / X4), or a reset per figure.
- **Fix (by hand in the timecode editor):** make the first event of each of these tracks a `Top`, as CHORUS BUMPS DANS [01] does at 3:07.779, or give it the destination Cue 1, as 699 does.
- **Alternative to probe:** `Load Sequence <n> Cue 1` in the song macro after START_SONG. The show already uses Load (macro 121 GO LOADED).
- **Related:**
  - CHORUS BUMPS DANS [01] (203): chorus 2 starts with On, not Top, so it opens on the centre pair. Change the 4:11.150 event to Top.
  - A key press on a page 11 bump during the timecode (194, 199, 201, 203, 206) also shifts its later hits.
- **Test first:** the pointer surviving Off is documented. Whether it survives a show load is not.

### C2. Tempo and rehearsal
- **SYNTH WAVE [07] tempo:** it gets its tempo (126) only from macro 3 line 4, while GUILTY sets its own tempo in cue 0.5. Any other start leaves SONG at 132 (after GUILTY): e.g. OLD START SONG or On Timecode by hand. Put `Master 3."SONG" At BPM 126` in Seq 103 cue 0.5 as a part command.
- **ASSERTPREVEVENTS:** it is No on TC 1–4, and Yes on the copies 17/41.
  - **Mid-song jumps:** if the playback jumps mid-song, earlier events don't run. In GUILTY, SONG stays at 160 instead of 132/103.
  - **Test:** after Q1, set Yes on TC 4 in the test copy and chase in at about 4:30.

### C3. Macros and executors
- **OFFSET TC (macro 31):** it writes one offset into all 9 timecodes, wiping the per-song LTC hours (0:59:59:22, 1:14:59:23, 6:59:59:22, 7:59:59:22). Delete it or mark it as dangerous, and note the four offsets in the checklist.
- **ViewButton 1.220:** it runs OLD START SONG (macro 51), not START_SONG. That macro switches off every sequence (COLORSTACKROW, BLINDER DIM, HAZE…), doesn't jump to cue .5 and sets no BPM. Check what the button is.
- **SONG-TEMPLATE (macro 36):** it points at a data pool "SONGS" and at DataPool 3, which hold no macros. Use the form of macros 1–4.
- **Page 14:** COL STR G3 (14.106) is not FIX; its neighbours are. BLIND L/R (5122) and COL STR L/R (5088) still have no executor. This updates Q2.
- **Fixed slots on two pages:** 295 (page 11 'Sequence 2', page 14 STROBE-RND) and 315 (page 12 BL, page 14 SAL).
- **INTRO TRUMPET BUMP (194):** on two executors (11.331 and 11.433). Remove one.

### C4. Timing (by eye)
- **AVSLUTNING (103 cue 15):** a 5 s fade-in, but 15.1 turns it off after 3 s, so the blinders peak at about 60 %. Fix: a 5 s delay on 15.1.
- **Soft bump hits:** 598 and 199/206/570 have cue fades of 0.5 s or 0.25 s, while each timecode flash lasts 0.1 s. Peak about 20 % (598) or 40 %. Other bumps have fade 0, so it is probably deliberate.
- **GUILTY Swap at 9:38–9:40:** a recorded Swap on 574 at the FADE HIGH peak. It looks deliberate; keep it.
- **Group 5 on PIANO SLOW CHASE (207):** it runs Group 5 on the 6-column SPOT XY, so the dummy takes one fifth of the cycle. The run is only 2.2 s.

### C5. Clean-up for B4/B6
- **Old-only sequences:** 628–637 and 659–668 are fired only by the old timecodes 7/8/41. Add them to the B4 archive list.
- **CLAP 1 [07]:** fired only by old TC 7, but `rules.yaml` (blinder-plate-columns) still targets it.
- **Duplicate events:** stacked On/Off duplicates on 192 (0:15–0:20) and 198 (1:32). Harmless.
- **Names:**
  - TC 2 track 1 is called 'NORSK CABARET DEL1 [02]' but targets 102.
  - Seq 103 cue 22 'INTRO SANG 3' opens song 4.
  - Wrong or missing song tags: 590 `[01]` (is [07]), 701 `[01]` (is [08]), 597 (no tag).
  - Typos: 702 FREESTYLYA, 602 CHOURS, 251 FREAD.
  - The repo's own tools look up 251 and others by name (`WOT_Tools.lua` TEMPO_SEQUENCES), so rename there too.
- **SANG 4 STROBES [07] (600):** cue 2 is empty and never reached. Harmless.

## Checked and fine
- **Lines:** no disabled lines in fired cues. No fired line points at an empty group.
- **Failed cooks:** only WHITE (A4) and the known VDO-parent GroupPartlyCooked.
- **Unfired main cues:** every one is explained: 0.5 by START_SONG, plus the follow cues 14.1, 25, 7.5 and 15.1.
- **Event hygiene:** no Off without On. No events past END, apart from TC 4 cue 42, which sits on the last frame and is empty.
- **Colour per role:** every VDO hit carries WARMWHITE.
- **PLATE / LEDPAR STAGE / Atomic plates:** no timecode lines, but they are busked from the song pages and the colour picker. That is by design, so not a gap.

## onPC checks before acting (Martin)
1. **699 (A1):** do the spots go dark at 2:27.258 in GUILTY?
2. **Next Cue pointer (C1):** does it survive START_SONG and a show reload? Go+/Off 598 three times, run macro 3, then Go+ 598: expect cue 4.
3. **Copy onto an existing cue:** probe `Copy … At Sequence <n> Cue <existing> /Merge` on the test copy before any B3/B2 copy.
4. **Swap on 710/249:** watch both choruses before and after.

Scratch data: `/private/tmp/claude-501/s/699165124096/scratchpad/tc/` (tc_table.json, song_tc1-4.json, analysis scripts).
