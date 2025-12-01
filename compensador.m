function [z, p] = compensador_geo(P, phi_deg)
  % COMPENSADOR_GEO  Calcula cero y polo (reales) de un compensador de adelanto
  % dados:
  %   P       : polo deseado (complex)  P = sigma + j*omega
  %   phi_deg : ángulo de compensación total (en grados)
  %
  % Devuelve:
  %   z : posición del CERO (real)
  %   p : posición del POLO (real)
  %
  % Construcción:
  %   - Se toma el ángulo entre la horizontal hacia la izquierda y la recta P->0
  %   - Se calcula la bisectriz
  %   - Se aplican ±phi/2 sobre esa bisectriz
  %   - Se intersectan esas rectas con el eje real (σ), usando trigonometría

  % Aseguro que P sea complejo
  if numel(P) == 2
    P = P(1) + 1i*P(2);
  end

  sigma = real(P);
  omega = imag(P);

  % Pasar phi a radianes
  phi = phi_deg * pi / 180;

  % Dirección de la horizontal hacia la izquierda: ángulo = pi
  alpha = pi;

  % Dirección de la recta desde P al origen: vector (0 - sigma, 0 - omega)
  beta = atan2(-omega, -sigma);

  % Bisectriz: usar suma de vectores unitarios para evitar problemas de 2π
  ux = cos(alpha) + cos(beta);
  uy = sin(alpha) + sin(beta);
  theta_b = atan2(uy, ux);   % ángulo de la bisectriz

  % Ángulos de las rectas que van al cero y al polo
  theta_z = theta_b - phi/2;
  theta_p = theta_b + phi/2;

  % Intersección con el eje real: x = sigma - omega * cot(theta)
  % (mismo que: sigma + t*cos(theta), con t = -omega/sin(theta))
  z = sigma - omega * (cos(theta_z) / sin(theta_z));
  p = sigma - omega * (cos(theta_p) / sin(theta_p));
end


P = -2 + 3i;
phi = 40;     % grados

[z, p] = compensador_geo(P, phi)

% z y p te van a salir ambos negativos (eje real izquierdo)
