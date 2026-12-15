"""
    StatisticalRethinkingDHMCPlutoSupport

The package the StatisticalRethinkingDHMCPluto notebooks load (Statistical
Rethinking, 2nd edition, with the models of the StatisticalRethinkingCmdStanPluto
notebooks translated to DynamicHMC.jl).

It re-exports StatisticalRethinking.jl (the datasets and the functions the three
notebook projects share), DynamicHMC.jl, TransformVariables.jl and the
LogDensityProblems packages a translated model needs, and adds the DynamicHMC
code: `dhmc_sample`, `posterior_df` and `pointwise_loglik` of its results,
`dhmc_summary`, `tree_summary`, `dhmc_quap` (the quadratic approximation, as
rethinking's `quap()`), `Regression` and `OrderedVector`.

Running the Stan version of a model next to its translation (`compare_with_stan`)
needs `using CmdStan`.
"""
module StatisticalRethinkingDHMCPlutoSupport

using Reexport

@reexport using StatisticalRethinking
@reexport using DynamicHMC, LogDensityProblems, TransformVariables, TransformedLogDensities

import StatisticalRethinking: posterior_df, distr, pointwise_loglik
using LogDensityProblemsAD: ADgradient
using MCMCDiagnosticTools: ess_rhat
import ForwardDiff
import ReverseDiff
import Optim

# Translated models: sampling with DynamicHMC.jl and its results
include("dhmc/sampling.jl")
include("dhmc/results.jl")
include("dhmc/compare.jl")
include("dhmc/ordered.jl")
include("dhmc/quap.jl")
include("dhmc/regression.jl")

# compare_with_stan, implemented in the CmdStan extension
include("stan/stubs.jl")

function __init__()
    Base.Experimental.register_error_hint(cmdstan_error_hint, MethodError)
end

export
    DHMCResult,
    dhmc_sample,
    draws_array,
    DHMCQuap,
    dhmc_quap,
    Regression,
    transformation,
    dhmc_summary,
    tree_summary,
    compare_with_stan,
    dhmc_elapsed,
    OrderedVector

end # module
