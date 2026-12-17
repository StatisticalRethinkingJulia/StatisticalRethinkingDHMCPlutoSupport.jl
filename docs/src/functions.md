```@meta
CurrentModule = StatisticalRethinkingDHMCPlutoSupport
```

# Functions

The functions this package adds; everything StatisticalRethinking.jl exports is documented on its
[Functions](https://statisticalrethinkingjulia.github.io/StatisticalRethinking.jl/dev/functions/) page.

```@docs
StatisticalRethinkingDHMCPlutoSupport
```

## Sampling and quadratic approximation

```@docs
dhmc_sample
dhmc_quap
DHMCResult
DHMCQuap
```

## Models

```@docs
Regression
transformation
OrderedVector
```

## Results

```@docs
posterior_df(::DHMCResult)
posterior_df(::DHMCQuap)
distr(::DHMCQuap)
draws_array
dhmc_summary
tree_summary
dhmc_elapsed
pointwise_loglik(::Any, ::DHMCResult)
pointwise_loglik(::Any, ::DHMCQuap)
```

## Comparing with Stan

```@docs
compare_with_stan
```
