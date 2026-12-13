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

#set heading(numbering: "1.")


#let outline(..highlights) = {
  let highlight-list = highlights.pos()
  
  show std.outline.entry: it => {
    let should-highlight = false
    
    // it.element で見出し要素にアクセスし、その body を取得
    if it.element != none and it.element.has("body") {
      let heading-text = it.element.body.text
      
      for term in highlight-list {
        if term in heading-text {
          should-highlight = true
          break
        }
      }
    }
    
    if should-highlight {
      text(weight: "bold", size: 1.1em)[#it]
    } else {
      it
    }
  }
  
  std.outline()
}



#show heading.where(level: 1): set block(breakable: true)


#set text(size: 16pt)
#let blink(x, y) = text(blue, link(x, y))
#let otheorem(x) = theorem(x, fill-header: orange.lighten(65%))

#show raw: set block(fill: silver.lighten(65%), width: 100%, inset: 1em)

== Outline

#outline()

= Differential Privacy <highlight>

== Problem Setting
#set text(size: 11pt)
- Large-scale datasets containing personal information are widely used. Such datasets often include sensitive data, such as medical records, purchase histories, and location information.

- Directly releasing raw data poses serious privacy risks. Traditionally, the following approaches have been used to mitigate these risks:
  - Removal of personal identifiers (e.g., names or IDs)
  - Publication of aggregated statistics
  - Data anonymization techniques such as k-anonymity
- However, these methods suffer from fundamental limitations:

  - Individuals can still be re-identified using auxiliary or external information

  - Privacy guarantees are not rigorously or formally defined

  - Security often depends on assumptions about the adversary’s knowledge

- Thus, traditional anonymization techniques cannot provide strong, mathematically provable privacy guarantees.

#set text(size: 15pt)

== DP's Goal
The fundamental goal of privacy-preserving data analysis is the following:

*The outcome of an analysis should not change significantly depending on whether any single individual’s data is included in the dataset.*

If this condition holds, an adversary cannot learn much about a specific individual from the released results.

Differential privacy provides a formal and mathematical framework to capture this intuition.

== Conceptual Idea
#set text(size: 12pt)
A certain analysis $f: cal(D) arrow RR$, for example taking the average of ages of a certain group, gives a fix number.

$r_("diff")$ is a record, which the database $D_1$ includes but $D_2$ does not, and it's the only difference of two databases.

If an adversary knows the output of $f(D_1)$ and $f(D_2)$, just checking the value $f(D_("unknown"))$, he may know which database $D_("unknown")$ is $D_1$ or $D_2$ .

#align(center, image("images/concept.jpeg", height: 45%))

#set text(size: 15pt)

#pagebreak()
Now, a certain analysis $f$ and target database domain $D$ is provided, and $r.v. $ is subject to probability distribution.

Differential privacy gives the metric $epsilon$ to $(f, D, r.v.)$ as the similiality of the output ditributions of any adjacent databases $D_1,D_2$.
$
  max_s frac(upright(Pr)[f(D_1) + r.v. = s], upright(Pr)[f(D_2) + r.v. = s]) < e^epsilon
$

== Definitions

#definition(title: "Adjacent Databases")[
  Two databases $D$ and $D'$ are said to be *adjacent* if they differ in at most one individual's record.  
]

