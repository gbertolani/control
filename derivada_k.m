function [num_deriv, den_squared, roots_exact, roots_numeric] = derivada_div_pol(num, den)
  pkg load symbolic;

  syms s;

  % Construir N(s) y D(s)
  N = poly2sym(num, s);
  D = poly2sym(den, s);

  % Derivadas
  dN = diff(N, s);
  dD = diff(D, s);

  % Regla del cociente
  numerador = expand(dN * D - N * dD);

  num_deriv   = numerador;
  den_squared = D^2;

  % Intentar raíces exactas
  roots_exact = solve(numerador == 0, s);

  % Si no hay raíces exactas, usar raíces numéricas
  if isempty(roots_exact)
    num_coeffs    = sym2poly(numerador);
    roots_numeric = roots(num_coeffs);
  else
    roots_numeric = double(roots_exact);
  end

  % ==========================
  %      IMPRESIONES
  % ==========================

  disp("Numerador de la derivada (expandido)");
  pretty(numerador)

  disp(" ");
  disp("Denominador de la derivada (D(s)^2) ");
  pretty(den_squared)

  disp(" ");
  disp("Raíces EXACTAS del numerador");
  if isempty(roots_exact)
    disp("No hay raíces exactas representables (grado ≥ 5 o no factorizable)");
  else
    disp(roots_exact)
  end

  disp(" ");
  disp("Raíces NUMÉRICAS del numerador");
  disp(roots_numeric)

endfunction

num = [1 13 54 82 60 0];
den = [1 3];

[num_res, den_res, roots_res] = derivada_div_pol(num, den)
