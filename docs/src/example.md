# Example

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
