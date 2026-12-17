# StatisticalRethinkingDHMCPlutoSupport.jl

[![CI](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingDHMCPlutoSupport.jl/actions/workflows/CI.yml/badge.svg)](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingDHMCPlutoSupport.jl/actions/workflows/CI.yml)
[![Coverage](https://codecov.io/gh/StatisticalRethinkingJulia/StatisticalRethinkingDHMCPlutoSupport.jl/branch/main/graph/badge.svg)](https://codecov.io/gh/StatisticalRethinkingJulia/StatisticalRethinkingDHMCPlutoSupport.jl)

The support package of the [StatisticalRethinkingDHMCPluto.jl](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingDHMCPluto.jl) notebooks, which work through *Statistical Rethinking* (2nd edition) with [DynamicHMC.jl](https://github.com/tpapp/DynamicHMC.jl) and [Pluto](https://plutojl.org). It re-exports [StatisticalRethinking.jl](https://github.com/StatisticalRethinkingJulia/StatisticalRethinking.jl) v6, the shared base of the three notebook projects (datasets via `sr_datadir`, summaries, intervals, model comparison, plotting and causal-graph extensions), and adds only the DynamicHMC.jl code.

## Usage

To work through the book, you don't install this package yourself: use the [StatisticalRethinkingDHMCPluto.jl](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingDHMCPluto.jl) notebooks. Their project depends on this package, so installing the notebook project (`Pkg.instantiate()`) installs it, together with StatisticalRethinking.jl, and each notebook loads it with one `using` line. [Running the notebooks](https://statisticalrethinkingjulia.github.io/StatisticalRethinking.jl/dev/#Running-the-notebooks) shows the steps.

The [StatisticalRethinking.jl documentation](https://statisticalrethinkingjulia.github.io/StatisticalRethinking.jl/dev/) describes the three notebook projects and how the packages fit together.

## Installation (for updates or maintenance)

Add the package yourself only to work on it, or to use its functions outside the notebooks:

```julia
julia> using Pkg
julia> Pkg.add("StatisticalRethinkingDHMCPlutoSupport")
```

Julia 1.11 or later. The DynamicHMC.jl models need nothing else. Only `compare_with_stan`, which runs the Stan version of a model to check a translation, needs CmdStan.jl (`using CmdStan`, a weak dependency that activates this package's CmdStan extension) and a CmdStan installation (≥ 2.40).

## Contents

Everything StatisticalRethinking.jl exports (see its [Functions](https://statisticalrethinkingjulia.github.io/StatisticalRethinking.jl/dev/functions/) page), and on top of DynamicHMC.jl:

| Function | Does | Stan counterpart |
|---|---|---|
| `dhmc_sample(model, t; ndraws, nchains, rng, warmup_stages, init, ad)` | NUTS on a callable model with TransformVariables.jl transformation `t`, several chains; `ad = :ReverseDiff` (compiled tape) for models with hundreds of parameters | `stan(m, Sample(); data, init)` |
| `dhmc_quap(model, t; init)` | quadratic approximation: posterior mode and covariance; `distr(q)`, `posterior_df(q; draws)` | `quap(m; data, init)` |
| `Regression(y, (b1 = x1, …), a_sd, b_sd)`, `transformation(m)` | a Gaussian linear regression model and its transformation; the priors can also be given as `Normal` distributions | the regressions of chapters 5 and 6 |
| `posterior_df(r)` | draws as a DataFrame with Stan-style column names (`mu`, `b.1`, `S.1.2`) | `posterior_df(fit)` |
| `draws_array(r)` | draws × chains × parameter elements, e.g. for MCMCChains | |
| `dhmc_summary(r)` | mean, sd, bulk ESS and R̂ per parameter element | `fit_summary(fit)` |
| `dhmc_summary(post)` | the same for a table of draws, including columns computed from them | |
| `tree_summary(r)` | acceptance rate, tree depth, divergences | CmdStan's diagnostics |
| `pointwise_loglik(f, r)`, `pointwise_loglik(f, q; draws, rng)` | draws × observations log likelihood, of a NUTS result `r` or of draws from a quadratic approximation `q`, for `compare_models`, `psisloo`, `waic` | `log_lik` in `generated quantities` |
| `OrderedVector(n)` | TransformVariables transformation to an increasing vector | Stan's `ordered[n]` |
| `compare_with_stan(name, prog, data, post; method, params, kwargs...)` | (needs `using CmdStan`) compiles and runs the Stan program, compares with `post` (`compare_posteriors`); also returns the elapsed times (`dhmc_s`, `stan_s`, `stan_chains_s`, `stan_compile_s`) | |
| `dhmc_elapsed(r)`, `dhmc_elapsed(post)` | elapsed time of a DynamicHMC run (kept as metadata of `posterior_df(r)`) | |

Without CmdStan.jl, calling `compare_with_stan` gives a `MethodError` that says to load it.
With CmdStan.jl loaded, StatisticalRethinking.jl's CmdStan extension adds `posterior_df`,
`fit_summary`, `distr` and `loglik` for CmdStan.jl results.

Re-exported: StatisticalRethinking.jl, DynamicHMC.jl, TransformVariables.jl,
LogDensityProblems.jl and TransformedLogDensities.jl.

## Example

A model is a callable struct holding the data, which returns the log density for a
NamedTuple of parameters; a TransformVariables.jl transformation takes the place of
Stan's constraints:

```julia
using CairoMakie
using StatisticalRethinkingDHMCPlutoSupport     # StatisticalRethinking.jl and DynamicHMC.jl

howell = CSV.read(sr_datadir("Howell1.csv"), DataFrame)
adults = howell[howell.age .>= 18, :]

struct M4_1
    height::Vector{Float64}
end
(m::M4_1)(θ) = logpdf(Normal(178, 20), θ.mu) + logpdf(Uniform(0, 50), θ.sigma) +
    loglikelihood(Normal(θ.mu, θ.sigma), m.height)

r = dhmc_sample(M4_1(adults.height), as((mu = asℝ, sigma = as(Real, 0, 50))))
dhmc_summary(r)

post = posterior_df(r)
hpdi(post.mu)
trankplot(post, "mu")
```

The same model with Stan, to check the translation:

```julia
using CmdStan

m4_1 = StanModel("m4_1", "
data { int N; vector[N] height; }
parameters { real mu; real<lower=0, upper=50> sigma; }
model {
    mu ~ normal(178, 20);
    height ~ normal(mu, sigma);
}")

fit = stan(m4_1, Sample(); data = (N = nrow(adults), height = adults.height))
compare_posteriors(post, posterior_df(fit); labels = ("dhmc", "stan"))
```

## License

The code in this package is released under the [MIT License](LICENSE.md). The datasets come with StatisticalRethinking.jl and remain under the terms of their original sources.

## Questions and issues

Please open an [issue](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingDHMCPlutoSupport.jl/issues) for problems or questions. Pull requests are welcome.
