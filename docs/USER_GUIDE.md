# User guide

Use MATLAB R2022a with Signal Processing Toolbox on 64-bit Windows for the tested setup. This distribution was tested from MATLAB source. Other releases and systems have not been verified. Use a new MATLAB session, a writable output folder, and trusted input files.

## Numeric fields

Use a decimal point for fractions. Press Enter or leave the field after editing. An invalid entry turns pink and displays an English tooltip. The panel title changes to **Enter a number**. Correct all flagged inputs before pressing **Run and Save Figures and Tables**. Keep `FaultMotionEnglishInputs.m` in the application folder.

## Creep and stick-slip

Enter the displacement in mm, peak speed in mm/s, duration and time increment in seconds. The inputs must describe a feasible motion. For example, displacement cannot exceed peak speed times duration. Use a nonempty file name without path separators.

* **Fault Creep Action** produces a single motion history. With distance equal to speed times duration the example has constant velocity.
* **Stick-Slip Action** uses a reduction factor RF to scale the normal component relative to the parallel component. Both histories start and end together. Select RF and the sign convention to suit the intended model.

The app saves a PNG and an Excel workbook. The stick-slip workbook has separate parallel and normal sheets. Times and velocities in a compressed-time example describe the test input. Convert them consistently if mapping the example to another time scale.

## Strong-Earthquake Fault Action

| Field | Setting |
| --- | --- |
| Load Mode | `Simultaneous`, `1` or `Sync` for simultaneous slip and shaking. Use `Fault-First`, `2` or `Slip first` for slip followed by shaking. |
| Amp. Scaling | `Off` / `1` / `No Scaling` leaves the amplitude unscaled. `PGA` / `2` / `Single Scaling` / `PGA Scaling` scales by PGA. `Dual` / `3` / `Double Scaling` / `Dual Scaling` controls PGA and residual displacement. |
| GM Component | EW or NS for geographic axes, FP or FN for axes parallel or normal to fault strike |
| LP Cutoff | Low-pass cutoff in Hz. Use a positive value below the Nyquist frequency of each candidate. 999 bypasses this step. |
| GM Record Count | Positive integer. The app can return fewer records when candidates fail selection. |
| PGA | Target in gal (cm/s²). Use 999 to enable seismic intensity. |
| Residual Disp. | Target magnitude in cm. Use 999 to enable potential Mw and fault type. |

Enter one value per field. Names ignore case and treat spaces, underscores and hyphens as equivalent separators. Your text stays visible after the run. For the paper, enter `Simultaneous` and `Dual`, then repeat with `Fault-First` and `Dual`.

The examples use explicit targets. The optional intensity choices are 6, 7, 7.5, 8, 8.5 and 9. Type one fault category, Strike, Dip, Oblique or Unknown, when using the magnitude option.

Candidate ranking compares PGA and the magnitude of the signed mean displacement near the end of each record. The one-based window runs from max(1, round(N − 5/Δt)) to N, inclusive. The dual scaling branch applies its displacement adjustment only when the PGA-scaled record reaches 50 gal. Check the actual signed tail mean against the intended coordinate direction. A plot can show an absolute value or a rounded annotation.

Simultaneous loading retains the residual displacement of the processed signal. Fault-first loading uses a separate slip stage, then adds the filtered and constrained shaking stage at the shared sample. The slip offset uses the positive target magnitude. The output directory identifies the loading mode, scaling method and component. Each record has a rank and original identifier. Inspect the Time Histories sheet in the Simultaneous or Fault-First workbook. In Fault-First mode the Comparison and MotionSummary files provide additional motion and record information.

## Input contract

The graphical app searches first in `src/resources` and then in `src` for a directory named `EMS_ChiChi88_matfile` and a workbook named `GMPD_flatfile_Software.xlsx`. Supply both at the same level. Keep one MAT file per record.

* Store acceleration columns in cm/s². Columns 1 and 2 of ACC_eBASCO correspond to EW and NS. Columns 1 and 2 of ACC_PN_eBASCO correspond to FP and FN.
* The time step in seconds comes from the nested cell Infor{8,2} or from the numeric text field Infor1.SAMPLING_INTERVAL_S. The demonstration uses the latter.
* Use a first worksheet with unique column names. The first column lists unique MAT filenames including their extensions. The remaining columns supply descriptive information for export. Reserve the column name SF for the scale factor.
* Use finite, uniformly sampled signals with sufficient duration. The constrained shaking routine requires a duration greater than five seconds. The synthetic signals are for execution checks only.

## Troubleshooting

If there are no usable records, check the component, sample interval, low-pass cutoff and targets. If the demo IDs appear in a full-data run, check the resources folder layout and restart from the intended source directory. If export fails, close open result workbooks and select a writable folder. A long fault-first displacement stage can produce large spreadsheets. Use a new output parent for each test pair. The GUI uses the base workspace for variables including outputFolder and flatfile. Avoid overwriting unrelated work by using a clean session.
