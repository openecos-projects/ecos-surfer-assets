# ECOS Resource Assets

This repository hosts release artifacts consumed by the ECOS Studio Resource
Manager. It is an asset distribution repository, not the source repository for
the projects listed below.

ECOS Studio downloads these files from GitHub Releases, verifies them with the
matching `.sha256` sidecar file, and installs them into the user's local ECOS
Studio resource directory.

## Published Assets

| Release tag | Asset | Source project | License |
| --- | --- | --- | --- |
| `surfer-latest` | `surfer-latest.zip` | <https://github.com/Luyoung0001/surfer> | EUPL-1.2 |
| `ecc-fe-latest` | `ecc-fe-latest.tar.gz` | <https://github.com/openecos-projects/ecc-fe> | Apache-2.0 for ECC-FE; bundled third-party files keep their own licenses |
| `ecc-fe-soc-ysyx-am-latest` | `ecc-fe-soc-ysyx-am-latest.tar.gz` | <https://github.com/openecos-projects/ecc-fe> | Apache-2.0 for ECC-FE; bundled third-party files keep their own licenses |
| `kepler-formal-v1.0.0` | `kepler-formal-1.0.0-linux-x86_64.tar.gz` | <https://github.com/keplertech/kepler-formal> (pinned commit, built by the `kepler-formal` workflow here) | GPL-3.0-only for kepler-formal and bundled naja components; see LICENSE.rst inside the archive |

The `*-latest` release tags are mutable. They are updated by CI whenever the
corresponding source project publishes a new resource package.

## Integrity Files

Each downloadable archive should have a matching SHA-256 file in the same
release:

```text
<archive-name>.sha256
```

The sidecar file contains the expected digest for the archive. ECOS Studio uses
it to detect updates and to verify that a downloaded archive is complete and
unchanged before installation.

Some releases may also include a metadata file:

```text
<archive-name-without-extension>.metadata.json
```

Metadata files record useful build information such as the source commit,
archive size, build time, and SHA-256 digest.

## Licensing

This repository is only a release-asset host. The license for each downloadable
asset is inherited from the corresponding upstream source project and from any
third-party components bundled inside that asset.

- Surfer web assets are redistributed under the EUPL-1.2 license. The top-level
  `LICENSE` file in this repository contains the EUPL-1.2 text for those assets.
- ECC-FE packages are generated from `openecos-projects/ecc-fe`, whose top-level
  project license is Apache-2.0. Files bundled from third-party projects remain
  under their original licenses.
- kepler-formal archives are built from `keplertech/kepler-formal` (GPL-3.0-only)
  and bundle its naja third-party components. ECOS Studio invokes the
  `kepler-formal` executable as a separate process; each archive carries the
  upstream LICENSE.rst.

Users and downstream redistributors should inspect the source project and the
license files included inside each archive when they redistribute or modify an
asset.

## Source Repositories

- Surfer asset build source: <https://github.com/Luyoung0001/surfer>
- ECC-FE source: <https://github.com/openecos-projects/ecc-fe>
- ECOS Studio Resource Manager: <https://github.com/openecos-projects/ecos-studio>

## Maintainers

Do not commit large binary assets directly to this repository. Publish resource
archives as GitHub Release assets and keep this repository limited to metadata,
documentation, and license information.
