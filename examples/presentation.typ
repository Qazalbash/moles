#import "@local/moles:0.1.0": *

#show: presentation.with(
  title: "Estimating a Decay Constant",
  subtitle: "A worked example of a short talk",
  course: "Data Analysis",
  presenter: "A. Student",
  affiliation: "Department of Physics, Example University",
  email: "student@example.edu",
  date: "Spring term",
  // logos: (image("logo-a.svg"), image("logo-b.svg")),
)

#slide(title: "Outline")[
  #outline(title: none)
]

#slide(title: "The model")[
  Counts decay exponentially,
  $ N(t) = N_0 e^(-lambda t), $
  and each time bin is Poisson distributed about that curve.

  - One free parameter: the decay constant $lambda$
  - Fit by maximum likelihood
  - Uncertainty from the curvature of $ln cal(L)$
]

#slide(title: "The fit")[
  ```python
  def negative_log_likelihood(lam, t, n, n0):
      expected = n0 * np.exp(-lam * t)
      return np.sum(expected - n * np.log(expected))

  fit = minimize_scalar(negative_log_likelihood, args=(t, n, n0))
  ```

  Inline code such as `fit.x` is set plainly, in the same face.
]

#slide(title: "Results")[
  #figure(
    table(
      columns: 3,
      align: (right, right, right),
      table.header[$N_0$][$hat(lambda)$][$sigma_lambda$],
      [$10^2$], [0.531], [0.055],
      [$10^3$], [0.497], [0.016],
      [$10^4$], [0.5012], [0.0050],
    ),
    caption: [The true value is $0.5$; the error falls as $1 \/ sqrt(N_0)$.],
  )
]

#slide(title: "Summary")[
  - The estimate is unbiased within its uncertainty
  - The same code handles a background term

  == Next steps

  Fit real data, and compare with a least-squares fit to the binned counts.
]
