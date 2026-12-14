"""
    StatisticalRethinkingDHMCPlutoSupport

Support functions and datasets for the StatisticalRethinkingDHMCPluto notebooks
(Statistical Rethinking, 2nd edition, with the models of the
StatisticalRethinkingCmdStanPluto notebooks translated to DynamicHMC.jl).

The functions were taken from StatisticalRethinking.jl and
RegressionAndOtherStories.jl, so the notebooks only need this one package.
It re-exports DynamicHMC.jl, TransformVariables.jl and the LogDensityProblems
packages a translated model needs, and adds `dhmc_sample`, `posterior_df`,
`dhmc_summary`, `tree_summary`, `pointwise_loglik`, `dhmc_quap` (the quadratic
approximation, as rethinking's `quap()`) and Stan-style log
probability functions (`binomial_logit_lpmf`, …) on top of them.

It also has the shared notebook code (`notebook_layout`). Functions that need
other packages live in package extensions and become available once that
package is loaded: running the Stan version of a model next to its translation
(`compare_with_stan`, `fit_summary`, and `posterior_df`, `distr` and `loglik` of
CmdStan.jl results) needs `using CmdStan`; plotting needs Makie/CairoMakie and
the causal-graph functions need CausalInference or GraphViz.
"""
module StatisticalRethinkingDHMCPlutoSupport

using Reexport

@reexport using CSV, DataFrames, Distributions
@reexport using StatsBase, Statistics, Random, LinearAlgebra
@reexport using NamedArrays, KernelDensity, LaTeXStrings, Graphs
@reexport using DynamicHMC, LogDensityProblems, TransformVariables, TransformedLogDensities

using PSIS: PSIS
using StatsFuns: logistic, logsumexp, log1pexp, softmax, logaddexp, log1mexp
using SpecialFunctions: loggamma, logabsbinomial
using LogDensityProblemsAD: ADgradient
using MCMCDiagnosticTools: ess_rhat
import ForwardDiff
import ReverseDiff
import Optim
using CategoricalArrays: CategoricalArrays
using DocStringExtensions: SIGNATURES

"""
Default figure size used by the plotting functions and the notebooks.
"""
default_figure_resolution = (1100, 600)

"""
    sr_datadir(parts...)

Path to a dataset shipped with StatisticalRethinkingDHMCPlutoSupport.

### Example
```julia
df = CSV.read(sr_datadir("Howell1.csv"), DataFrame)
```
"""
sr_datadir(parts...) = normpath(joinpath(@__DIR__, "..", "data", parts...))

# General helpers (from RegressionAndOtherStories.jl)
include("general/hpdi.jl")
include("general/PI.jl")
include("general/link.jl")
include("general/lin.jl")
include("general/estimparam.jl")
include("general/meanlowerupper.jl")
include("general/simulate.jl")
include("general/logprob.jl")
include("general/model_summary.jl")
include("general/scale.jl")

# Chapter 6 and 7 helpers (from StatisticalRethinking.jl)
include("rethinking/sim_happiness.jl")
include("rethinking/create_observation_matrix.jl")
include("rethinking/sim_train_test.jl")
include("rethinking/lppd.jl")
include("rethinking/psis.jl")
include("rethinking/sample_dataframe.jl")

# Shared notebook code
include("general/summary_value.jl")
include("rethinking/compare_models.jl")
include("notebook/layout.jl")

# Translated models: sampling with DynamicHMC.jl and its results
include("dhmc/sampling.jl")
include("dhmc/results.jl")
include("dhmc/compare.jl")
include("dhmc/lpmf.jl")
include("dhmc/ordered.jl")
include("dhmc/quap.jl")
include("dhmc/regression.jl")

# Internal utilities for the plotting extensions
include("utilities/bin_vector.jl")
include("utilities/rank_vector.jl")

# Function stubs and types filled in by the package extensions
include("plotting/stubs.jl")
include("causal/dag_types.jl")
include("causal/dag.jl")
include("causal/stubs.jl")
include("stan/stubs.jl")

function __init__()
    Base.Experimental.register_error_hint(cmdstan_error_hint, MethodError)
end

export
    default_figure_resolution,
    sr_datadir,
    logistic,
    logsumexp,
    log1pexp,
    softmax,
    logaddexp,
    log1mexp,
    posterior_df,
    fit_summary,
    summary_value,
    distr,
    notebook_layout,
    DHMCResult,
    dhmc_sample,
    draws_array,
    DHMCQuap,
    dhmc_quap,
    quap_summary,
    Regression,
    transformation,
    dhmc_summary,
    tree_summary,
    compare_posteriors,
    compare_with_stan,
    dhmc_elapsed,
    pointwise_loglik,
    binomial_logit_lpmf,
    poisson_log_lpmf,
    categorical_logit_lpmf,
    neg_binomial_2_log_lpmf,
    ordered_logistic_lpmf,
    OrderedVector

end # module
