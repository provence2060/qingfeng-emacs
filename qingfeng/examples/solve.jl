# %%
using LinearAlgebra
A = [3.0 1.0; 1.0 2.0]
b = [5.0, 5.0];
# %%
x = A \ b
residual = norm(A * x - b, Inf)
@assert norm(x - [1, 2], Inf) < 1e-12 && residual < 1e-12
println("残差 ", residual)
for row in eachrow(hcat(A, b))
    println(join(row, " "))
end
println("解 ", join(x, " "))
