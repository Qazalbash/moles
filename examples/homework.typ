#import "@local/moles:0.1.0": *

#show: homework.with(
  title: "Homework 1",
  subtitle: "Oscillations and small angles",
  course: "Classical Mechanics",
  author: "A. Student",
  email: "student@example.edu",
)

// Build with `--input solutions=false` to hide every #solution below.

#problem(title: "Simple pendulum")[
  A pendulum of length $ell$ swings under gravity $g$. Starting from the
  equation of motion, find the period of small oscillations.
] <pendulum>

#solution[
  The tangential equation of motion is
  $ dot.double(theta) + g / ell sin theta = 0. $ <eom>
  For small angles $sin theta approx theta$, so @eom becomes that of a harmonic
  oscillator with $omega^2 = g \/ ell$, and the period is
  $ T = 2 pi sqrt(ell / g). $
]

#note[
  The period is independent of the amplitude only to first order.
  The next term is $T approx 2 pi sqrt(ell \/ g) (1 + theta_0^2 \/ 16)$.
]

#problem[
  Check @pendulum numerically: integrate the full equation for an amplitude of
  $0.1$ rad and compare the period with the small-angle result.
] <numeric>

#solution[
  A leapfrog integrator is enough. Inline code looks like `theta += omega * dt`;
  a block gets a tinted box and line numbers:

  ```python
  import numpy as np

  def period(theta0, g=9.81, ell=1.0, dt=1e-5):
      """Time between successive upward zero crossings."""
      theta, omega, t, crossings = theta0, 0.0, 0.0, []
      while len(crossings) < 2:
          omega -= g / ell * np.sin(theta) * dt
          previous, theta = theta, theta + omega * dt
          t += dt
          if previous < 0 <= theta:
              crossings.append(t)
      return crossings[1] - crossings[0]
  ```

  The results agree with the correction quoted in the note:

  #figure(
    table(
      columns: 3,
      align: (right, right, right),
      table.header[$theta_0$ (rad)][$T$ (s)][$T \/ T_0$],
      [0.1], [2.0074], [1.0006],
      [0.5], [2.0378], [1.0158],
      [1.0], [2.1391], [1.0663],
    ),
    caption: [Period against amplitude for $ell = 1$ m.],
  ) <periods>
]

#problem[
  Show that the energy $E = 1/2 m ell^2 dot(theta)^2 - m g ell cos theta$ is
  conserved.
]

#solution[
  #proof[
    Differentiating,
    $dot(E) = m ell^2 dot(theta) (dot.double(theta) + g / ell sin theta)$,
    which vanishes by @eom.
  ]

  See the #link("https://typst.app/docs")[Typst documentation] for more on the
  markup used here; external links such as that one are set apart in colour
  from internal references such as @numeric and @periods.
]
