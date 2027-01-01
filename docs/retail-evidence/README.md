# Retail evidence

Start with the [path index](data.md). It records all 413 changed paths
between upstream `85756b9e3291691d7b1a3de1692ab84cd81bbb7b` and
[the reviewed server snapshot](https://github.com/Hokuten85/lsb-server/tree/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b).
Its scope is migration provenance. A row alone cannot establish retail behavior.

- [Assault](assault.md) documents five missions and Runic Seal dispatch.
- [Other Treasures of Aht Urhgan encounters](toau.md) covers the Captain, Salvage and Einherjar.
- [Wings of the Goddess](wotg.md) covers mission progression, Bastok quests and Walk of Echoes.
- [Shared systems and equipment](server.md) covers data conversion, loader behavior and remaining uncertainties.
- [Legacy Limbus](../../modules/legacy_limbus/README.md) is archived and disabled.

## Adding a change

Leave a comment near the implementation pointing to the smallest relevant
section. Use a repository-relative path that stays valid across branches.

```lua
-- Evidence: docs/retail-evidence/assault.md#wamoura-farm-raid
```

Use `//` for C++ and `#` for Python. For data files, record the exact
path and link in [data.md](data.md). Keep original digests and citations.
Include these details in the linked note.

1. State the decision and which path or record it affects.
2. Identify the evidence and its scope. Cite an immutable Git revision,
   DAT logical ID, byte offset, decoder and input digest, capture digest
   with observation range, or wiki permanent revision as applicable.
3. Separate directly checked observations from inherited references,
   community guidance, test expectations and assumptions. Record conflicts.
4. Link the reproducer and record what passed and what still needs a run.
   For a compatibility fix include the previous failure and the code path.
5. Keep raw client data, packet contents, player identities, chat and
   machine-specific paths out of the repository. Follow the existing
   evidence review policy before promoting gameplay changes.

## Checking references

Run from the server repository root with Python 3.11 or later.

```sh
python -B tools/test_retail_evidence.py
python -B tools/retail_evidence.py
```

The default comparison starts at the reviewed snapshot above. To check
one branch against a newer parent, pass its full commit to `--base`.
Run the default check as well when moving or renaming notes. A reference
check can detect a missing note or heading. A reviewer must still read
the evidence and verify that it supports the claim.
