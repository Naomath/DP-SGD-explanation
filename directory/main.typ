#import "@preview/slydst:0.1.5": *
#import "@preview/algorithmic:1.0.7"
#import "algorithmic.typ"
#import algorithmic: style-algorithm, algorithm-figure

#show: style-algorithm
#show: slides.with(
  title: "Deep Learning with Differential Privacy",
  subtitle: none,
  date: "2025/12/16",
  authors: "GOTO Naoto",
  ratio: 16/9,
  subslide-numbering: "(i)",
)

#set text(size: 16pt)
#let blink(x, y) = text(blue, link(x, y))
#let otheorem(x) = theorem(x, fill-header: orange.lighten(65%))

#show raw: set block(fill: silver.lighten(65%), width: 100%, inset: 1em)

== Outline

#outline()

= Differential Privacy 

== Overview

- Differential Privacy (DP) provides a mathematical guarantee that the output of an algorithm does not significantly change when a single individual's data is added or removed.

- Privacy is not supposed to be guanteed for a specific attack or situation, and it  

- Privacy guarantee is expressed as (ε, δ)-DP, where smaller values indicate stronger privacy.

- Enables a balance between privacy and utility, tunable through the privacy budget ε.

== Definitions

#definition(title: "Adjacent Databases")[
  Two databases $D$ and $D'$ are said to be *adjacent* if they differ in at most one individual's record.  
]

#definition(title: "Differential Privacy")[
  A randomized mechanism $cal(M):cal(D) arrow cal(R)$ with domain $cal(D)$ and range $cal(R)$ satisfies $(epsilon, delta)$-differential privacy if for any two adjacent inputs $d, d' in cal(D)$ and for any subset of outputs $S subset.eq cal(R)$ it holds that

  $
  upright(Pr)[cal(M)(d) in S] lt.eq e^(epsilon) upright(Pr)[cal(M)(d') in S] + delta
  $
]

== How to interpret the definition

- When $epsilon$ is small ($e ^ epsilon approx 1 + epsilon approx 1$), the output distributions of two adjacent databases are indistinguishable, and it becomes difficult to infer the different record between their records. 

- A randomized algorithm does not produce a fixed value; instead, it defines a distribution over possible outputs.

- $delta$ is the possibility that plain $epsilon$-differential privacy is broken.

- Representing the outputs as subsets is standard from a mathematical perspective.

== Setup for an Example

#definition(title: [$l_1$-sensitivity])[
  $
   ||x-y||_1 = sum_(i=1..k)|x_i - y_i| 
  $

  The $l_1$-sensitivity of a function $f: cal(D) arrow RR^k$ is :
  $
  Delta f = max_("adjacent" x,y) ||x-y||_1
  $
]

When $f$ is average function and the value in a record changes from 0 to 10 while the database contains 5 records, $Delta f = 10 / 2 = 5$.



#definition(title: [The Laplace Distribution])[
  The Laplace Distribution (centered at 0) with scale $b$ is the distribution with probability density function:
  $
    op("Lap")(x|b) = 1/(2b) exp(-frac(|x|,b))
  $
  #align(center, image("images/laplace.png", height: 60%))
]

Laplace mechanism is a basic randomized mechanism.
#definition(title: [The Laplace Mechanism])[
  Given any function $f: cal(D) arrow RR^k$, the Laplace mechanism is defined as:
  $
    cal(M)_L (x,f,epsilon) = f(x) + (Y_1,...,Y_k)
  $
  where $Y_i$ are i.i.d. random variables drawn from $op("Lap")((Delta f) /epsilon)$
]
The proof that the Laplace mechanism satisfies $(epsilon,0)$-dp is provided on p.32 in privacy book #cite(<book>) .


== Example: Laplace Mechanism for census

Suppose we wish to calculate which first
names, from a list of 10,000 potential names, were the most common
among participants of the 2010 census. This question can be represented as a query $f : cal(D) arrow RR^10000$. This is a histogram query, and so has sensitivity $∆f = 1$, since every person can only have at most one first name. 

Set $epsilon = 1, b=(Delta f) / epsilon = 1$, and appling laplace mechanism for (1,0)-dp, with 95% probability, the error is within $plus.minus 12.2$. Considering the number of participants is 300,000,000, this error size is good.

#pagebreak()
The error estimation is computed as follows:

If $Y ~ op("Lap")(b)$, then:
$
  upright(Pr[|Y| gt.eq t dot b]) = exp(-t)
$

We would like to keep the probability that any of the 10,000 names incurs an error below 0.05 (i.e., 5%)
$
  10000 dot e^(-t) lt.eq 0.05
$
Solve this expression, $t gt.eq ln (200000) approx 12.2$.

The probability that any conut error of a name exceeds 12.2 is 5%.

== Gaussian Mechanism
#definition(title: [$l_2$-sensitivity])[
  $
   ||x-y||_2 = sqrt(sum_(i=1..k)|x_i - y_i|^2 ) 
  $
  The $l_2$-sensitivity of a function $f: cal(D) arrow RR^k$ is :
  $
  Delta_2 (f) = max_("adjacent" x,y) ||x-y||_2
  $
]

