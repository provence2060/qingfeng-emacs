# Keep definitions in Main, not in the loop's local scope.
let prompt = ARGS[1]
    for line in eachline(stdin)
        try
            text = String(hex2bytes(line))
            value = Base.include_string(Main, text, "<experiment>")
            if !isnothing(value) && !endswith(rstrip(text), ";")
                show(stdout, MIME"text/plain"(), value)
                println()
            end
        catch err
            showerror(stdout, err)
            println()
        end
        print(prompt)
        flush(stdout)
    end
end
