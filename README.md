# QGNAG

**Computations with quantum groups at a non-abelian group**: Drinfeld doubles, simple and Verma modules, characters, Hilbert series and blocks. A [GAP](https://www.gap-system.org) package.

![Build Status](https://github.com/juniors90/QGNAG/actions/workflows/CI.yml/badge.svg)
![Docs Status](https://github.com/juniors90/QGNAG/actions/workflows/docs.yml/badge.svg)
[![codecov](https://codecov.io/gh/juniors90/QGNAG/graph/badge.svg?token=FWGGKQ46IC)](https://codecov.io/gh/juniors90/QGNAG)
[![issues](https://img.shields.io/github/issues/juniors90/QGNAG?color=teal)](https://github.com/juniors90/QGNAG/issues)
[![GitHub contributors](https://img.shields.io/github/contributors/juniors90/QGNAG?color=green)](https://github.com/juniors90/QGNAG/graphs/contributors)
[![Forks](https://img.shields.io/github/forks/juniors90/QGNAG)](https://github.com/juniors90/QGNAG/network/members)
[![star](https://img.shields.io/github/stars/juniors90/QGNAG?color=yellow)](https://github.com/juniors90/QGNAG/stargazers)
[![Binder](https://mybinder.org/badge_logo.svg)](https://mybinder.org/v2/gh/juniors90/QGNAG/HEAD?urlpath=notebooks%2Fqgnag%2Fexamples%2FTETRAHEDRON%2FKAZHDANLUSZTIG%2Funified%2FKazhdan-Lusztig_unificado.ipynb)

## About

QGNAG accompanies the paper *On the structure of simple and Verma modules for the tetrahedron small quantum group* (see [Citing](#citing)). It implements, for the Drinfeld double $\mathcal{D}(G)$ of a non-abelian group $G$ acting on a braided vector space $V$, the computations needed to study the modules over the bosonization of the Nichols algebra $\mathfrak{B}(V)$:

- the Nichols algebra and its Gröbner basis,
- the simple $\mathcal{D}(G)$-modules and their fusion rules,
- the Verma modules $V(\lambda)$, their socles and characters,
- the Hilbert series of the simple modules and their palindromicity,
- the Verma characters in terms of the irreducible ones, and the inverse relation,
- the permutation $p$ and its compatibility with the fusion rules,
- the decomposition of the category of representations into blocks.

The main example is the **tetrahedron rack** $\mathcal{T}_4$, with $G = \mathbb{F}_4 \rtimes_\omega C_6$: a Nichols algebra of dimension 72 and 56 simple $\mathcal{D}(G)$-modules. The same functions have also been run on the Fomin–Kirillov algebra over $\mathbb{S}_3$.

## Requirements

- [GAP](https://www.gap-system.org) 4.13.1 (the version used to develop and test the package).
- The GAP package [GBNP](https://www.gap-system.org/Packages/gbnp.html), used for the Gröbner basis computations.
- To build the manual: the packages `AutoDoc` and `GAPDoc`.

## Installation

Clone the repository inside the `pkg` directory of your GAP installation:

```bash
cd <path-to-gap>/pkg
git clone https://github.com/juniors90/QGNAG.git qgnag
```

and load it from GAP:

```gap
LoadPackage( "QGNAG" );
```

## Quick start

The best way to start is the notebook with the complete tetrahedron computation. You can run it online without installing anything:

[![Binder](https://mybinder.org/badge_logo.svg)](https://mybinder.org/v2/gh/juniors90/QGNAG/HEAD?urlpath=notebooks%2Fqgnag%2Fexamples%2FTETRAHEDRON%2FKAZHDANLUSZTIG%2Funified%2FKazhdan-Lusztig_unificado.ipynb)

The notebook follows the sections of the paper: weights and fusion rules, the main loop (Verma modules, socles and characters), the permutation $p$, the quantum polynomials, the blocks and the Hilbert series. Every step ends with checks against the values printed in the paper.

## GAP files

All the GAP files used for our computations are stored in the [`gap`](gap) directory, together with the corresponding documentation. The most relevant ones are

| File | What it does |
|---|---|
| [`affinedouble.gi`](gap/affinedouble.gi) | Computes the Gröbner basis for the Nichols algebra $\mathfrak{B}(\mathrm{Aff}(4,\omega),-1)$. |
| [`fusion.gi`](gap/fusion.gi) | Computes the fusion rules of the simple $\mathcal{D}(G)$-modules $\lambda\in\Lambda$. |
| [`socle.gi`](gap/socle.gi) | Defines the Verma module $V(\lambda)$ and computes the socle $S(\lambda)\subset V(\lambda)$. It also calculates $\dim S(\lambda)$, determines the characters $\operatorname{char} S(\lambda)$ and defines the top-to-bottom permutation $p\colon\Lambda\to\Lambda$. It also computes its Hilbert series $\widetilde{H}(\lambda)$ and checks whether it is palindromic. |
| `quantumpols.gi` *(in progress)* | Expresses the Verma characters $\operatorname{char} V(\mu)$ in terms of the irreducible characters $\operatorname{char} L(\lambda)$, $\lambda,\mu\in\Lambda$. It also inverts this relation, expressing $\operatorname{char} L(\lambda)$ as a combination of the $\operatorname{char} V(\mu)$. |
| [`braided.gi`](gap/braided.gi) | Checks if $p$ is compatible with the fusion rules in $\mathrm{Rep}\,\mathcal{D}(G)$. |
| [`blocks.gi`](gap/blocks.gi) | Defines an equivalence relation between the weights and splits the category $\mathrm{Rep}\,\mathcal{D}(G)$ into blocks. |

Each `.gi` file (implementation) comes with a `.gd` file (declarations and documentation).

## Conventions

- Every global function of the package starts with the prefix `QGNAG_`, for example `QGNAG_Character` or `QGNAG_HSPalindromic`.
- Functions are declared in a `.gd` file with `DeclareGlobalFunction` and implemented in the matching `.gi` file with `InstallGlobalFunction`. The notebooks only call functions.
- The documentation is written in the `#!` comments of the `.gd` files and built with [AutoDoc](https://docs.gap-system.org/pkg/autodoc/doc/chap0.html).

## Documentation

The manual is generated from the `.gd` files. To build it locally:

```bash
cd <path-to-gap>/pkg/qgnag
gap makedoc.g
```

## Citing

If you use QGNAG in your work, please cite the paper:

```bibtex
@unpublished{GarciaIglesiasFerreira,
  author = {Garc{\'i}a Iglesias, A. and Ferreira, J. D.},
  title  = {On the structure of simple and {V}erma modules for the tetrahedron small quantum group},
  note   = {Preprint}
}
```

## Contributors

Credits go to these people:

<a href="https://github.com/juniors90/QGNAG/graphs/contributors">
  <img src="https://contrib.rocks/image?repo=juniors90/QGNAG" />
</a>

See also [A. García Iglesias](https://github.com/agustingarcia8).

## License

The license of the package is yet to be chosen by the authors. The usual choice for GAP packages is the GNU General Public License v2 or later, which is the license of GAP itself.