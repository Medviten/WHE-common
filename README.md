# Worgoblin High Elf Common MPQ files
This repo contains the files that both the 32-bit and 256-bit versions of WHE use. Keeping these client-only files separate saves time and space.

You can clone them directly into your client's Data folder **if you don't have a conflicting** patch-A.MPQ there already. `Optional/patch-Y2010.MPQ` holds only the hand-made files of the 2010 patch; WHE-256-bit's `tools/models/y2010_build.py` builds the real patch from them and the stock archives.

`modpaks/<modpak>/` holds client files that only belong with one modpak (e.g. F-133's Mists of Pandaria world map), laid
out like a patch. Don't copy them into `patch-A.MPQ`: WHE's `deploy-dbc.sh` (with `LOCAL_COMMON_DIR` set) copies them
into the realm's own patch, `patch-A.<realm>.MPQ`, for the modpaks in that realm's manifest, and removes them again
when a modpak leaves it.

The large world ports are patches of their own, one per map or continent: `patch-MoP.MPQ` (F-133/F-134), `patch-ER.MPQ`
(F-137), `patch-Draenor.MPQ` (F-145), `patch-BrokenIsles.MPQ` (F-146), `patch-KulTiras.MPQ` (F-147) and `patch-Zandalar.MPQ`
(F-148). Copy each one you need into the client's Data folder under the same name; don't link them from a slow disk.
