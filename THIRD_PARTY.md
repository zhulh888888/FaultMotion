# Third-party material and software requirements

The [GPL-3.0-only license](LICENSE.txt) covers the FaultMotion source code. Third-party materials and external products remain subject to their respective terms. No trademark or data rights are granted by this software notice.

* MATLAB, App Designer and Signal Processing Toolbox are MathWorks products. They are external requirements and are not distributed in this repository.
* The two images in src and the embedded app preview contain the original project's TCECS mark. No trademark rights or endorsement are implied. Confirm use and distribution of those assets before publication.
* The three synthetic signals and test catalog in src are generated with examples/makeSyntheticData.m. They contain no measured records.
* The 89-record pack is distributed separately. It contains the original catalog, a working catalog, an inventory of record-level source fields and the processed files. Its providers' terms apply independently of the software. See the pack's README and RECORDS.csv for the available attribution details. The 38 Infor1 headers cite [Engineering Strong Motion Database, version 2.0](https://doi.org/10.13127/ESM.2). The remaining 51 records use a different metadata layout.
* Lin.m identifies the target-displacement baseline method of Yuanzheng Lin and coauthors. IWAN.m is its initial correction step. Method attribution does not establish copyright ownership of an implementation. Retain applicable author notices and verify the provenance of inherited routines before release.
