# Tames for Homebrew

Play Game Boy Advance games in a terminal on Apple silicon. This preview builds the [public Tames player](https://github.com/nafisk/Tames/tree/4cdd5a2d6fa1cd7f5eb98f108a7291ae687ec99d) from source. Bring your own GBA game.

## Install and play

Use an Apple silicon Mac with Homebrew and Xcode Command Line Tools. The first installation downloads the build dependencies and compiles mGBA. Tames includes its own Node runtime.

```sh
brew install nafisk/tap/tames
tames doctor
tames
```

If you tapped this repository before the preview appeared, run `brew update` first.

For a quick check without a game file, run `tames --test-rom`. To add your own game, run `tames library`, press **A** and paste the path to a local GBA file. Press **Ctrl+D** during play to save and detach. Use `tames --resume` to continue.

## Upgrade or remove

```sh
brew upgrade nafisk/tap/tames
brew uninstall nafisk/tap/tames
```

Uninstalling keeps your games, settings and saves. [Back up your progress](https://github.com/nafisk/Tames/blob/main/docs/PROGRESS.md) before switching builds. If you also have a local installation, use `type -a tames` to check which command your shell finds first.

## Build inputs

The [formula](Formula/tames.rb) pins the player, [mGBA](https://github.com/libretro/mgba/tree/0756cfb071bf1031b60777cfa02efa360a015c32) and Node. It uses the project's npm lockfile and [GBA build scripts](https://github.com/nafisk/Tames/tree/4cdd5a2d6fa1cd7f5eb98f108a7291ae687ec99d/scripts). Runtime notices are in `libexec` under `brew --prefix nafisk/tap/tames`.
