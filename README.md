# Lambdapad

![lambdapad](lambdapad.png)

Static website generator using Elixir or Erlang. Yes! you can use (syntactic) *sugar* to make *swetter* your experience or Erlang to power the functional way to build your pages!

If you love this content and want we can generate more, you can support us:

[![paypal](https://www.paypalobjects.com/en_US/GB/i/btn/btn_donateCC_LG.gif)](https://www.paypal.com/cgi-bin/webscr?cmd=_s-xclick&hosted_button_id=RC5F8STDA6AXE)

<!-- toc -->

## Getting Started

### Homebrew (macOS / Linux)

```
brew install lambdapad/tap/lambdapad
```

### asdf

Using the [asdf-lambdapad](https://github.com/joeljuca/asdf-lambdapad) plugin (requires Erlang/OTP and Elixir):

```
asdf plugin add lambdapad https://github.com/joeljuca/asdf-lambdapad.git
asdf install lambdapad latest
asdf set -u lambdapad latest
```

### Direct download & from source

You need only to get the code, from source code you can:

```
wget https://lambdapad.com/download/lpad
chmod +x lpad
```

Then you will have the `lpad` script ready. You can copy it to a place accessible from wherever you are or even include it into the directory you have for generate your blog or website.

It is also possible to _install_ the script with

```
MIX_ENV=prod mix deps.get
MIX_ENV=prod mix escript.install
```

When you are running `lpad`, this command searches for a `lambdapad.exs` file into the current directory. You can indicate where the file is located, even if you called it in another way:

```
lpad www/myblog/lambdapad.exs
```

Or if you are going to use the Erlang way:

```
lpad www/myblog/index.erl
```

### Creating Posts & Previewing

You can scaffold a new project, create a post interactively, build, and preview locally:

```
lpad new my-site
cd my-site
lpad new-post   # launches the interactive TUI wizard (requires Erlang/OTP 28+)
lpad            # builds the site
lpad http       # serves locally at http://localhost:8080/
```

CLI flags (`lpad new-post my-slug -d 2026-11-23 -b title="Hello"`) remain supported for non-interactive usage and older OTP releases.

## Documentation

For further information you can go to the [lambdapad website](https://lambdapad.com)

## Contributing

Yes! Please! :-) ... you can clone, perform changes and send a pull request via Github. It's not difficult.

If you prefer to say what do you think it's missing or could be improved, please, open an issue ticket and explain as better as possible what do you need/want/desire.

In all of the cases, sponsorship the project it's possible and we'll open a sponsor section here as soon as we receive the request to be included with the payment via Github, PayPal or Patreon.

[MD]: https://daringfireball.net/projects/markdown/syntax
[ED]: https://github.com/erlydtl/erlydtl
[DT]: https://docs.djangoproject.com/en/3.1/topics/templates
[TOML]: https://github.com/toml-lang/toml
[EEx]: https://hexdocs.pm/eex/EEx.html
