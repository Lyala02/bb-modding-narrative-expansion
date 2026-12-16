# Background frame

`frame.svg` is original code-authored circle geometry, not extracted game artwork. It supplies a dark circular field and restrained gold rim at the native 56×56 background size. The exporter samples the vector geometry at eight times the target size and fits each preserved illustration inside it. No illustration master is repainted.

The three early icons use `tools/background-assets.py`. Later backgrounds use `tools/background_frame.py`. The already framed Uncounted and the Stranger's native icon are retained. The frame was added during the 0.9.3 integration repair.
