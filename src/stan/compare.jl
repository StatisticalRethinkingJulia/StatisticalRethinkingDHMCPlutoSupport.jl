"""
    loglik(x)

Pointwise log likelihood, draws × observations: a matrix is returned as is; for
a `StanResult` or `QuapResult` it is taken from the `log_lik` columns of its
draws (a `vector[N] log_lik` in `generated quantities`).
"""
loglik(x::AbstractMatrix{<:Real}) = x
loglik(fit::Union{StanResult, QuapResult}) = Matrix(select(posterior_df(fit), r"^log_lik"))

"""
    compare_models(models::Pair...; criterion = :WAIC, digits = 1)

Compare models as R's `compare()` does. Each model is a pair `name => model`,
where model is a matrix of pointwise log likelihoods (draws × observations), a
`StanResult` or a `QuapResult` (see `loglik`). `criterion` is `:WAIC` or `:PSIS`.

Returns a DataFrame, best model first, with the criterion, its standard error
(`SE`), the difference with the best model (`dWAIC` or `dPSIS`), the standard
error of that difference (`dSE`; missing for the best model, and for models
fitted to other observations), the penalty (`pWAIC` or `pPSIS`) and the Akaike
weight. Values are rounded to `digits` digits (`nothing`: no rounding).

### Example
```julia
compare_models("m6.6" => q6_6, "m6.7" => q6_7, "m6.8" => q6_8)
```
"""
function compare_models(models::Pair...; criterion::Symbol = :WAIC,
        digits::Union{Int, Nothing} = 1)
    criterion in (:WAIC, :PSIS) || throw(ArgumentError("criterion is :WAIC or :PSIS, got :$(criterion)"))
    rnd(x) = digits === nothing ? x : round(x; digits)
    res = map(collect(models)) do (name, m)
        ll = loglik(m)
        lpd = lppd(ll)
        elpd = criterion == :PSIS ? psisloo(ll)[2] : lpd .- var2.(eachcol(ll))
        (; name, ic = -2 .* elpd, penalty = sum(lpd .- elpd))
    end
    sort!(res; by = r -> sum(r.ic))
    se(x) = sqrt(length(x) * var2(x))
    best = res[1].ic
    d = [sum(r.ic) - sum(best) for r in res]
    w = exp.(-0.5 .* d)
    # The standard error of a difference needs the same observations in both models
    dse(r, i) = i == 1 || length(r.ic) != length(best) ? missing : rnd(se(r.ic .- best))
    DataFrame("model" => [r.name for r in res],
        string(criterion) => [rnd(sum(r.ic)) for r in res],
        "SE" => [rnd(se(r.ic)) for r in res],
        "d$(criterion)" => rnd.(d),
        "dSE" => [dse(r, i) for (i, r) in enumerate(res)],
        "p$(criterion)" => [rnd(r.penalty) for r in res],
        "weight" => digits === nothing ? w ./ sum(w) : round.(w ./ sum(w); digits = 2))
end

export
    loglik,
    compare_models

"""
    compare_with_stan(name, prog, data, post; method = Sample(),
                      params = Symbol.(names(post)), kwargs...)
        -> (comparison, timing, fit, model)

Compile the Stan program `prog` and run it with CmdStan.jl (`kwargs` go to
`stan`, e.g. `seed` or `init`), then compare its posterior with the DynamicHMC
draws `post` (see [`compare_posteriors`](@ref)).

* `comparison`: the `compare_posteriors` table, with a first column `model = name`.
* `timing`: a NamedTuple of elapsed seconds, a row of a timing table:
  * `dhmc_s`: the DynamicHMC run, chains one after another (`dhmc_elapsed(post)`;
    `missing` when `post` has no time, e.g. draws from a quadratic approximation).
  * `stan_s`: the CmdStan run, chains in parallel.
  * `stan_chains_s`: Stan's own time of the chains (warmup and sampling), summed:
    the time the chains would take one after another, as `dhmc_s`.
  * `stan_compile_s`: compiling the Stan program; close to 0 when CmdStan.jl
    reuses an executable it built earlier.
* `fit`: the CmdStan.jl result; `model`: the compiled `StanModel`.
"""
function compare_with_stan(name::AbstractString, prog::AbstractString, data, post::DataFrame;
        method = Sample(), params = Symbol.(names(post)), kwargs...)
    stan_name = replace(name, r"[^A-Za-z0-9_]" => "_") * "s"
    compile_s = @elapsed sm = StanModel(stan_name, prog)
    stan_s = @elapsed fit = stan(sm, method; data, kwargs...)
    comparison = insertcols!(compare_posteriors(post, posterior_df(fit), params), 1, :model => name)
    chains_s = sum(t -> get(t, "Total", get(t, "Warm-up", 0.0) + get(t, "Sampling", 0.0)),
        stan_metadata(fit).timing; init = 0.0)
    timing = (model = String(name), dhmc_s = dhmc_elapsed(post), stan_s = stan_s,
        stan_chains_s = chains_s, stan_compile_s = compile_s)
    (; comparison, timing, fit, model = sm)
end
