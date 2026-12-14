# A Gaussian linear regression, the form of many models of chapters 5 and 6.

"""
    Regression(y, x::NamedTuple, a_sd, b_sd)

A Gaussian linear regression of outcome `y` on the predictors in `x`, keyed by
the name of their slope. Callable on a NamedTuple of parameters, it returns
the log posterior density of the Stan model

```stan
model {
  vector[N] mu = a + b1 * x1 + b2 * x2 + ...;
  a ~ normal(0, a_sd);
  b1 ~ normal(0, b_sd);
  ...
  sigma ~ exponential(1);
  y ~ normal(mu, sigma);
}
```

`transformation(m)` gives the matching transformation, with parameters `a`,
the slopes in the order of `x`, and `sigma` (positive). An empty `y` samples
the priors.

### Example
```julia
m5_3 = Regression(d.D, (bA = d.A, bM = d.M), 0.2, 0.5)   # a, bA, bM, sigma
r5_3 = dhmc_sample(m5_3, transformation(m5_3))
```
"""
struct Regression{X <: NamedTuple}
    y::Vector{Float64}       # outcome (empty: sample the priors)
    x::X                     # predictors, keyed by the name of their slope
    a_sd::Float64
    b_sd::Float64
end

function (m::Regression)(θ)
    lp = logpdf(Normal(0, m.a_sd), θ.a) + logpdf(Exponential(1), θ.sigma)
    for k in keys(m.x)
        lp += logpdf(Normal(0, m.b_sd), θ[k])
    end
    for i in eachindex(m.y)
        mu = θ.a + sum(θ[k] * m.x[k][i] for k in keys(m.x))
        lp += logpdf(Normal(mu, θ.sigma), m.y[i])
    end
    lp
end

"""
    transformation(m::Regression)

The TransformVariables.jl transformation of the parameters of `m`: `a` and
the slopes unconstrained, `sigma` positive.
"""
transformation(m::Regression) =
    as(NamedTuple{(:a, keys(m.x)..., :sigma)}((asℝ, map(_ -> asℝ, values(m.x))..., asℝ₊)))
