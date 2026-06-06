# Package Lists

Package files are grouped by distro family and installer group.

The installer reads:

1. `packages/common/<group>.txt`
2. `packages/<distro-family>/<group>.txt`

Blank lines and comments are ignored. Keep secrets, private repository URLs,
tokens, and machine-specific package names out of these files.
