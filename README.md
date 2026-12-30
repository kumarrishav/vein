<img src="docs/logo.png" alt="vein" width="420">

# vein

Build a command-line program in [Blood](https://blood-lang.org) and ship it.

vein is a library and a tool. The library adds what surrounds a command line: questions, tables, progress, configuration files, JSON output, clear errors and tests. The tool starts a project, checks that it is ready, and releases it for macOS and Linux. Parsing itself is Blood's own `std.cli`.

    curl -fsSL https://raw.githubusercontent.com/kumarrishav/vein/main/install.sh | sh

## Start

    vein new hello
    cd hello
    blood run -- greet Ann
    blood test

`vein new` writes a small working program with tests, a README, an install script and the GitHub workflows that release it.

## A program

```blood
namespace hello

const APP: vein.App = vein.App { name: "hello", version: "0.1.0", config: true }

/// Greets people
@derive(cli.Command)
pub struct Args { common: vein.Common, cmd: Cmd }

@derive(cli.Command)
pub enum Cmd {
    /// Say hello to someone
    Greet {
        /// Who to greet; asks when left out
        @cli.Command(positional: true)
        name: Option<str> = .None,
    },
}

pub fn act(a: Args) needs { vein.Sys } fails { vein.Fail } {
    vein.apply(a.common)
    match a.cmd {
        .Greet { name } => {
            let who = match name { .Some(n) => n.clone(), .None => vein.ask("Who?")? }
            vein.say("Hello, $who!")
        },
    }
}

pub fn main() -> u8 {
    provide { vein.Host } { vein.run<Args>(APP) { a => try act(a) } }
}
```

The `///` lines become the help. `std.cli` adds typo suggestions, `--help-all` and `--completions bash|zsh|fish`; `hello help greet` works too.

## Output

Results go to standard output, everything else to standard error, so `hello list | sort` always works. Colour disappears in pipes and with `NO_COLOR`.

| | |
|---|---|
| `vein.say(text)` | a result |
| `vein.table(head, rows)` | a result that becomes JSON with `--json` |
| `vein.result(value, text)` | any value: `text` for people, JSON with `--json` |
| `vein.ok`, `info`, `warn`, `detail` | messages; `--quiet` hides `ok` and `info`, `--verbose` shows `detail` |
| `vein.step("Build") { => try build() }?` | shows a step and how long it took |
| `vein.progress("Copying", total)` | a bar: `bar.tick(1)`, then `bar.finish()` |
| `vein.page(text)` | long text in `$PAGER` |

`vein.Common` adds `--json`, `--quiet`, `--verbose`, `--yes` and `--color`.

## Questions

```blood
let name  = vein.ask("Name?", default: "demo")?
let port  = vein.ask_as<u64>("Port?")?
let token = vein.password("Token?")?
let env   = vein.choose<Env>("Deploy to?")?          // an enum that derives cli.Value
let i     = vein.select("Language?", names)?         // type to filter
let many  = vein.select_many("Extras?", names)?
if !vein.confirm("Go ahead?", false)? { fail vein.exit(1) }
```

In a script or CI, where nobody can answer, a question fails at once with exit code 2 instead of waiting. `vein.edit(text)` opens the user's editor.

## Errors

```blood
fail vein.Fail { what: "there is no such project", hint: "hello list", code: 3 }
```

prints

    error: there is no such project
      try: hello list

and exits with 3.

## Defaults from files

With `config: true`, any option can have a default in `~/.config/hello/config.toml`; with `project_config: true`, also in a file in the project. Keys are option names and tables are commands:

    quiet = true

    [greet]
    loud = true

What is typed wins, then the environment (`@cli.Command(env: "HELLO_LOUD")`), then the project's file, then the user's. Unknown keys are refused by name. A project's file cannot answer `--yes`.

## Plugins

With `plugins: true`, `hello world` runs the program `hello-world` from `PATH` when there is no command `world`.

## Tests

```blood
test "asks who" {
    provide { vein.Test } {
        vein.type_keys("Bo\r")
        assert vein.run_args<Args>(APP, vein.words("greet")) { a => try act(a) } == 0
        assert vein.printed() == "Hello, Bo!\n"
    }
}
```

`vein.Test` has a scripted keyboard, files in memory and an empty environment. Other programs do run. `vein.told()` is what went to standard error.

## Ship

| | |
|---|---|
| `vein check` | types, tests, version, and a description on every command and option |
| `vein install` | builds it into `~/.local/bin` |
| `vein docs` | writes a Markdown reference and a man page |
| `vein release minor` | checks, sets the version, commits, tags, and asks before pushing |

The pushed tag makes GitHub build for macOS (Apple and Intel) and Linux (x64 and ARM), and publish the downloads with checksums and a Homebrew formula. Release builds use `--lto full`, which makes them smaller and faster. Users install with the one-line `curl` command in the project's README.

## Examples

Each is a complete program with tests. Try one with `cd examples/todo && blood run -- add "Buy tea"`.

| | shows |
|---|---|
| [`examples/todo`](examples/todo/main.blood) | commands, data kept in a file, a table, `--json`, errors with a hint |
| [`examples/deploy`](examples/deploy/main.blood) | every kind of question, steps, progress, defaults from the project and the environment, plugins |
| [`examples/count`](examples/count/main.blood) | a filter without commands that reads files or a pipe |

## Compared with others

| | vein | Commander | oclif | Clap | Cobra + Viper | Typer |
|---|---|---|---|---|---|---|
| Typed commands | yes | with extras | yes | yes | no | yes |
| Shell completions | yes | no | plugin | `clap_complete` | yes | yes |
| Questions | yes | no | separate | no | no | basic |
| Tables, progress | yes | no | separate | no | no | through Rich |
| Configuration files | yes | no | no | no | yes | no |
| Plugins | `PATH` | `PATH` | npm | by hand | by hand | no |
| Man pages | yes | no | no | `clap_mangen` | yes | no |
| Starts a project | yes | no | yes | no | `cobra-cli` | no |
| Releases it | yes | no | yes | no | no | no |

## Speed and size

The same program, a `greet` and a `list` command, run as `greet Ann --loud`. Median of 50 runs on an Apple M1 with macOS 26.

| | time | memory | to ship |
|---|---|---|---|
| Clap 4.6 | 2.9 ms | 1.9 MB | 0.9 MB program |
| **vein 0.1.1** | **3.1 ms** | **2.2 MB** | **1.3 MB program** |
| Cobra 1.10 | 3.8 ms | 4.9 MB | 3.8 MB program |
| Click 8.5 | 48 ms | 22 MB | needs Python |
| Commander 15 | 55 ms | 53 MB | 0.2 MB, needs Node |
| yargs 18 | 115 ms | 65 MB | 0.9 MB, needs Node |
| oclif 5 | 122 ms | 68 MB | 4.3 MB, needs Node |
| Typer 0.31 | 149 ms | 36 MB | needs Python |

Starting any program takes 2.5 ms of that, and starting Node 37 ms. The vein program is what `vein new` writes, built with `--lto full` as its releases are; its size includes questions, configuration files and JSON, while the others only parse. Clap and Cobra are built with their usual release settings: Clap can be stripped to 0.7 MB and Cobra to 2.5 MB, and Clap built for size alone is 0.4 MB. The programs are in [`bench`](bench): `bench/setup.sh && python3 bench/measure.py`.

Not included: updating itself, Windows, and full-screen programs (Blood has `tui` for those).

## Work on vein

    blood check && blood test
    blood build vein.tool.main -o ./vein && tests/e2e.sh

`tests/e2e.sh` creates a program and takes it to an installed release, with a local repository in place of GitHub.
