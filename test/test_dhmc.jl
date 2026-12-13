# The same model as in test_cmdstan.jl, written for DynamicHMC.jl
struct TestModel
    y::Vector{Float64}
end

loglik_terms(m::TestModel, θ) = [logpdf(Normal(θ.mu, θ.sigma), y) for y in m.y]
(m::TestModel)(θ) = logpdf(Normal(0, 5), θ.mu) + logpdf(Exponential(1), θ.sigma) +
    sum(x -> logpdf(Normal(0, 1), x), θ.b) + sum(loglik_terms(m, θ))

@testset "DynamicHMC.jl helpers" begin
    Random.seed!(1)
    m = TestModel(randn(50) .+ 3)
    t = as((mu = asℝ, sigma = asℝ₊, b = as(Vector, 2)))
    r = dhmc_sample(m, t; ndraws = 500, nchains = 2, rng = Xoshiro(1))

    post = posterior_df(r)
    @test names(post) == ["mu", "sigma", "b.1", "b.2"]
    @test nrow(post) == 1000
    @test mean(post.mu) ≈ 3 atol = 0.5
    @test all(post.sigma .> 0)

    s = dhmc_summary(r)
    @test s.parameters == names(post)
    @test all(s.rhat .< 1.05)
    @test occursin("acceptance rate", sprint(show, tree_summary(r)))

    # Stan-style names for matrices: column-major, as in CmdStan
    θ = TransformVariables.transform(as((S = as(Array, 2, 2),)), zeros(4))
    @test StatisticalRethinkingDHMCPlutoSupport.flat_names(θ) == ["S.1.1", "S.2.1", "S.1.2", "S.2.2"]

    @testset "pointwise_loglik" begin
        ll = pointwise_loglik(θ -> loglik_terms(m, θ), r)
        @test size(ll) == (1000, 50)
        @test ll[:, 7] ≈ logpdf.(Normal.(post.mu, post.sigma), m.y[7])
        @test size(compare_models("m" => ll; criterion = :PSIS)) == (1, 7)
    end

    @testset "Stan-style lpmfs" begin
        for (k, n, eta) in [(0, 5, -1.3), (3, 10, 0.4), (7, 7, 2.0)]
            @test binomial_logit_lpmf(k, n, eta) ≈ logpdf(Binomial(n, logistic(eta)), k)
        end
        @test isfinite(binomial_logit_lpmf(3, 10, 40.0))   # logistic(40.0) rounds to 1
        for (k, eta) in [(0, -0.5), (4, 1.2), (30, 3.3)]
            @test poisson_log_lpmf(k, eta) ≈ logpdf(Poisson(exp(eta)), k)
        end
        @test categorical_logit_lpmf(2, (0.3, -1.1, 0.0)) ≈ log(softmax([0.3, -1.1, 0.0])[2])
    end

    @testset "compare_posteriors" begin
        p1 = DataFrame("a.1" => [1.0, 2.0, 3.0], "a.2" => [0.0, 0.0, 3.0], "b" => [1.0, 1.0, 4.0])
        p2 = DataFrame("a.1" => [2.0, 3.0, 4.0], "b" => [1.0, 2.0, 3.0])
        c = compare_posteriors(p1, p2)
        @test c.parameters == ["a.1", "b"]
        @test c.z ≈ [-1.0, 0.0]
        @test compare_posteriors(p1, p2, [:a]).parameters == ["a.1"]
    end

    if haskey(ENV, "CMDSTAN")
        @testset "Same posterior as Stan" begin
            stan_model = "
            data { int N; vector[N] y; }
            parameters { real mu; real<lower=0> sigma; vector[2] b; }
            model { mu ~ normal(0, 5); sigma ~ exponential(1); b ~ normal(0, 1);
                    y ~ normal(mu, sigma); }"
            fit = stan(StanModel("srsupport_dhmc", stan_model), Sample();
                data = (N = 50, y = m.y), seed = 1)
            c = compare_posteriors(posterior_df(dhmc_sample(m, t; rng = Xoshiro(2))), posterior_df(fit))
            @test all(abs.(c.z) .< 0.15)
        end
    end
end
