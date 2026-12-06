# startup-audit

Everything that starts with Windows, from every place it hides: Run keys, Startup folders, logon tasks.

Lists everything that launches when you log in, from all the places Task Manager does not show together: Run and RunOnce keys (user, machine and 32-bit), both Startup folders and scheduled tasks with a logon trigger.

## Usage

```
startup-audit
startup-audit --csv               # also save startup-<PC name>.csv
```

## Notes

- Read-only. It never changes or disables anything.
- Unknown entries are worth a search. Malware likes the Run keys and logon tasks.

## Install

Download `startup-audit.cmd` (or clone the repo) and run it from a terminal. Put it in a folder that is on your PATH to call it from anywhere. Windows 10 and 11, nothing else to install.

---

Part of a set of small Windows tools. More on [my profile](https://github.com/VwcDev). MIT licensed.
