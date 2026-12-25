# Reproduction and checks

Run the commands from the repository root in a clean MATLAB session. Check that both loading modes use the intended data source. A fresh output directory is required for the supplied export checker. It reads the standard, unnumbered folders.

## 1. Built-in demonstration

```matlab
addpath tests
testFaultMotion
cd src
FaultMotion
```

The test reads three synthetic files. The generator creates a smooth displacement step plus windowed harmonic motion and differences the step twice. Its two pairs of columns test component selection. They are arbitrary signals and do not represent a measured station or an inferred physical fault orientation. To regenerate separate test inputs from the repository root, run `addpath examples; makeSyntheticData(fullfile(tempdir,'FMNewDemo'))` with a destination that does not exist.

In the strong-earthquake tab, use FP, Dual scaling, 30 Hz, count 3, PGA 300 gal and residual displacement 50 cm. Run Simultaneous and then Fault-First. The GUI test uses their aliases Sync and Slip first for this demo. Choose the same output parent for both. The following values were read from the exported spreadsheets in MATLAB R2022a.

| Rank | Signal | Simultaneous PGA (gal) | Simultaneous signed PD (cm) | Fault-First join (s) | Fault-First final displacement (cm) |
| --- | --- | ---: | ---: | ---: | ---: |
| 1 | SYN03 | 299.593654 | 49.920048 | 510 | 50 |
| 2 | SYN02 | 299.355244 | -49.980754 | 510 | 50 |
| 3 | SYN01 | 299.988519 | 50.080820 | 510 | 50 |

Close the app and return to the repository root. Choose the parent directory containing both exported folders.

```matlab
addpath tests
verifyExports(uigetdir(pwd,'Choose the demo output parent'),'demo')
```

## 2. Full FP case

Use the separately distributed FaultMotion_Data_v1.0.zip. Copy the complete resources folder into src. The following two paths must exist together.

```text
src/resources/EMS_ChiChi88_matfile/       (89 MAT files)
src/resources/GMPD_flatfile_Software.xlsx
```

Do not merge the 89 files with the three demonstration files. The bundled catalog in src belongs to the demo. The working catalog in resources has a distinct entry for each T0818 event. The data archive preserves the original 88-row catalog separately and documents the two T0818 rows rebuilt from the MAT headers.

Run the commands in step 1 again. The input check now reports both 3 and 89 records. Select FP, Dual scaling, 30 Hz, count 3, PGA 451.11 gal and residual displacement 118 cm. Run Simultaneous and Fault-First separately, both using the same new parent directory. These records are selected and scaled inputs for the case study.

| Rank | Station | Simultaneous PGA (gal) | Simultaneous signed PD (cm) | Fault-First join (s) | Fault-First final displacement (cm) |
| --- | --- | ---: | ---: | ---: | ---: |
| 1 | TCU049 | 452.265715 | -118.363267 | 1190 | 118 |
| 2 | TCU071 | 451.078790 | 118.010546 | 1190 | 118 |
| 3 | TCU057 | 452.751683 | 118.440679 | 1190 | 118 |

From the repository root, run

```matlab
addpath tests
verifyExports(uigetdir(pwd,'Choose the full-data output parent'),'paper')
```

## 3. Check all three tabs from MATLAB

Close other copies and start at the repository root. Use a clean MATLAB session. Run the following block once per dataset, changing the scenario to `'paper'` only after installing the full resources folder. Use a fresh folder each time. This test opens the app and invokes the real button callbacks. Select the printed folder at all four save prompts. Dismiss any completion messages.

```matlab
addpath tests
folder = tempname;
mkdir(folder);
disp(folder)
runModuleChecks(folder,'demo')
```

The test checks English validation and recovery on each tab. It reads the creep and both stick-slip worksheet histories, compares velocities and displacements with the prescribed motion, checks the PNG exports, and calls verifyExports for both strong-motion runs. The expected outputs are HaywardCreep (801 samples, 200 mm) and HaiwenStickSlip (2641 samples per direction, 24.4 and 2.44 mm). The test leaves the generated files in the selected folder.

## 4. Interpretation

The export checker reads time, acceleration, velocity and displacement. It checks the rank and record names, strict time ordering, signed tail mean, acceleration peak, slip endpoint, join velocity, final displacement and tail mean. The reference numbers are regression results for these settings. Check thresholds are numerical testing tolerances, not engineering acceptance criteria. The checks do not validate the structural response or confirm a site's hazard parameters.

The creep and stick-slip examples in the README exercise the other two tabs. The creep time is scaled for the demonstration. Its rate in mm/s is the model loading rate. The stick-slip case uses two-second acceleration and deceleration stages separated by 22.4 seconds of uniform motion.
