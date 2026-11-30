# Contributing

Thanks for helping. The scripts stay small, readable and dependency-free (Bash + ffmpeg).

## Rules for scripts

- Plain Bash that runs on the **bash 3.2 of macOS**: no associative arrays, no `mapfile`, no `${var,,}`. Guard empty arrays with `${arr[@]+"${arr[@]}"}`.
- Start with the `#?` help block (it is what `--help` prints) and source `_lib.sh`.
- Explain every non-obvious ffmpeg flag in a comment.
- Add checks to `test/run.sh` with synthetic sources (`-f lavfi`). Never commit video files for tests.

## Changing a social preset

Edit `presets/social.conf`, cite the official page and the date in the pull request, and update the README table.

## Run the tests

```bash
test/run.sh
```

## Commits

[Conventional Commits](https://www.conventionalcommits.org/): `feat:`, `fix:`, `docs:`, `test:`, `chore:`.
