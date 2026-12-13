# Reading Circle: Deep Learning with Differential Privacy

Slides for the reading circle on **"Deep Learning with Differential Privacy"** (Abadi et al., CCS 2016), the paper that introduced **DP-SGD** and the **moments accountant**.

- **Presenter:** GOTO Naoto
- **Date:** 2025/12/16
- **Slides:** [slide.pdf](slide.pdf) (57 pages, 16:9)

## Paper

> M. Abadi, A. Chu, I. Goodfellow, H. B. McMahan, I. Mironov, K. Talwar, L. Zhang.
> *Deep Learning with Differential Privacy.* ACM CCS 2016, pp. 308–318.
> https://doi.org/10.1145/2976749.2978318

## Contents

1. **Differential Privacy**: the basics you need before reading the paper
   - Why older anonymization methods (removing identifiers, k-anonymity) fall short
   - Definitions of adjacent databases and (ε, δ)-differential privacy
   - Sensitivity and the Laplace and Gaussian mechanisms, with a census example
   - The trade-off between privacy and utility
   - Basic and advanced composition, and amplification by subsampling
2. **Overview**: what DP-SGD protects and why it matters (Opacus)
3. **Theoretical Background**
   - Standard SGD compared with DP-SGD (per-example gradient clipping plus Gaussian noise)
   - Moments accountant: composability, tail bound, and the bound for the subsampled Gaussian
   - Why it gives tighter bounds than advanced composition
   - How to track (ε, δ) during training
4. **Experiments**
   - MNIST: DP-PCA, then a network with one 1,000-unit hidden layer
   - CIFAR-10: convolutional layers pre-trained on CIFAR-100, then fully-connected layers trained with DP-SGD
5. **Discussion**: Rényi DP as today's standard, and follow-up work

Notes marked **OKIMOCHI** in the slides give the intuition behind a result. They are not formal statements.

## Prerequisites

You only need basic probability: expectation, moment generating functions and tail bounds. Knowing how SGD trains a neural network also helps. The slides introduce all the differential privacy you need.

## Repository Layout

```
.
├── README.md
├── slide.pdf            # compiled slides
└── goto/
    ├── main.typ         # slide source (Typst)
    ├── algorithmic.typ  # local copy of the typst-algorithmic package (MIT)
    ├── refs.bib         # bibliography
    └── images/          # figures (datasets, architectures, results from the paper)
```

## Building the Slides

The slides are written in [Typst](https://typst.app/) with the [`slydst`](https://typst.app/universe/package/slydst) slide template. Typst downloads the package automatically the first time you compile.

```sh
typst compile goto/main.typ slide.pdf
```

`slide.pdf` was built with Typst 0.14.0.

## References

- C. Dwork, A. Roth. *The Algorithmic Foundations of Differential Privacy.* 2014. [PDF](https://www.cis.upenn.edu/~aaroth/Papers/privacybook.pdf). The slides cite its page numbers for proofs.
- B. Balle, G. Barthe, M. Gaboardi. *Privacy Amplification by Subsampling: Tight Analyses via Couplings and Divergences.* NeurIPS 2018.
- C. Dwork, K. Talwar, A. Thakurta, L. Zhang. *Analyze Gauss: Optimal Bounds for Privacy-Preserving Principal Component Analysis.* STOC 2014.
- I. Mironov. *Rényi Differential Privacy.* IEEE CSF 2017.
- A. Yousefpour et al. *Opacus: User-Friendly Differential Privacy Library in PyTorch.* arXiv:2109.12298, 2021.
