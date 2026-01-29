#!/bin/bash
set -euo pipefail

echo "Checking tmux..."
which tmux
tmux -V
echo "Done."
