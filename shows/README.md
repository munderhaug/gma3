# Local show files (git-ignored)

Show files are large binaries and stay out of git. On the Mac they live in:
- `~/MALightingTechnology/gma3_2.5.1/shared/shows/`
- `~/MALightingTechnology/gma3_2.5.1/shared/backups/`

To inspect a copy offline, put it here and run:

    python3 tools/showfile/gma3show.py summary shows/<file>.show --json shows/<file>.summary.json
