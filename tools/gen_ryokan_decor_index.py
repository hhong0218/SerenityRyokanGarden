#!/usr/bin/env python3
"""Alias — regenerates decor_index.gd from existing .tres files."""
import subprocess
import sys

if __name__ == "__main__":
    subprocess.check_call([sys.executable, "tools/gen_ryokan_decor_tres.py"], cwd=__file__.rsplit("\\", 2)[0] if "\\" in __file__ else __file__.rsplit("/", 2)[0])