# Helpers on CmdStan.jl results that the notebooks share.

"""
    posterior_df(fit::StanResult) -> DataFrame
    posterior_df(q::QuapResult) -> DataFrame

The draws as a `DataFrame` with one column per program variable element
(`"mu"`, `"b.1"`, …), chains stacked: `DataFrame(fit)` without the `chain`,
`draw` and `__` columns. This is what v10's `read_samples(m, :dataframe)`
returned.

For a `QuapResult` these are the draws of the quadratic approximation
(CmdStan's Laplace draws at the mode); v10's `sample(qm)`.

### Example
```julia
fit = stan(m, Sample(); data)
post = posterior_df(fit)
model_summary(post, [:a, :b, :sigma])
```
"""
function posterior_df(fit::StanResult)
    df = DataFrame(fit)
    select!(df, Not(Cols(:chain, :draw, r"__$")))
end
posterior_df(q::QuapResult) = posterior_df(q.laplace)

"""
    fit_summary(fit::StanResult, pars = nothing; kwargs...) -> DataFrame

CmdStan's `stansummary` of `fit` as a `DataFrame`, restricted to `pars`
(Symbols or Strings) when given. A name selects the scalar of that name and
every element of a container (`:b` selects `"b[1]"`, `"b[2]"`, …). Names
that are not in the summary are ignored. Keywords go to `stan_summary`
(e.g. `percentiles = [5.5, 50, 94.5]`).

Replaces v10's `describe(m, [:a, :b])`.
"""
function fit_summary(fit::StanResult, pars = nothing; kwargs...)
    df = DataFrame(stan_summary(fit; kwargs...))
    isnothing(pars) && return df
    want = string.(pars)
    keep = [any(p -> n == p || startswith(n, p * "["), want) for n in df.name]
    df[keep, :]
end

"""
    distr(q::QuapResult)

The quadratic approximation as a Distributions.jl distribution: `Normal`
for a model with one parameter, otherwise `MvNormal` over `q.names`
(in that order). Replaces v10's `qm.distr`.

### Example
```julia
q = quap(m; data, init)
lines!(x, pdf.(distr(q), x))
```
"""
function distr(q::QuapResult)
    length(q.mode) == 1 && return Normal(q.mode[1], sqrt(q.vcov[1, 1]))
    MvNormal(q.mode, (q.vcov + q.vcov') / 2)
end

"""
    summary_value(ms::DataFrame, par, stat)

The `stat` column of the row for parameter `par` in a summary table:
`model_summary(...)` (rows named in its `parameters` column) or
`fit_summary(...)` (rows named in its `name` column). Replaces v10's
`ms[:a, :mean]` indexing of summary DataFrames.

### Example
```julia
ms = model_summary(post, [:a, :b, :sigma])
summary_value(ms, :a, :mean) .+ summary_value(ms, :b, :mean) .* x
```
"""
function summary_value(ms::DataFrame, par, stat)
    col = "parameters" in names(ms) ? ms.parameters : ms.name
    i = findfirst(==(string(par)), string.(col))
    isnothing(i) && throw(ArgumentError("no row for parameter $(par)"))
    ms[i, Symbol(stat)]
end
