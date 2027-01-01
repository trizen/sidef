# Sidef syntax highlighting

Syntax highlighting for [Sidef](https://github.com/trizen/sidef) (`.sf` files).
Run the commands below from this directory. Restart the editor after installing.

## VS Code / VSCodium

```bash
cd vscode
npx @vscode/vsce package                      # creates language-sidef-0.1.0.vsix
code --install-extension language-sidef-0.1.0.vsix   # or: codium --install-extension ...
```

## JetBrains IDEs (IntelliJ IDEA, PyCharm, CLion, ...)

Open **Settings → Editor → TextMate Bundles**, click **+** and select the `vscode` directory.
Keep that directory in place, as the IDE reads from it.

## Sublime Text

Open **Preferences → Browse Packages…**, create a folder named `Sidef`,
and copy the contents of `sublime-text/` into it.

## TextMate

Double-click `textmate/Sidef.tmbundle`, or run `open textmate/Sidef.tmbundle`.

## Vim

```bash
mkdir -p ~/.vim && cp -r vim/* ~/.vim/        # Windows: %USERPROFILE%\vimfiles\
```

Make sure your `vimrc` contains `syntax on` and `filetype plugin on`.

## Neovim

```bash
mkdir -p ~/.config/nvim && cp -r vim/* ~/.config/nvim/   # Windows: %LOCALAPPDATA%\nvim\
```

## Emacs

```bash
mkdir -p ~/.emacs.d/lisp && cp emacs/sidef-mode.el ~/.emacs.d/lisp/
```

Add to your `init.el`:

```elisp
(add-to-list 'load-path "~/.emacs.d/lisp")
(require 'sidef-mode)
```

## Notepad++

Go to **Language → User Defined Language → Define your language… → Import…**
and select `notepad++/Sidef.udl.xml`. The colors are meant for a light theme.

## Geany

1. Copy `geany/filetypes.Sidef.conf` into `~/.config/geany/filedefs/`
   (Windows: `%APPDATA%\geany\filedefs\`).
2. Open **Tools → Configuration Files → filetype_extensions.conf**.
3. Add `Sidef=*.sf;` under `[Extensions]`, and add `Sidef;` to the `Script=` line
   under `[Groups]` (create either section if it's missing).

## gedit, xed, Pluma, Mousepad, GNOME Text Editor

```bash
# gedit, xed, Pluma, Mousepad (GtkSourceView 4)
mkdir -p ~/.local/share/gtksourceview-4/language-specs
cp gedit/sidef.lang ~/.local/share/gtksourceview-4/language-specs/

# GNOME Text Editor and recent gedit (GtkSourceView 5)
mkdir -p ~/.local/share/gtksourceview-5/language-specs
cp gedit/sidef.lang ~/.local/share/gtksourceview-5/language-specs/
```

## Kate / KWrite / KDevelop

```bash
mkdir -p ~/.local/share/org.kde.syntax-highlighting/syntax
cp kate/sidef.xml ~/.local/share/org.kde.syntax-highlighting/syntax/
```

On Windows, use `%USERPROFILE%\AppData\Local\org.kde.syntax-highlighting\syntax\`.

## nano

```bash
mkdir -p ~/.nano && cp nano/sidef.nanorc ~/.nano/
echo 'include "~/.nano/sidef.nanorc"' >> ~/.nanorc
```

## Notes for contributors

- Sidef uses `//` for integer division. In any definition that highlights `/regex/`,
  a regex must be recognized only where a term is expected, so `a // b`, `x //= 3`
  and `n! / k` remain operators.
- `vscode/grammars/sidef.tmLanguage.json` is the reference grammar. The Sublime Text and
  TextMate `.tmLanguage` files are the same grammar in plist format, so update them together.
- When adding keywords or built-in classes, update every definition that lists them.
