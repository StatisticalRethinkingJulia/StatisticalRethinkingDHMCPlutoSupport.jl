# StatisticalRethinkingDHMCPlutoSupport.jl

[![CI](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingDHMCPlutoSupport.jl/actions/workflows/CI.yml/badge.svg)](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingDHMCPlutoSupport.jl/actions/workflows/CI.yml)
[![Docs](https://img.shields.io/badge/docs-dev-blue.svg)](https://statisticalrethinkingjulia.github.io/StatisticalRethinkingDHMCPlutoSupport.jl/dev/)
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

## Documentation

The [documentation](https://statisticalrethinkingjulia.github.io/StatisticalRethinkingDHMCPlutoSupport.jl/dev/) has:

* [Contents](https://statisticalrethinkingjulia.github.io/StatisticalRethinkingDHMCPlutoSupport.jl/dev/contents/): the DynamicHMC.jl functions and their Stan counterparts;
* [Example](https://statisticalrethinkingjulia.github.io/StatisticalRethinkingDHMCPlutoSupport.jl/dev/example/): the first model of chapter 4 with DynamicHMC.jl, and the same model with Stan;
* [Functions](https://statisticalrethinkingjulia.github.io/StatisticalRethinkingDHMCPlutoSupport.jl/dev/functions/): the reference of the package's functions.

## License

The code in this package is released under the [MIT License](LICENSE.md). The datasets come with StatisticalRethinking.jl and remain under the terms of their original sources.

## Questions and issues

Please open an [issue](https://github.com/StatisticalRethinkingJulia/StatisticalRethinkingDHMCPlutoSupport.jl/issues) for problems or questions. Pull requests are welcome.
