"""
    plot_model_coef(fits::Vector{<:StanResult}, pars::Vector{Symbol}; fig = "", title = "", labels = nothing)

Compare the mean and 89% interval of `pars` across models (needs Makie or
CairoMakie). Model names (first 9 characters) label the rows. `labels`, one
string per parameter, replaces the parameter names on the y axis.
"""
function plot_model_coef(fits::Vector{<:StanResult}, pars::Vector{Symbol};
        fig = "", title = "", labels = nothing)
    mnames = [first(f.model.name, 9) for f in fits]
    s = Vector{NamedTuple}(undef, length(fits))
    for (i, f) in enumerate(fits)
        df = posterior_df(f)
        m, l, u = estimparam(df)
        s[i] = NamedTuple(Symbol(par) => (mean = m[j], lower = l[j], upper = u[j])
            for (j, par) in enumerate(names(df)))
    end
    plot_model_coef(s, pars; mnames, fig, title, labels)
end
