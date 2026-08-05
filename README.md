# commit-template-kit

A small commit-message template and checker for Git. It gives you scope hints in the editor and catches malformed subjects before a commit is created.

## Quick start

Clone the project and run the installer:

```sh
git clone https://github.com/hdehco/commit-template-kit.git
cd commit-template-kit
./install.sh
```

The installer copies `.gitmessage` to `~/.gitmessage` and sets the global Git option `commit.template`:

```text
Installed commit template at /home/you/.gitmessage
Set commit.template for global Git config
```

Run the checker against a message file:

```sh
./bin/check-commit-msg.sh .git/COMMIT_EDITMSG
```

A valid message prints a single line:

```text
commit-msg: valid feat(cli): add scope hints
```

## Template format

The first line uses the conventional form `type(scope): summary`. The template lists the allowed values next to the line where you type:

```text
feat(cli): add scope hints
```

The checker accepts `feat`, `fix`, `docs`, `test`, `refactor`, and `chore`. It also limits the subject to 72 characters so the first line stays readable in logs.

## Scope hints

The scopes in this repository are intentionally small:

| Scope | Use for |
| --- | --- |
| `cli` | command-line entry points |
| `install` | setup and installation |
| `template` | `.gitmessage` content |
| `tests` | test harness changes |
| `docs` | README and examples |
| `config` | TOML settings |

Edit `config/commit-template.toml` when you want to add a type or scope. The checker reads that file, so the template and validation stay together.

## Checker behavior

The checker skips blank lines and lines beginning with `#`, then validates the first remaining line. It exits with `0` for a valid message and `1` for a malformed message. Unknown arguments exit with `2`.

It reads from a file argument or from standard input:

```sh
printf 'fix(install): quote home path\n' | ./bin/check-commit-msg.sh
```

## Local install

Use `--local` inside a repository when you do not want to change the global Git config:

```sh
./install.sh --local
```

This writes `.gitmessage` in the current repository and sets `commit.template` with `git config --local`.

## Development and tests

The test script uses a temporary home directory, runs the installer twice, and exercises the checker:

```sh
./tests/run-tests.sh
```

All scripts are Bash and use only standard tools. The TOML file is plain text and can be inspected without a build step.

## Limitations

The checker validates the subject line only. It does not inspect body text, trailers, or issue references. The template is a starting point, not a replacement for review habits.
