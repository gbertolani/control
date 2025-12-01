function R = routh_sym(p)
    pkg load symbolic;
    syms k;    % por si usás k en los coeficientes

    n = length(p);
    m = ceil(n/2);

    % Matriz simbólica
    R = sym(zeros(n, m));

    % Primera fila: coeficientes pares (a_n, a_(n-2), ...)
    R(1,1:m) = p(1:2:end);

    % Segunda fila: coeficientes impares (a_(n-1), a_(n-3), ...)
    if mod(n,2) == 0
        R(2,1:m) = p(2:2:end);
    else
        R(2,1:m-1) = p(2:2:end);
        R(2,m) = 0;
    end

    % Filas siguientes
    for i = 3:n
        for j = 1:m-1
            num = R(i-1,1)*R(i-2,j+1) - R(i-2,1)*R(i-1,j+1);
            den = R(i-1,1);
            R(i,j) = simplify(num/den);   % o expand(num/den)
        end
    end
end

pkg load symbolic
syms k
p = [1 5 6 2+k];
R = routh(p)

