function R = routh(p)
    % Routh-Hurwitz table
    % p = vector de coeficientes [a_n a_(n-1) ... a_0]

    n = length(p);
    m = ceil(n/2);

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
            R(i,j) = (R(i-1,1)*R(i-2,j+1) - R(i-2,1)*R(i-1,j+1)) / R(i-1,1);
        end
    end
end

% Ejemplo:
pkg load symbolic
syms k
p = [1 5 6 2+k];
R = routh(p)

% saber si es estable
all(R(:,1) > 0)
