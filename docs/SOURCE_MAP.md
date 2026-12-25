# Source map

All 17 MATLAB function and script files and the editable application in src are based on the English FaultMotion 1.0 project and include the GPL-3.0-only notice. The GUI calculation callbacks reside inside the MLAPP file. The text view in src/review is extracted from its matlab/document.xml and is provided for code review only.

| File in src | Role |
| --- | --- |
| FaultMotion.mlapp | Entry point, parameter validation, three tabs, processing calls, plots and exports |
| FaultMotionEnglishInputs.m | Required startup helper for English validation, numeric editor bindings and the loading mode hint |
| Filt.m, BLC.m, Fourier.m | Signal filtering, baseline processing and Fourier amplitude calculation |
| IWAN.m, Lin.m | Initial correction and target displacement adjustment |
| FaultMotionPD.m | Signed mean over the final time window |
| Stick_slip.m | Slip stage in the fault-first strong-motion branch |
| FaultMotionQuake.m, FaultMotionJoin.m | Constrained shaking history and shared-sample assembly |
| loading_mode_1_plot.m, loading_mode_2_plot.m, Data_Comb_plot.m | Chart and spreadsheet outputs |
| FaultMotionOutputFolder.m | Avoids mixing different runs in nonempty directories |
| Creep_action.m, Stick_slip_action.m, Main_code_V3.m | Auxiliary routines supplied with the project, separate from the GUI entry point |
| logo.png, resized-logo (1).png | In-window image and app icon |

The three auxiliary files are retained for completeness. The two standalone action functions can close figures. Main_code_V3.m clears the working variables and reads the data next to the script. It does not use the GUI's resources-first search order. Use the GUI for the documented results. The supplied tests target the application helpers and exported tables.

The source archive omits the compiled Windows installer, machine-specific compiler project, compiler icon cache, duplicated callback snippets and historical output folders. They are not required to run the source.

## Refresh the review copy

After editing FaultMotion.mlapp in App Designer, run this Python 3 snippet from the repository root to regenerate the review text for an MLAPP file saved by MATLAB R2022a.

```python
from pathlib import Path
from xml.etree import ElementTree
from zipfile import ZipFile
with ZipFile("src/FaultMotion.mlapp") as archive:
    document = ElementTree.fromstring(archive.read("matlab/document.xml"))
text = "".join(document.itertext())
Path("src/review/FaultMotion.m.txt").write_bytes(text.encode("utf-8"))
```

Python is optional and is not used by the app or its MATLAB tests.
