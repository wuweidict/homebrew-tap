# wudict for Homebrew

[wudict](https://wudict.legbehindneck.com) shows your dictionaries in the browser:
MDict, StarDict, Aard 2, Lingvo DSL, Babylon, ZIM and wudict markdown.

## Install

``` sh
brew install wuweidict/tap/wudict
```

## Start at login

``` sh
brew services start wudict
```

wudict starts now and at each login, and serves
[localhost:6888](http://localhost:6888). On macOS, the menu bar shows the wuDict icon:

| Entry | Action |
| --- | --- |
| **Open wuDict** | open the page in the browser |
| **Rescan dictionaries** | read the dictionary folders again |
| **Open dictionary folder** | show the dictionary folder in Finder |
| **Quit wuDict** | stop the server until the next login |

To stop the start at login: `brew services stop wudict`.

## Run once

``` sh
wudict
```

wudict opens the browser at [localhost:6888](http://localhost:6888).
<kbd>Ctrl</kbd>+<kbd>C</kbd> stops it. When wudict already runs, `wudict` only opens
the page.

## Update

``` sh
brew upgrade wudict
brew services restart wudict
```

The second command is necessary only when wudict starts at login.

## Uninstall

``` sh
brew services stop wudict
brew uninstall wudict
```

`~/.wudict` holds the settings and the library. Delete it to remove everything.

## Log

`$(brew --prefix)/var/log/wudict.log`, when wudict starts at login.