#definition(title: [($epsilon$,0)-differential privacy])[
  A randomized mechanism $cal(M):cal(D) arrow cal(R)$ with domain $cal(D)$ and range $cal(R)$ satisfies $(epsilon, 0)$-differential privacy if for any two adjacent inputs $d, d' in cal(D)$ and for any subset of outputs $S subset.eq cal(R)$ it holds that

  $
  upright(Pr)[cal(M)(d) in S] lt.eq e^(epsilon) upright(Pr)[cal(M)(d') in S] 
  $

]

== How to interpret the definition

- When $epsilon$ is small ($e ^ epsilon approx 1 + epsilon approx 1$), the output distributions of two adjacent databases are indistinguishable, and it becomes difficult to infer the different record between their records. 

- A randomized algorithm does not produce a fixed value; instead, it defines a distribution over possible outputs.

- Representing the outputs as subsets is standard from a mathematical perspective.

== Definitions
The ratio of $cal(M)(d)$ and $cal(M)(d')$ may not be able to bounded by $e^epsilon$ in some cases.

General definition which allows a ceretain failure probability $delta$ follows:


#definition(title: [($epsilon$,$delta$)-differential privacy])[
  A randomized mechanism $cal(M):cal(D) arrow cal(R)$ with domain $cal(D)$ and range $cal(R)$ satisfies $(epsilon, delta)$-differential privacy if for any two adjacent inputs $d, d' in cal(D)$ and for any subset of outputs $S subset.eq cal(R)$ it holds that

  $
  upright(Pr)[cal(M)(d) in S] lt.eq e^(epsilon) upright(Pr)[cal(M)(d') in S] + delta
  $

]


== Setup for Laplace Mechanism

#definition(title: [$l_1$-sensitivity])[
  $
   ||x-y||_1 = sum_(i=1..k)|f(x_i) - f(y_i)| 
  $

  The $l_1$-sensitivity of a function $f: cal(D) arrow RR^k$ is :
  $
  Delta f = max_("adjacent" x,y) ||x-y||_1
  $
]

Ex.1) $f$ is average function and the value in a record changes from 0 to 10 while the database contains $N$ records, $Delta f = 10 / N $.

Ex.2) $f$ is counting query such as counting how many people who has a certain attribute, $Delta f = 1$.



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

Set $epsilon = 1, b=(Delta f) / epsilon = 1$, and applying laplace mechanism for (1,0)-dp, with 95% probability, the error is within $plus.minus 12.2$. Considering the number of participants is 300,000,000, this error size is good.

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
   ||x-y||_2 = sqrt(sum_(i=1..k)|f(x_i) - f(y_i)|^2 ) 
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
In a common situaion, privacy budget $(epsilon, delta)$ is provided, and then the smallest $sigma$ is computed:
$
  c = 2 ln(1.25 text("/") delta) \
  sigma = c dot Delta_2(f) text("/") epsilon
$

The proof of this theorem is provided on p.261 of privacy book#cite(<book>).

== Trade-off between Privacy and Utility
#set text(size: 14pt)
In Laplace Mehchanism, $r.v. ~ text("Lap")(0, Delta f text("/") epsilon)$, and the variance is:
$
  sigma^2 = 2(frac(Delta f,epsilon))^2
$

In Gaussian Mechanism $r.v ~ cal(N)(0,sigma ^2)$ and the variance is :
$
  sigma ^2 = (2 ln(1.25 / delta))^2 dot (frac(Delta_2 (f),epsilon))^2
$

A small $epsilon$ provides strong privacy but results in a large variance, which weakens the utility of the final outputs. Conversely, a large $epsilon$ improves utility at the cost of weaker privacy. This relationship suggests a natural trade-off between privacy and utility.

#set text(size: 15pt)
== Basic Composition
$epsilon$ and $delta$ accumulate when multiple mechanisms are applied to the same database.

#otheorem()[
  Let $cal(M)_i:cal(D) arrow cal(R)_i$ is an $(epsilon_i, delta_i)$-differentially private alogorithm for $i in [k]$. Then if $cal(M)_[k]: cal(D) -> product_(i=1..k)cal(R)_i$ is defined to be $cal(M)_[k](x) = (cal(M)_1 (x),...,cal(M)_k (x))$, then $cal(M)_k$ is $(sum_(i=1..k)epsilon_i, sum_(i=1..k)delta_i)$-differentially private.
]
This is intuitive if we think about repeatedly issuing the same query in the census example.
The average of multiple outputs is close to true value.

*OKIMOCHI*: simply aggregating upper bound, not tight

== Why Composition Theorems Matter?

- Applying mechanisms to the same database for multiple times is a common situation such as deep learning.
  - And, guaranteeing privacy of composed algorithm by metrics is the advantage of DP, compared to other privacy perserving way such as $k$-anonymity.

- Computing an upper bound of multiple mechanisms *tightly* is necessary for evaluating it with small $(epsilon, delta)$ to state that "This mechanism considers privacy enough", and is always subject to dispute.


== Advanced Composition

A method to evaluate $(epsilon, delta)$ more tightly than basic composition.

