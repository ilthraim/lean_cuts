
RTL sources (this run): `src/` holds the design the model was generated from (read-only, for
reference; the Lean model is what you must prove things about).
- `src/golden/<module>.sv`: the original design, elaborated per instance. The line numbers in the
  `Sel` doc comments ("... cut 9: bitshrink, line 15") refer to these files.
- `src/muxed/<module>_muxed.sv`: the same modules with every cut behind a select; there each
  module's selects are named `pc_sel<k>` locally.
- `src/selects.json`: each Lean select -> its module, its local select name in the muxed file,
  the cut type and the golden line.
Reading what a register means (a state machine's states, a FIFO pointer, a counter's range) is
often the quickest way to guess which cuts are valid and what an invariant must say. The model
can differ from the source in detail (asynchronous resets become synchronous, undriven bits are
free inputs, some cuts are held off): when they disagree, the model is right.
