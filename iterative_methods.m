octave:3> % Grid size
octave:3> m = 32;
octave:4> if (exist('numgrid') == 2 || exist('numgrid') == 5)
>     G = numgrid('S', m);
>     A = delsq(G);
> else
>     % Fallback: Create a 2D Laplacian-style sparse matrix manually if packag
e is missing
>     n = m-2;
>     I = eye(n);
>     e = ones(n,1);
>     T = spdiags([-e 2*e -e], -1:1, n, n);
>     A = kron(I, T) + kron(T, I);
> end
octave:5> b = ones(size(A,1),1);
octave:6> N = length(b);
octave:7> tol = 1e-6;
octave:8> maxIter = 5000;
octave:9> %% Jacobi Iteration
octave:9> tic;
octave:10> x = zeros(N,1);
octave:11> D = diag(diag(A));
octave:12> R = A - D;
octave:13> % Pre-invert D for speed in Octave
octave:13> invD = 1 ./ diag(A);
octave:14> for k = 1:maxIter
>     x_new = invD .* (b - R*x);
>     if norm(x_new-x, inf) < tol, break; end
>     x = x_new;
> end
octave:15> t_jacobi = toc;
octave:16> fprintf('Jacobi Iteration: %.6f seconds, %d iterations\n', t_jacobi
, k);
Jacobi Iteration: 0.923644 seconds, 2511 iterations
octave:17> %% Gauss-Seidel Iteration
octave:17> tic;
octave:18> x = zeros(N,1);
octave:19> L = tril(A);
octave:20> U = triu(A, 1);
octave:21> for k = 1:maxIter
>     % Using L \ ... is efficient in Octave for triangular matrices
>     x_new = L \ (b - U*x);
>     if norm(x_new-x, inf) < tol, break; end
>     x = x_new;
> end
octave:22> t_gs = toc;
octave:23> fprintf('Gauss-Seidel Iteration: %.6f seconds, %d iterations\n', t_
gs, k);
Gauss-Seidel Iteration: 0.828023 seconds, 1324 iterations
octave:24> %% SOR Iteration
octave:24> omega = 1.2;
octave:25> tic;
octave:26> x = zeros(N,1);
octave:27> % Vectorized SOR implementation for Octave performance
octave:27> L_w = tril(A, -1);
octave:28> D = diag(diag(A));
octave:29> U = triu(A, 1);
octave:30> M_w = (D + omega*L_w);
octave:31> for k = 1:maxIter
>     % Using the matrix form: x = (D+wL)^-1 * (w*b - [wU + (w-1)D]*x)
>     x_new = M_w \ (omega*b - (omega*U + (omega-1)*D)*x);
>     if norm(x_new-x, inf) < tol, break; end
>     x = x_new;
> end
octave:32> t_sor = toc;
octave:33> fprintf('SOR Iteration (omega=%.2f): %.6f seconds, %d iterations\n'
, omega, t_sor, k);
SOR Iteration (omega=1.20): 1.100751 seconds, 907 iterations
octave:34> %% Conjugate Gradient (built-in)
octave:34> tic;
octave:35> [x_cg, flag, relres, iter] = pcg(A, b, tol, maxIter);
octave:36> t_cg = toc;
octave:37> fprintf('Conjugate Gradient (pcg): %.6f seconds, %d iterations\n',
t_cg, iter);
Conjugate Gradient (pcg): 0.174835 seconds, 48 iterations
octave:38> %% Summary
octave:38> fprintf('\n--- Results ---\n');

--- Results ---
octave:39> fprintf('Jacobi:         %.6f s\n', t_jacobi);
Jacobi:         0.923644 s
octave:40> fprintf('Gauss-Seidel:   %.6f s\n', t_gs);
Gauss-Seidel:   0.828023 s
octave:41> fprintf('SOR:            %.6f s\n', t_sor);
SOR:            1.100751 s
octave:42> fprintf('Conjugate Grad: %.6f s\n', t_cg);