#otheorem()[
  For every $epsilon > 0, delta, delta' > 0$, and $k in NN$, the calss of $(epsilon, delta)$-differentially private mechanism is $(epsilon', k delta + delta')$-differentially private under $k$-fold adaptive composition, for
  $
    epsilon' = sqrt(2k ln(1 text("/") delta')) epsilon + k epsilon(e^epsilon - 1)
  $
]
If $epsilon << 1$, $epsilon' approx sqrt(2k ln(1 text("/") delta')) epsilon$, and, on the other hand, $epsilon' = k epsilon$ in basic composition.

The proof of this theorem is on p.51 in privacy book #cite(<book>).

Adaptive composition assumes a more reasonable attack situation where an adversary can adaptively select the databases and queries, considering previous results.

#corollary()[
  Given target privacy paramter $0 < epsilon' < 1$ and $delta' > 0$, to ensure $(epsilon', k delta+delta')$ cumulative privacy loss over $k$ mechanisms, it suffices that each mechanism is $(epsilon, delta)$-differentially private, where
  $
    epsilon = frac(epsilon',2sqrt(k ln(1 text("/") delta')))
  $
]

As the same as Gaussian mechanism, it has many $(epsilon, delta, epsilon', delta')$ pairs.

*OKIMOCHI* : An expectation of each privacy loss is bounded, and the total privacy loss is tail-bounded.

Considering the space where $(epsilon,0)$-dp is hold,  roughly speaking...

Privacy loss is defined: $L_i (xi) = log frac(upright(Pr)[cal(M)_i (x)= xi], upright(Pr)[cal(M)_i (y) = xi])$

Following the definition of DP, $|L_i| lt.eq epsilon$

With technical caluculation taking account into each step is $(epsilon, delta)$-dp,
$
  EE[L_i] lt.eq epsilon (e^epsilon - 1)
$

#otheorem()[
  Let $C_1,...,C_k$ be real-valued random variables such that for every $i in [k], upright(Pr)[|C_i| lt.eq alpha] = 1$, and for every $(c_1,..,c_(i-1)) in text("Supp")(C_1,..,C_k)$, we have
  $
    EE[C_i|C_1 = c_1,.., C_(i-1)=c_(i-1))] lt.eq beta
  $
  Then for every $z > 0$, we have
  $
    upright(Pr)[sum_(i=1,..,k) C_i > k beta + z sqrt(k) dot alpha] lt.eq e^(-z^2/2)
  $
]
#pagebreak()

Using Theorem 4 (Azuma's inequality), we have
$
  upright(Pr)[sum_i L_i> epsilon'] lt.eq e^(-z^2/2) = delta'
$
where
$
  epsilon' = k epsilon(e^epsilon - 1) + z sqrt(k) epsilon
$
Solving this inequality yields the theorem.

== Subsampling
Subsampling is a procedure where a random subset of the database is selected before applying a machanism.

#otheorem()[
  When the sampling probability is $q$ and $q$ is sufficiently small, privacy is amplified as follows:
  $
    (epsilon, delta) arrow.long^text("subsamling") (epsilon/q, delta/ q)
  $ 
]
The exact amplification rate depends on the subsampling method. #cite(<amplification>)

= Overview

== Overview
#set text(size: 13pt)
Title: Deep Learning for Differential Privacy #cite(<dpsgd>) citation: 9,000 over

- This paper introduces DP-SGD, an deep learning optimizer which gurantees differential privacy.

- DP-SGD protects the model parameters to protect any attacks to get the indivudal infromation from its public model, as much as its $(epsilon,delta)$.
  - Protecting model' parameter is significant. If you try to publish sensitive information (such as medical records), you can post the generating $(epsilon, delta)$-dp model at HuggingFace, instead of publishing raw data.

- Nowadays, DP-SGD is the most common and traditional method to apply differential privacy to machine learning.

 - Opacus #cite(<opacus>) is pytorch library for implementing differentially private machine learning, made by Meta.

= Theoretical Background

== Deep Learning
#set text(size: 11pt)


#algorithm-figure(
  "DP-SGD",
  vstroke: .5pt + luma(200),
  inset: 0.3em,
  {
    import algorithmic: *
    
    Input("Input", [Dataset $D = {x_1,..,x_N}$, loss function $cal(L)(theta) = 1/N sum_i cal(L)(theta, x_i)$, learning rate $eta$, batch size $B$, number of mini-batch steps $T$, noise scale $sigma$, gradient norm bound $C$])
    Text([Initialize model parameters $theta_0$])
    For($i < T$,{
      Text([Take a random sample $L_t$ with sampling probability $B/N$])
      Text([For each $i in L_t$, $bold(g)_t (x_i) arrow.l nabla_theta_t cal(L) (theta_t, x_i)$] )
      LineComment([$overline(bold(g))_t (x_i) arrow.l bold(g)_t (x_i) text("/") max (1, frac(||bold(g)_t(x_i)||_2, C) )$],[clip gradient])
      LineComment([$tilde(bold(g))_t (x_i) arrow.l 1/B (sum_i  overline(bold(g))_t (x_i) + cal(N)(0, sigma^2C^2 bold(I)))$],[add noise])
      LineComment([$theta_(t_1) arrow.l theta_t - eta_t tilde(bold(g))_t$],[update parameters by SGD])
    })
    
    Input("Output",[$theta_T$ and compute the overall privacy cost ($epsilon, delta$) using a privacy accounting method])
  }
)

