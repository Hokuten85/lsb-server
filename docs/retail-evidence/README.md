# Retail evidence

Start with the [path index](data.md). It includes the 413 historical paths
between upstream `85756b9e3291691d7b1a3de1692ab84cd81bbb7b` and
[the reviewed server snapshot](https://github.com/Hokuten85/lsb-server/tree/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b).
The index also links later changes and their tests to individual notes.
A path alone cannot establish retail behavior.

- [Assault](assault.md) documents five missions and Runic Seal dispatch.
- [Other Treasures of Aht Urhgan encounters](toau.md) covers the Captain, Salvage and Einherjar.
- [Wings of the Goddess](wotg.md) covers mission progression, Bastok quests and Walk of Echoes.
- [Shared systems and equipment](server.md) covers data conversion, loader behavior and remaining uncertainties.
- [Legacy Limbus](../../modules/legacy_limbus/README.md) is archived and disabled.

## Adding a change

Keep provenance in the documentation. Add an entry in [data.md](data.md)
for each changed source, data and test path. Use the exact repository path
and a relative link to the relevant note or heading. When a file carries
several changes, retain one row for each distinct note. For example, the
[Torrid Gages note](dat-item-11907.md) covers both the item definition and
its test. Put citations, evidence labels and hashes in that note. Reserve
source comments for explanations that help maintain the code.

Link to the regular wiki article and record the snapshot's page ID,
revision and digest separately. Include the following in the note.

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

The default comparison starts at [the upstream baseline](https://github.com/LandSandBoat/server/commit/179f0024075f398ccf9803b5bc87e3d7abf6aa55).
For another integration, pass its exact upstream commit to `--base`. Run the
full check after editing the index. The checker resolves each changed
path and every note and heading it cites. A reviewer still verifies what
the sources establish.
