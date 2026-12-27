# %%
import numpy as np
A = np.array([[3., 1.], [1., 2.]])
b = np.array([5., 5.])
# %%
x = np.linalg.solve(A, b)
residual = np.linalg.norm(A @ x - b, np.inf)
assert np.allclose(x, [1., 2.], atol=1e-12, rtol=0) and residual < 1e-12
print('残差', residual)
for row in np.column_stack((A, b)):
    print(*row)
print('解', *x)
