# Contents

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