The sensitivity is always a scalar, regardless of $l_1$ or $l_2$.

#definition(title: [Gaussian Mechanism])[
  Given any function $f: cal(D) arrow RR^k$, the Gaussian mechanism is defined as:
  
  $cal(M)_G (x,f,sigma) = f + (Y_1,...,Y_k)$

  where $Y_i ~ cal(N)(0, sigma^2)$. 
]

#otheorem()[
  Let $epsilon in (0, 1)$ be arbitrary.
  For any constant $c$ such that $c^2 > 2 ln(1.25 / delta)$
  the Gaussian mechanism with noise parameter $sigma >= c dot frac(Delta_2(f), epsilon)$ achieves $(epsilon, delta)$-differential privacy.
]
In a common situaion, privacy budget $(epsilon, delta)$ is provided, and then $sigma$ is computed.
There are infinitely many $(epsilon, delta)$ pairs that satisfy this condition.

The proof that this theorem is provided on p.261 of privacy book#cite(<book>).

== Basic Composition

#otheorem()[
  Let $cal(M)_i:cal(D) arrow cal(R)_i$ is an $(epsilon_i, delta_i)$-differentially private alogorithm for $i in [k]$. THen if $cal(M)_[k]: cal(D) -> product_(i=1..k)cal(R)_i$ is defined to be $cal(M)_[k](x) = (cal(M)_1 (x),...,cal(M)_k (x))$, then $cal(M)_k$ is $(sum_(i=1..k)epsilon_i, sum_(i=1..k)delta_i)$-differentially private.
]

$epsilon$ and $delta$ accumulate when multiple mechanisms are applied to the same database.
This is intuitive if we think about repeatedly issuing the same query in the census example. 

*OKIMOCHI*: simply aggregating upper bound, not tight

== Why Composition Theorems Matter?

- Applying mechanisms to the same database for multiple times is a common situation such as deep learning.

- Estimating an upper bound of multiple mechanisms *tightly* is necessary for evaluating it with small $(epsilon, delta).$, and is always an issue.


== Advanced Composition

A method to evaluate $(epsilon, delta)$ more tightly than basic composition

#otheorem()[
  For every $epsilon > 0, delta, delta' > 0$, and $k in NN$, the calss of $(epsilon, delta)$-differentially private mechanism is $(epsilon', k delta + delta')$-differentially private under k-fold adaptive composition, for
  $
    epsilon' = sqrt(2k ln(1 text("/") delta')) epsilon + k epsilon(e^epsilon - 1)
  $
]
The proof of this theorem is on p.51 in privacy book #cite(<book>).

Adaptive composition assumes a more reasonable attack situation where an adversary can adaptively select the databases and queries, *considering previous results*.

#corollary()[
  Given target privacy paramter $0 < epsilon' < 1$ and $delta' > 0$, to ensure $(epsilon', k delta+delta')$ cumulative privacy loss over k mechanisms, it suffices that each mechanism is $(epsilon, delta)$-differentially private, where
  $
    epsilon = frac(epsilon',2sqrt(k ln(1 text("/") delta')))
  $
]

As the same as Gaussian mechanism, it has many $(epsilon, delta, epsilon', delta')$ pairs.

*OKIMOCHI* : An expectation of each privacy loss is bounded, and the total privacy loss is tail-bounded.

Roughly speaking.....

Privacy loss is defined: $L_i = log frac(upright(Pr)[cal(M)_i(x)= xi], upright(Pr)[cal(M)_i(y) = xi])$

With technical caluculation taking account into each step is $(epsilon, delta)$-dp,
$
  EE[L_i] lt.eq epsilon (e^epsilon - 1)
$

#pagebreak()
Using Azuma's inequality, we have
$
  upright(Pr)[sum_i L_i> epsilon'] lt.eq e^(-z^2/2) = delta'
$
where
$
  epsilon' = k epsilon(e^epsilon - 1) + z sqrt(k) epsilon
$
Solving this inequality yields the theorem.

== Moment Accountant
A method to keeps track of a bound on the moments of the privacy loss, introduced in today's rc paper #cite(<dpsgd>)

#definition(title: $alpha_cal(M)(lambda)$)[
  $L$ is privacy loss of mechanism $cal(M)$. We define the $lambda^(t h)$ moment $alpha_cal(M) (lambda)$ as the log of the moment generating function:
  $
    alpha_cal(M)(lambda) = log EE[e ^(lambda L)]  
  $
]

#otheorem()[
  *Composibility*:
  Suppose a mechanism $cal(M)$ consists of $cal(M)_1,..,cal(M)_k$.
  $
    alpha_cal(M)(lambda) lt.eq sum_(i=1..k) alpha_cal(M)_i (lambda)
  $
  *Tail bound*: For any $epsilon > 0$, the mechanism $cal(M)$ is $(epsilon, delta)$-dp for
  $
    delta = min_lambda exp(alpha_cal(M) (lambda) - lambda epsilon) 
  $
]

This theorem indicates that a *tight* tail bound can be computed by tracking $alpha_cal(M)_i (lambda)$ in each step.

