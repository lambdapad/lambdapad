id: installing-lambdapad-homebrew-asdf-and-source
date: 2026-12-07
title: Installing Lambdapad: Homebrew, asdf, Direct Download, and Source
author: manuel
type: Guide
image: /images/blog/installing-lambdapad-homebrew-asdf-and-source.jpg

Whether you want a zero-setup install on macOS/Linux, per-project version pinning with `asdf`, a standalone `lpad` escript, or a full source build, Lambdapad now supports four straightforward ways to get up and running.

<!--more-->

Even though Lambdapad was born with Erlang and Elixir in mind, we want anyone—even outside the BEAM ecosystem—to be able to use it without friction. We are actively working on simplifying the experience and making Lambdapad more accessible, starting with how you install it.

A big thank-you to [Joel Jucá](https://github.com/joeljuca) for his contribution with [asdf-lambdapad](https://github.com/joeljuca/asdf-lambdapad), which helped kick off this effort to bring Lambdapad to more package managers.

## 1. Homebrew (macOS and Linux)

If you use [Homebrew](https://brew.sh), you can install Lambdapad from our official tap (`lambdapad/homebrew-tap`) in a single command:

```bash
brew install lambdapad/tap/lambdapad
```

This installs the prebuilt `lpad` escript from GitHub Releases and links it to your `PATH`, with `erlang` declared as its runtime dependency—no local Elixir compilation or Xcode Command Line Tools required.

To verify your installation:

```bash
lpad --version
```

## 2. `asdf` (Versioned per Project)

If you manage runtimes and CLI tools with [asdf](https://asdf-vm.com), you can use the [asdf-lambdapad](https://github.com/joeljuca/asdf-lambdapad) plugin maintained by Joel Jucá.

Because `asdf-lambdapad` builds from source, make sure you already have Erlang/OTP and Elixir installed (for example via `asdf-erlang` and `asdf-elixir`):

```bash
asdf plugin add lambdapad https://github.com/joeljuca/asdf-lambdapad.git
asdf install lambdapad latest
asdf set -u lambdapad latest
```

You can also list all available versions with `asdf list all lambdapad` and pin a specific version inside a project's `.tool-versions` file.

## 3. Direct Download of `lpad`

If you only have Erlang/OTP installed (OTP 28+ is recommended if you plan to use the interactive `lpad new-post` wizard) and want a single portable executable without any package manager:

- Download `lpad` directly from [lambdapad.com/download/lpad](https://lambdapad.com/download/lpad) or from the [GitHub Releases](https://github.com/lambdapad/lambdapad/releases) page (`lpad-<version>.tar.gz`).
- Make it executable and place it somewhere on your `PATH` (or keep it alongside your site repository):

```bash
wget https://lambdapad.com/download/lpad
chmod +x lpad
./lpad --version
```

## 4. Building from Source

If you want to hack on Lambdapad itself or track `master`, clone the repository and build the production escript with Mix:

```bash
git clone https://github.com/lambdapad/lambdapad
cd lambdapad
MIX_ENV=prod mix deps.get
MIX_ENV=prod mix escript.build
```

That produces `./lpad` in the repository root, or you can install it into your Mix escript directory with `MIX_ENV=prod mix escript.install`.

## Quick Sanity Check

Once `lpad` is on your `PATH`, you can scaffold a new site, create a post, build, and preview locally:

```bash
lpad new my-site
cd my-site
lpad new-post
lpad
lpad http
```

Check the [Getting Started](/docs/getting-started) guide for full details on configuring your site with Elixir or Erlang.
