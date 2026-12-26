# FaultMotion

**A MATLAB-based application for generating fault displacement and ground motion time histories for fault-crossing structures**

Version 1.0 · MATLAB App Designer · Tested with MATLAB R2022a on 64-bit Windows

## License

Copyright (C) 2026 Jianghan University

FaultMotion source code is licensed under the GNU General Public License **version 3 only** (SPDX identifier: `GPL-3.0-only`). See [LICENSE.txt](LICENSE.txt) for the complete terms. The software is provided without warranty to the extent permitted by applicable law.

Third-party materials, trademarks, external MATLAB dependencies and the separately distributed ground motion records are subject to their own terms. See [THIRD_PARTY.md](THIRD_PARTY.md).

## Overview

FaultMotion prepares loading histories for experiments and numerical models of structures that cross active faults. The three tabs generate one-direction creep histories, coupled parallel and normal stick-slip histories, and near-fault motion inputs for simultaneous or fault-first loading. The app exports charts and spreadsheets. Structural response calculations are outside its scope.

## Run the app

Install MATLAB and Signal Processing Toolbox. Download and extract the repository or clone it. Set MATLAB's Current Folder to the repository root, then run

```matlab
addpath tests
testFaultMotion
cd src
which FaultMotion -all
FaultMotion
```

The first test uses three artificial records supplied with the source. No external recording database is needed for the demonstration. If multiple versions are on the MATLAB path, check that the first result of `which` is the local `src/FaultMotion.mlapp`. Avoid adding unrelated app folders to the path.

Keep `FaultMotionEnglishInputs.m` beside `FaultMotion.mlapp`. It supplies the English numeric editors for all three tabs. Use a decimal point, commit each edit with Enter or by leaving the field, and correct any highlighted inputs before running.

To edit the application, open `src/FaultMotion.mlapp` in App Designer. The source project needs MATLAB. No compiler or standalone runtime is required to run this source distribution.

## First use

Choose a tab, enter the settings and click **Run and Save Figures and Tables**. Select a writable destination outside the repository. For creep and stick-slip the file name is a base name without an extension.

| Tab                            | Example settings                                                                  | Check                                                      |
| ------------------------------ | --------------------------------------------------------------------------------- | ---------------------------------------------------------- |
| Fault Creep Action             | 200 mm, 1 mm/s, 200 s, step 0.25 s, file HaywardCreep                             | Final displacement 200 mm                                  |
| Stick-Slip Action              | 24.4 mm, 1 mm/s, 26.4 s, step 0.01 s, reduction factor 0.10, file HaiwenStickSlip | Final parallel and normal displacements 24.4 and 2.44 mm   |
| Strong-Earthquake Fault Action | Built-in demo, FP, Dual, 30 Hz, count 3, 300 gal, 50 cm                           | Simultaneous and Fault-First select SYN03, SYN02 and SYN01 |

For the strong-motion example, run `Simultaneous` and then `Fault-First` with `Dual` scaling in the **same fresh parent folder**. A repeat run for the same mode creates a numbered sibling if the normal destination already contains results. Pick a new parent folder to reproduce the exact file paths in the tests.

Load Mode accepts `Simultaneous` (also `1`, `Sync`) and `Fault-First` (also `2`, `Slip first`). Amp. Scaling accepts `Off` (1), `PGA` (2) and `Dual` (3). Names are case-insensitive and stay visible as typed.

## Reproduce the paper

The three bundled signals are synthetic. To reproduce the strong-motion example in the paper, download [FaultMotion_Data_v1.0.zip](https://github.com/zhulh888888/FaultMotion/releases/download/v1.0/FaultMotion_Data_v1.0.zip) from the [v1.0 release](https://github.com/zhulh888888/FaultMotion/releases/tag/v1.0). The archive contains 89 processed records and their catalog.

SHA-256 of the data archive: `7f9311608a048c4b9768da92b9f4b42671d8612e6d76df5641ca3df99ab77642`

1. Extract the ZIP outside the source tree. Copy the entire `resources` folder into `src`. Keep the demo files separate.
2. Check that `src/resources/EMS_ChiChi88_matfile/` contains 89 MAT files and that `src/resources/GMPD_flatfile_Software.xlsx` is present. From the repository root in MATLAB, run `addpath tests; testFaultMotion`.
3. Start FaultMotion and select FP, Dual scaling, 30 Hz, 3 records, 451.11 gal and 118 cm. Run Simultaneous and Fault-First separately. The expected order is TCU049, TCU071 and TCU057.

See [Reproduction and checks](docs/REPRODUCE.md) for signed displacements and loading times. To restore the demo, move the entire `resources` folder out of `src`.

## Cite FaultMotion

Xu, L., Zhu, L., Jin, C., Wu, J., Tong, C., & Xie, L. (2026). *FaultMotion: A MATLAB-based application for generating fault displacement and ground motion time histories for fault-crossing structures* (Version 1.0) [Computer software]. Zenodo. [https://doi.org/10.5281/zenodo.25631739](https://doi.org/10.5281/zenodo.25631739)

The DOI identifies the archived v1.0 source code. The [89-record database](https://github.com/zhulh888888/FaultMotion/releases/tag/v1.0) is distributed separately. See [CITATION.cff](CITATION.cff) for machine-readable citation metadata.

## Source and documentation

- [User guide](docs/USER_GUIDE.md) covers inputs, outputs, data format and troubleshooting.
- [Source map](docs/SOURCE_MAP.md) identifies the app, computation functions and auxiliary scripts.
- [Readable App Designer code](src/review/FaultMotion.m.txt) is an exact text export of the app code for inspection. The editable source is the MLAPP file.
- [Automated checks](tests/testFaultMotion.m) exercise the computation routines and catalog consistency. [Module checks](tests/runModuleChecks.m) run all three tabs and validate the workbooks. Follow the prompts described in [Reproduction and checks](docs/REPRODUCE.md). [Export checks](tests/verifyExports.m) operate on files from two GUI runs.
- [Synthetic data generator](examples/makeSyntheticData.m) recreates the small input set.
- [Third-party material](THIRD_PARTY.md) distinguishes software, visual assets and data.

## Support

For questions or technical support, email [211960234@qq.com](mailto:211960234@qq.com).

When reporting a problem, include your MATLAB release, operating system, app tab, input parameters, record ID (if applicable), and the exact error message. Do not include personal or restricted data.
