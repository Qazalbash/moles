#import "@local/moles:0.1.0": *

#show: project.with(
  title: "Estimating a Decay Constant",
  subtitle: "A worked example of a short report",
  course: "Data Analysis",
  author: "A. Student",
  email: "student@example.edu",
  code-theme: "dark",
  // font-size: 12pt, // header, captions and title all scale with it
)

= Introduction <intro>

A project gets a title page and a table of contents; otherwise it is set like a
homework. This report fits an exponential decay
$ N(t) = N_0 e^(-lambda t) $ <decay>
to counting data and reports the decay constant $lambda$.

= Method <method>

== Model

Counts in each time bin are Poisson distributed about @decay, so the
log-likelihood for observed counts $n_i$ at times $t_i$ is
$ ln cal(L)(lambda) = sum_i [n_i ln N(t_i) - N(t_i)] + "const". $ <loglike>

== Implementation

Maximising @loglike takes a few lines. This document sets
`code-theme: "dark"`, so blocks use VS Code's Dark Modern colours:

```python
import numpy as np
from scipy.optimize import minimize_scalar

def negative_log_likelihood(lam, t, n, n0):
    expected = n0 * np.exp(-lam * t)
    return np.sum(expected - n * np.log(expected))

fit = minimize_scalar(
    negative_log_likelihood,
    bounds=(1e-3, 10.0),
    args=(t, n, n0),
)
```

= Results <results>

@fits lists the estimate for three simulated data sets of increasing size. The
uncertainty falls as $1 \/ sqrt(N_0)$, as expected.

#figure(
  table(
    columns: 3,
    align: (right, right, right),
    table.header[$N_0$][$hat(lambda)$ (s#super[-1])][$sigma_lambda$ (s#super[-1])],
    [$10^2$], [0.531], [0.055],
    [$10^3$], [0.497], [0.016],
    [$10^4$], [0.5012], [0.0050],
  ),
  caption: [Maximum-likelihood estimates; the true value is $0.5$ s#super[-1].],
) <fits>

The theme's palette is available to figures as well, so a plot can match the
page around it. @palette shows the six series colours in order.

#figure(
  grid(
    columns: series.len(),
    column-gutter: 6pt,
    ..series.map(c => rect(width: 1.6cm, height: 0.8cm, fill: c, radius: 2pt)),
  ),
  caption: [The categorical palette, `series` in `theme.typ`.],
) <palette>

= Conclusion

The estimator is unbiased within the quoted uncertainties (@results). The
method of @method extends directly to a model with background.

#note[
  Section, equation, figure and table references are all live links in the
  PDF, and are coloured differently from external ones.
]
