# bash on Windows

<!-- prompt-audit, 2026-11-15: the sentence "Cwd does not persist between Bash calls…" stays. This section is a fix for the auto-mode permission classifier, which declines `cd` combinations. The Bash tool description saying otherwise is not a reason to edit, and `cd` probes to test it get denied. Owner's ruling: closed, not to be listed in later audit reports. -->

Never use `cd` or `pushd` in a Bash command — Git Bash makes the final cwd unstatic, so relative write targets can't be checked and auto-approval is refused. Use the tool's own directory flag (`git -C`, `npm --prefix`, `make -C`, `tar -C`, `dotnet build <abs>.sln`) or absolute paths. Create files with the Write tool, not `> file`. Cwd does not persist between Bash calls, so a standalone `cd` is not a workaround.

Inside double quotes Bash turns `\\` into `\`, so a network path (`\\server\share`) written there silently becomes a folder on the current drive, and edit text with backslashes stops matching: use single quotes, or put the text in a script file. After a network write, print the resolved path and check that it starts with two backslashes. Git Bash rewrites an argument that starts with one slash as a path (`/PID` becomes `C:/Program Files/Git/PID`): give a Windows switch a doubled slash (`taskkill //IM name.exe //F`). Checked 2026-12-13, bash 5.3.15.

Python's text-mode `open(p, "w")` writes CRLF on Windows: pass `newline="\n"`, or use the Edit tool. To check line endings, count bytes (`b.count(b"\r\n")` on a binary read), not `grep $'\r'`, which printed 0 on a CRLF file. Checked 2026-12-24, Python 3.14.7, grep 3.0, bash 5.3.15.