#algorithm-figure(
  "Random image generation from private eigensystem",
  vstroke: .5pt + luma(200),
  {
    import algorithmic: *

    // --- Input / Output ---
    Input("Input", [
      dimension $d = 4000$,
      latent rank $k = 20$,
      estimated mean $hat(mu) in RR^d$,
      approximate eigenvectors $V_k in RR^(d times k)$,
      eigenvalues $Lambda_k = diag(lambda_1, dots, lambda_k)$,
      number of samples $N$,
      (optional) pixel clip range $[a, b]$
    ])

    Text([Initialize output matrix $X in RR^(d times N)$])

    // --- Numerical safety / preprocessing ---
    LineComment(
      Assign[$tilde(lambda)_i$][$max(lambda_i, 0)$],
      [clip negative eigenvalues for a valid covariance]
    )
    LineComment(
      Assign[$S$][$diag(sqrt(tilde(lambda)_1), dots, sqrt(tilde(lambda)_k))$],
      [precompute square-root scales]
    )

    // --- Sampling loop ---
    For([$j <= N$], {
      LineComment(
        Assign[$epsilon^(j)$][$cal(N)(0, I_k)$],
        [sample standard normal noise]
      )
      LineComment(
        Assign[$z^(j)$][$S epsilon^(j)$],
        [latent coefficients (so $z^(j)$ has covariance $Lambda_k$)]
      )
      LineComment(
        Assign[$x^(j)$][$hat(mu) + V_k z^(j)$],
        [construct image vector]
      )
      LineComment(
        Assign[$x^(j)$][$clip(x^(j), a, b)$],
        [(optional) clip to valid pixel range]
      )
      LineComment(
        Assign[$X_( :, j )$][$x^(j)$],
        [store as the j-th sample]
      )
    })

    Input("Output", [
      samples $X = [x^(1), dots, x^(N)] in RR^(d times N)$
    ])
  }
)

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


If the noise level $sigma$ is 0, Algorithm 2 is almost Algorithm 1. 
#set text(size: 15pt)

== Moment Accountant
A method to keeps track of a bound on the moments of the privacy loss, introduced in today's rc paper #cite(<dpsgd>)

