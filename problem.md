# Bellissard’s conjecture for the critical Aubry–André spectrum

### Field

Mathematical physics and condensed matter physics — quasiperiodic Schrödinger operators, critical spectral geometry.

### Statement

For an irrational frequency $\alpha\in(0,1)$, let $H_\alpha$ act on $\ell^2(\mathbb Z;\mathbb C)$ by

$$
(H_\alpha u)_n=u_{n+1}+u_{n-1}+2\cos(2\pi\alpha n)\,u_n.
$$

This is the critical Aubry–André (almost Mathieu or Harper) operator with unit hopping. The phase is fixed at zero since the full-line spectrum is phase independent for irrational $\alpha$ [2]. Write $\Sigma_\alpha=\sigma(H_\alpha)\subset\mathbb R$ and $D(\alpha)=\dim_{\mathrm H}\Sigma_\alpha$.

**Prove or disprove the almost-everywhere form of Bellissard's conjecture** [1, Remark 1.2(i)].

$$
\exists\,\kappa\in(0,1/2]\quad
\text{such that}\quad D(\alpha)=\kappa
\quad\text{for Lebesgue-almost every irrational } \alpha\in(0,1).
$$

The same $\kappa$ must work on a full-measure set. An existence proof suffices. No numerical value for $\kappa$ is required. The dimension here is that of the infinite-volume energy set. Dimensions of individual spectral measures, the density-of-states measure and eigenfunction participation exponents are separate observables.

### Best known result

Helffer, Liu, Qu and Zhou [3, Theorem 1.1] proved positivity on a dense set of frequencies of positive Hausdorff dimension. Becker, Jitomirskaya and Krasovsky [2, Theorem 1.1] proved $D(\alpha)\le 1/2$ for every irrational frequency. Their October 2026 preprint [4, Theorem 1.1] also gives finite $1/2$-dimensional Hausdorff measure in the critical almost Mathieu case.

Qu and Wang [1, Theorem 1.1, 25 November 2026 preprint] report an absolute $d>0$ such that $D(\alpha)\ge d$ for almost every frequency. They explicitly restate the constant-dimension conjecture immediately afterwards. Even taking both bounds together leaves open whether the dimension varies within $[d,1/2]$ on sets of positive measure. Exceptional frequencies matter here. For example, [5, Theorem 1(1)] implies zero dimension when the continued-fraction denominators satisfy $\limsup_n (\log q_{n+1})/q_n>0$.

### Why it matters

At the self-dual point, the spectrum has zero length, yet its fine structure depends strongly on the arithmetic of the modulation [2,5]. The question asks whether a single fractal exponent describes the energy set for a typical modulation frequency. An analogous result for a step-function Sturmian potential [6] uses a different spectral hierarchy.

### How an answer can be checked

Submit a proof of the displayed statement or its negation. In the affirmative direction, one sufficient route is to justify the stated range almost everywhere and prove, for each rational $r$, that either $D<r$ almost everywhere or $D\ge r$ almost everywhere. Countably many cuts then determine one common value. In the negative direction it suffices, for example, to place $D<r$ and $D\ge r$ on two sets of positive Lebesgue measure for one fixed $r$. A pair of exceptional frequencies, fits to rational approximants, or a proof of the bounds alone cannot decide the question.

The accompanying Lean 4 package defines the bounded operator and the full target and proves the cut reduction. Its proposed checker accepts an exported proof of either polarity after statement comparison, an axiom check and kernel replay. The calibration proof earns no solution credit. Written arguments require expert review, including any transfer from finite approximants and any use of preprint results.

### Sources

1. Y. Qu and P. Wang, *Almost sure lower bound for the Hausdorff dimension of the spectrum of critical AMO* (2026), Theorem 1.1 and Remark 1.2(i). https://arxiv.org/abs/2611.33930
2. S. Becker, S. Jitomirskaya and I. Krasovsky, *Critical almost Mathieu operator: hidden singularity, gap continuity, and the Hausdorff dimension of the spectrum*, version 2 (18 September 2026), introduction and Theorem 1.1. https://arxiv.org/html/1909.04429v2
3. B. Helffer, Q. Liu, Y. Qu and Q. Zhou, *Positive Hausdorff dimensional spectrum for the critical almost Mathieu operator* (2018), Theorem 1.1 and Remark 1.2. https://arxiv.org/abs/1804.01658
4. S. Becker, S. Jitomirskaya and I. Krasovsky, *Hidden Singularity and Fractal Dimensions for Extended Harper Operators* (26 October 2026), Theorem 1.1 at $\lambda=(0,1,0)$. https://arxiv.org/abs/2610.35822
5. A. Avila, Y. Last, M. Shamis and Q. Zhou, *On the abominable properties of the almost Mathieu operator with well approximated frequencies*, Duke Math. J. **173** (2024), Theorem 1. https://arxiv.org/abs/2110.07974
6. D. Damanik and A. Gorodetski, *Almost Sure Frequency Independence of the Dimension of the Spectrum of Sturmian Hamiltonians*, Commun. Math. Phys. **337** (2015), Theorem 1.2. https://arxiv.org/abs/1406.4810
