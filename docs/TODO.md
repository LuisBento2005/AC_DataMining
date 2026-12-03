# What is still missing

Last review: 3 Dec 2026. Delivery (slides + code) on Moodle by **6 Dec**; feedback on 9 Dec.

## Notebooks

- [ ] **04a §5.4 Training time: run the new cell.** The section (cells `t54-md1`, `t54-code`, `t54-md2`) was added on 3 Dec but has not been run yet. It needs the state of the whole notebook (`models`, `grids`, `chosen_params`). Re-running 04a in the `.venv` changes the tree/RF/HGB numbers (sklearn version), so run it in a copy and paste only the output of `t54-code` into the original notebook (same approach as §11 and 04b §14). Then check the **Result** cell (`t54-md2`): it was written before seeing the times and must match them.
- [ ] **04a, 04b, 04c: check that they run without errors** in the `.venv` (in a copy, keeping the original outputs). 00–03 were re-run on 3 Dec: no errors, same numbers (only training times and one KNN imputer value in the 4th decimal change), so their outputs were kept.

## Slides

- [ ] **Review the whole `.pptx`** (`slides/G76_presentation_v2.pptx`, 41 slides) once the notebooks are final.
- [ ] Optional: mention the data profiling reports on slide 15 ("Other tools").
- [ ] Optional: the Claude Slides artifact is outdated (no 2010 slide, no PM slides, none of the 3 Dec changes).

## Submission

- [ ] Commit and push the 3 Dec changes (04a §5.4, 04b §12 note, R outputs, profiling, README, slides).
- [ ] Rehearse the 15-minute presentation.
- [ ] Submit slides + code on Moodle by 6 Dec.