This method also can yields advanced composition theorem.

== Subsampling
Subsampling is a procedure where a random subset of the database is selected before applying a machanism.

#otheorem()[
  When the sampling probability is $q$ and $q$ is sufficiently small, privacy is amplified as follows:
  $
    (epsilon, delta) arrow.long^text("subsamling") (epsilon/q, delta/ q)
  $ 
]
The exact amplification rate depends on the subsampling method. #cite(<amplification>)

= Paper 

== Paper Overview
Title: Deep Learning for Differential Privacy #cite(<dpsgd>)

- This paper introduces DP-SGD, an deep learning optimizer which gurantees differential privacy

- Nowadays, DP-SGD is the most common and traditional method to apply differential privacy to machine learning

== Introduction




== Deep Learning
#set text(size: 12pt)
#algorithm-figure(
  "",
  vstroke: .5pt + luma(200),
  {
    import algorithmic: *
    
    Input("Input", [Dataset $D = {x_1,..,x_N}$, loss function $cal(L)(theta) = 1/N sum_i cal(L)(theta, x_i)$, learning rate $eta$, batch size $B$, number of epochs $T$])
    Text([Initialize model parameters $theta$])
    For($i < T$,{
      Text([Shuffle the Dataset $D$])
      For([each mini-batch $cal(B) subset D$],{
        LineComment(Assign[$bold(g)$][$nabla_theta cal(L)(theta, cal(B))$], [compute the loss and its gradient])
        LineComment(Assign([$theta$],[$theta - eta bold(g)$]), [update parameters by an optimizer])
      })
     
    })
    
    Input("Output",[$theta$])
  }
)

The optimizer is SGD in this example, but nowadays the most common optimizer is AdamW.

== DP-SGD
#algorithm-figure(
  "",
  vstroke: .5pt + luma(200),
  inset: 0.3em,
  {
    import algorithmic: *
    
    Input("Input", [Dataset $D = {x_1,..,x_N}$, loss function $cal(L)(theta) = 1/N sum_i cal(L)(theta, x_i)$, learning rate $eta$, group size $L$, number of mini-batch steps $T$, noise scale $sigma$, gradient norm bound $C$])
    Text([Initialize model parameters $theta_0$])
    For($i < T$,{
      Text([Take a random sample $L_t$ with sampling probability $L/N$])
      Text([For each $i in L_t$, $bold(g)_t (x_i) arrow.l nabla_theta_t cal(L) (theta_t, x_i)$] )
      LineComment([$overline(bold(g))_t (x_i) arrow.l bold(g)_t (x_i) text("/") max (1, frac(||bold(g)_t(x_i)||_2, C) )$],[clip gradient])
      LineComment([$tilde(bold(g))_t (x_i) arrow.l 1/L (sum_i  overline(bold(g))_t (x_i) + cal(N)(0, sigma^2C^2 bold(I)))$],[add noise])
      LineComment([$theta_(t_1) arrow.l theta_t - eta_t tilde(bold(g))_t$],[update parameters by SGD])
    })
    
    Input("Output",[$theta_T$ and compute the overall privacy cost ($epsilon, delta$) using a privacy accounting method])
  }
)
#set text(size: 15pt)

If the noise level $sigma$ is 0, Algorithm 2 is almost Algorithm 1. 

Noise guarantees privacy, but decays model training.

#otheorem()[
  There exist constants $c_1$ and $c_2$ so that given the sampling probability $q = L/N$ and the number of steps $T$, for any $epsilon < c_1q^2T$, Algorithm 2 is $(epsilon, delta)$-dp for any $delta > 0$ if we choose
  $
    sigma gt.eq c_2 frac(q sqrt(T log(1/delta)),epsilon)
  $
]
The theorem is proved by moment accountant.

*OKIMOCHI* : Limiting Gaussian mechanism and considering subsampling, more tight upper bound is given to $alpha_cal(M)(lambda)$ than advanced composition theorem.

Advanced composition assumes any $(epsilon, delta)$-dp mechanism, and is also trackable by moment account, which is not special to DP-SGD.

== DP-SGD vs Advanced Composition
In DP-SGD, noise level (smaller is better for model's performance) is
$
  sigma_D = cal(Omega)(frac(q sqrt(T log(1/delta)),epsilon))
$
Calculating $(epsilon,delta)$ of Algorithm 2 by advanced composition and subsampling, noise level is 
$
  sigma_A = cal(Omega)(frac(q sqrt(T log(1/delta) log(T/delta)),epsilon))
$
With the same privacy budget$(epsilon,delta)$, $sigma_A < sigma_D$

== Experiment 
The experiments are conducted in two situations.
=== 1.MNIST
Testing how well a trained model classifies $28 times 28$ size grey-level images, handwrittend digits, into 10 classes (0,1,..,9).

#align(center, image("images/MNIST.png", height: 50%))

=== 2.CIFAR-10
Testing how well a trained model classifies $32 times 32$ color (RGB) images of natural objects into 10 classes.

#align(center, image("images/CIFAR-10.png", height: 68%))


== MNIST


= References

== References
#set text(size: 11pt)
#bibliography("refs.bib")