#definition(title: [the $lambda^(t h)$ moment])[
  $L$ is privacy loss of mechanism $cal(M)$. 
  $
    L(o) = log frac(upright(Pr)[cal(M)(d) = o],upright(Pr)[cal(M)(d')=o])
  $
  We define the $lambda^(t h)$ moment $alpha_cal(M) (lambda)$ as the log of the moment generating function:
  $
    alpha_cal(M)(lambda) = log EE_(o~cal(M)) [e ^(lambda L(o))]  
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

This theorem indicates that $(epsilon, delta)$ can be computed by tracking $alpha_cal(M)_i (lambda)$ in each step.

#otheorem()[
  With a single Gaussian mechanism $cal(M)_i$, the moment $alpha(lambda)_cal(M)_i$ can be computed tightly. Let $mu_0$ denote the p.d.f of $cal(N)(0,sigma^2)$, and $mu_1$ denote the p.d.f of $cal(N)(1, sigma^2)$.
  Let $mu$ be the mixture of two Gaussians $mu = (1 - q)mu_0 + q mu_1$. 
  Then we need to compute $alpha(lambda)_cal(M)_i = log max(E_1, E_2)$ where
  $
    E_1 = EE_(z~mu_0)[(mu_0 (z) text("/") mu (z))^lambda], \
    E_2 = EE_(z~mu)[(mu (z) text("/") mu_0 (z))^lambda], 
  $
] 

The implementation of moment accountant in this papaer employs this theorem, computing $E_1, E_2$.

#pagebreak()

In this paper, a certain bound in case of Gaussian mechanism is provided:
$
  alpha(lambda)_cal(M)_i lt.eq q^2 lambda (lambda+1) text("/") (1-q) sigma ^2 + O(q^3 text("/") sigma^3)
$

This result induces the following theorem.

#otheorem()[
  There exist constants $c_1$ and $c_2$ so that given the sampling probability $q = L/N$ and the number of steps $T$, for any $epsilon < c_1q^2T$, Algorithm 2 is $(epsilon, delta)$-dp for any $delta > 0$ if we choose
  $
    sigma gt.eq c_2 frac(q sqrt(T log(1/delta)),epsilon)
  $
]

*OKIMOCHI* : 

Theorem 6 is a general method to analyze the distribution of privacy loss, and it also induces advanced composition from the inequality:
$
  EE[L_i] lt.eq epsilon (e^epsilon - 1)
$

The upper result does not considers Gaussian Mechanism just $(epsilon, delta)$-gurantee.
Taking Gaussian mechanism into consideration, theorem 7 and theorem 8 are induced, and they give more tight boundaries.

== DP-SGD vs Advanced Composition
In DP-SGD, by theorem 8, noise level (smaller is better) is
$
  sigma_D = cal(Omega)(q sqrt(T log(1/delta)),epsilon))
$
Calculating $(epsilon,delta)$ of Algorithm 2 by advanced composition and subsampling, noise level is 
$
  sigma_A = cal(Omega)(frac(q sqrt(T log(1/delta) log(T/delta)),epsilon))
$
With the same privacy budget$(epsilon,delta)$, $sigma_A < sigma_D$

#pagebreak()

#align(center, image("images/fig2.png", height: 85%))
Each epoch consists of 100 times of gradient update due to $q = 0.01$.

== How to Track $(epsilon, delta)$ by Moment Accountant
#set text(size: 11pt)
#algorithm-figure(
  "",
  vstroke: .5pt + luma(200),
  {
    import algorithmic: *
    
    Input("Input", [noise size $sigma$, sampling probability $q$, privacy budget $(epsilon_text("max"), delta_text("max"))$])

    Assign([$delta$],[0])
    Assign([$T$],[$0$])
    

    While($delta < delta_text("max")$,{
      Assign([$T$],[$T+1$])
      LineComment(Assign([$alpha_cal(M)_text("new")$],[$log max (E_1(sigma, q), E_2(sigma, q))$]),[Theorem 7])
      LineComment(Assign([$alpha_cal(M) (lambda)$],[$alpha_cal(M) (lambda) + alpha_cal(M)_text("new") (lambda)$]), [Theorem 6 Composibility])
      LineComment(Assign([$delta$],[$min_(lambda=1,..,32) exp(alpha_cal(M)(lambda) - lambda epsilon_text("max"))$]), [Theorem 6 tail-bound])
    })
    
    Input("Output",[max allowed steps $T-1$])
  }
)

#set text(size: 15pt)
= Experiment

== Experiment 
The experiments are conducted in two situations.
=== 1.MNIST
Testing how well a trained model classifies $28 times 28$ size grey-level images, handwrittend digits, into 10 classes (0,1,..,9).

#align(center, image("images/MNIST.png", height: 50%))

=== 2.CIFAR-10
Testing how well a trained model classifies $32 times 32$ color (RGB) images of natural objects into 10 classes.

#align(center, image("images/CIFAR-10.png", height: 68%))

