using StatisticalRethinkingDHMCPlutoSupport, Documenter

# CmdStan.jl activates the CmdStan extension (compare_with_stan's method).
using CmdStan

makedocs(
    sitename = "StatisticalRethinkingDHMCPlutoSupport.jl",
    authors = "Rob Goedman and contributors.",
    modules = [StatisticalRethinkingDHMCPlutoSupport, Base.get_extension(StatisticalRethinkingDHMCPlutoSupport, :CmdStanExt)],
    checkdocs = :exports,
    repo = Remotes.GitHub("StatisticalRethinkingJulia", "StatisticalRethinkingDHMCPlutoSupport.jl"),
    format = Documenter.HTML(prettyurls = haskey(ENV, "GITHUB_ACTIONS"), edit_link = "main"),
    pages = ["Home" => "index.md", "Contents" => "contents.md", "Example" => "example.md",
        "Functions" => "functions.md"],
)

deploydocs(
    repo = "github.com/StatisticalRethinkingJulia/StatisticalRethinkingDHMCPlutoSupport.jl.git",
    devbranch = "main",
    push_preview = true,
)
