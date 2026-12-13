# Log probability functions named after their Stan counterparts. They work on
# the scale of the linear predictor, so they stay finite (and differentiable)
# where `logistic(eta)` rounds to 0 or 1, or `exp(eta)` overflows.

"""
    binomial_logit_lpmf(k, n, eta)

Stan's `binomial_logit_lpmf(k | n, eta)`: the log probability of `k`
successes in `n` trials with success probability `logistic(eta)`.
"""
binomial_logit_lpmf(k::Integer, n::Integer, eta) =
    first(logabsbinomial(n, k)) + k * eta - n * log1pexp(eta)

"""
    poisson_log_lpmf(k, eta)

Stan's `poisson_log_lpmf(k | eta)`: the log probability of `k` for a Poisson
distribution with rate `exp(eta)`.
"""
poisson_log_lpmf(k::Integer, eta) = k * eta - exp(eta) - loggamma(k + 1)

"""
    categorical_logit_lpmf(k, s)

Stan's `categorical_logit_lpmf(k | s)`: the log probability of category `k`
when the probabilities are `softmax(s)`. `s` can be a vector or a tuple.
"""
categorical_logit_lpmf(k::Integer, s) = s[k] - logsumexp(s)
