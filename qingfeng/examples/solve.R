# %%
A <- matrix(c(3, 1, 1, 2), nrow = 2)
b <- c(5, 5)
# %%
x <- solve(A, b)
residual <- max(abs(A %*% x - b))
stopifnot(max(abs(x - c(1, 2))) < 1e-12, residual < 1e-12)
cat("残差", residual, "\n")
write.table(cbind(A, b), row.names = FALSE, col.names = FALSE)
cat("解", x, "\n")
