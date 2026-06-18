#!/usr/bin/env python3
"""Generate DECOR_* locale entries for ryokan items into locale patch file."""
import importlib.util

spec = importlib.util.spec_from_file_location("gen", "tools/gen_ryokan_decor_tres.py")
mod = importlib.util.module_from_spec(spec)
spec.loader.exec_module(mod)

lines = []
for row in mod.FREE_ITEMS + mod.PREMIUM_ITEMS:
    id_, ja = row[0], row[1]
    lines.append(
        '\t"DECOR_%s": {"en": "%s", "ko": "%s", "ja": "%s"},' % (id_, ja, ja, ja)
    )

out = "\n".join(lines) + "\n"
with open("tools/_ryokan_decor_locale.txt", "w", encoding="utf-8") as f:
    f.write(out)
print("wrote %d decor locale lines" % len(lines))