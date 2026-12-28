# Tames for Homebrew

Play Game Boy Advance, Game Boy Color and Game Boy games in a terminal on Apple silicon. The formula builds [Tames 0.1.0](https://github.com/nafisk/Tames/releases/tag/v0.1.0) from source. Bring your own games.

## Install and play

Use an Apple silicon Mac with Homebrew and Xcode Command Line Tools. The first installation downloads the build dependencies and compiles mGBA. Tames includes its own Node runtime.

```sh
brew install nafisk/tap/tames
tames doctor
tames
```

If Homebrew asks you to trust the formula, review [tames.rb](Formula/tames.rb) and run `brew trust --formula nafisk/tap/tames` before installing again.

For a quick check without a game file, run `tames --test-rom`. To add your own game, open **Select console**, choose the handheld, press **A** and paste the path to a local `.gba`, `.gbc` or `.gb` file. Press **Ctrl+D** during play to save and detach. Use `tames --resume` to continue.

## Upgrade or remove

```sh
brew upgrade nafisk/tap/tames
brew uninstall nafisk/tap/tames
```

Uninstalling keeps your games, settings and saves. [Back up your progress](https://github.com/nafisk/Tames/blob/main/docs/PROGRESS.md) before switching builds. If you also have a local installation, use `type -a tames` to check which command your shell finds first.

## Build inputs

The [formula](Formula/tames.rb) pins the player, [mGBA](https://github.com/libretro/mgba/tree/0756cfb071bf1031b60777cfa02efa360a015c32) and Node. It uses the project's npm lockfile and [build scripts](https://github.com/nafisk/Tames/tree/v0.1.0/scripts). Runtime notices are in `libexec` under `brew --prefix nafisk/tap/tames`.
