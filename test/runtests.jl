using StatisticalRethinkingDHMCPlutoSupport
using Test

# Before CmdStan.jl is loaded: the package works without it
@testset "Without CmdStan.jl" begin
    @test Base.get_extension(StatisticalRethinkingDHMCPlutoSupport, :CmdStanExt) === nothing
    @test !isdefined(@__MODULE__, :StanModel)
    err = try
        compare_with_stan("m", "", nothing, DataFrame())
    catch e
        e
    end
    @test err isa MethodError
    @test occursin("using CmdStan", sprint(showerror, err))
end

using CmdStan

@testset "StatisticalRethinkingDHMCPlutoSupport" begin
    @test Base.get_extension(StatisticalRethinkingDHMCPlutoSupport, :CmdStanExt) !== nothing
    # The re-exported StatisticalRethinking.jl, with its CmdStan extension
    @test isdefined(@__MODULE__, :model_summary) && isdefined(@__MODULE__, :binomial_logit_lpmf)
    @test Base.get_extension(StatisticalRethinking, :CmdStanExt) !== nothing
    @test isfile(sr_datadir("Howell1.csv"))
    include(joinpath(@__DIR__, "test_dhmc.jl"))
end