== MNIST
Task 
- detecting which number of  a handwritted digit image from 0 to 9.
The Dataset
- handwrittend digit
- $28 times 28$ size grey-level image, classified into 10 classes (0,1,..,9).
- 60,000 training examples and 10,000 testing examples.

Architecture
- a 60-dimentional PCA projection layer and a single 1,000-unit hidden layer

#align(center, 
image("images/mnist_arc.png", height: 70%))

Baseline
- Using the same architecture withoud adding noise step in PCA and SGD, the model can reach accuracy of 98.30% in about 100 epochs.

== Principal Compoenet Analysis; PCA
PCA is a stastical technique used to reduce the dimensions of tat while preserving as much variation as possible.

Steps: 
1. Stardardize the data vectors:  $x' = frac(x-mu, sigma)$
2. Compute the covariance matrix: $Sigma = X^T X$ where $X = (x'_1,..,x'_n)^T$
3. Eigen decomposition: $lambda_1gt.eq.. gt.eq lambda_d$ corresponds to $v_1,..,v_d$
4. Project data to $k$ dimentions: $Z = X W_k$ where $W_k = (lambda_1,..,lambda_k)$

In this experiment, $d= 28^2 =784, k = 60$.

== DP-PCA

In DP-PCA #cite(<pca>), 

$
  tilde(Sigma) = Sigma + E
$
where $E in RR^(d times d)$ is a symmetric matrix that the upper traicngle is i.i.d sample from $cal(N)(0, sigma^2)$, and each lower triangle entry is copied from its upeer triangle counterpart.

When $sigma^2 = sqrt(2 ln(1.25/delta))/epsilon$, the covariance matrix is $(epsilon,delta)$-differentially private.

== Training procedure

1. Compute PCA projection matrix $W_60$ by all training data, 60,000 images.

2. Compute projected data vector $z_i = x_i W_60$ for all training data.

3. $B=600,C_("clipping bound")=4$, and train neural network with DP-SGD. NN's input is $z$ vectors, and its output is predicted probabilities.

4. Compute $(epsilon_("total"), delta_("total")) = (epsilon_("PCA"), delta_("PCA")) + (epsilon_("DP-SGD"), delta_("DP-SGD"))$ by basic composition theorem.

5. Release PCA projection matrix $W_60$ and trained NN's paramteres as $(epsilon_("total"), delta_("total"))$-dp protected parameters.

== Result

#align(center, image("images/fig3.png", height: 78%))

== CIFAR-10
Task 
- classifying color images into 10 classes (airplane, automobile,...).
The Dataset
- airplane, autommobile, bird, cat, deer, dog, frog, horse, ship, truck
- $32 times 32$ size color image (RGB; 3 channels), classified into 10 classes.
- 50,000 training examples and 10,000 testing examples.

Architecture
- two CNN layers and two fully-connected layers

#align(center, image("images/cifar_arc.png", height:60%))

Baseline

Using the same architecture withoud adding noise step in SGD, the model can reach accuracy of 80% in about 250 epochs with $B=120$.

== Training procedure

1. Use the CIFAR-100 dataset as a public datset to train the same model.

2. Extract CNN layers form CIFAR-100 training, and train fully-connected layers by DP-SGD where $B = 2000$.

3. Release CNN layers' paramter and trained NN's paramteres as $(epsilon_("DP-SGD"), delta_("DP-SGD"))$-dp protected parameters.

== Result
#align(center, image("images/fig6.png"))

= Discussion

== Discussion

- This paper suggests moment account to track total $(epsilon, delta)$.
  - Renyi Differentialy Privacy #cite(<renyi>)  is today's standard to track $(epsilon,delta)$ accumulation, which is generalization of moment accountant.
  - Mathematics is a key to understand moment accountant.
  - As I felt in NeurIPS 2025, understanding basic mathematics of probability statics is really important to understand machine learining discipline.

- A lot of methods based on this paper have been proposed to apply DP to machine learning, so this paper is important to understand those new papers.

- However, generating task (which I tried to tackle in my thesis) is much diffficult than classfying task within acceptable $epsilon < 5.$

= References

== References
#set text(size: 10pt)
#bibliography("refs.bib")

