# Human Anatomy import (2026-12-17)

Uploaded destiny's 600 Human Anatomy questions to the testpilot Supabase project
(ref lxzivmzdnohjopenexrj), course ANA 201 Anatomy.

12 idempotent SQL files in this folder, 50 questions each:
Upper Limb Bones/Muscles/Nerves/Blood Vessels/Joints/Applied and Clinical Anatomy;
Lower Limb Bones/Muscles/Nerves/Blood Vessels/Joints/Applied and Clinical Anatomy.

Seed keys: anat-import-<topic-slug>-<1..50>; topics anat-import-topic-<slug>.
Questions: published, visibility both, difficulty Intermediate, options A-D,
answer keys with explanation. Re-running files upserts without duplicates.

Verified live after import: 50 questions / 200 options / 50 keys per topic,
600 imported, ANA 201 total 609 (9 pre-existing), all questions 729,
0 bad option counts, 0 missing keys, 0 key label mismatches.
