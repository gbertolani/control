function [z, p] = compensador_geo_plot_full(P, phi_deg)
  % COMPENSADOR_GEO_PLOT_FULL
  %  P       : polo deseado (complex o [sigma omega])
  %  phi_deg : ángulo de compensación total (en grados)
  %
  % Devuelve:
  %  z : posición del cero (real)
  %  p : posición del polo (real)
  %
  % Grafica:
  %  - eje real e imaginario
  %  - recta P->0
  %  - recta horizontal por P (hacia la izquierda)
  %  - bisectriz
  %  - rectas hacia cero y polo
  %  - arcos de ángulo en el punto P:
  %       * entre horizontal y P->0  (APO)
  %       * entre horizontal y P->cero
  %       * entre horizontal y P->polo
  %       * entre P->cero y P->polo  (phi)
  %       * entre bisectriz y P->cero (phi/2)
  %       * entre bisectriz y P->polo (phi/2)

  % --- Helper para normalizar ángulos en grados a [-180, 180) ---
  normdeg = @(deg) (mod(deg + 180, 360) - 180);

  % Aseguro que P sea complejo
  if numel(P) == 2
    P = P(1) + 1i*P(2);
  end

  sigma = real(P);
  omega = imag(P);

  phi = phi_deg * pi / 180;

  % ----- Ángulos de las direcciones (en radianes) -----
  % Horizontal hacia la izquierda
  alpha = pi;                  % vector (-1,0) en el punto P

  % Recta desde P hacia el origen
  beta  = atan2(-omega, -sigma);

  % Bisectriz: suma de vectores unitarios
  ux = cos(alpha) + cos(beta);
  uy = sin(alpha) + sin(beta);
  theta_b = atan2(uy, ux);

  % Rectas hacia el cero y hacia el polo
  theta_z = theta_b - phi/2;
  theta_p = theta_b + phi/2;

  % ----- Intersecciones con eje real: cero y polo -----
  z = sigma - omega * (cos(theta_z) / sin(theta_z));
  p = sigma - omega * (cos(theta_p) / sin(theta_p));

  % ----- Pasar todo a grados y normalizar -----
  alpha_deg   = normdeg(alpha   * 180/pi);
  beta_deg    = normdeg(beta    * 180/pi);
  theta_b_deg = normdeg(theta_b * 180/pi);
  theta_z_deg = normdeg(theta_z * 180/pi);
  theta_p_deg = normdeg(theta_p * 180/pi);

  % Ángulos relativos (en grados)
  ang_APO   = normdeg(beta_deg     - alpha_deg);      % horiz vs P->0
  ang_h_z   = normdeg(theta_z_deg  - alpha_deg);      % horiz vs P->cero
  ang_h_p   = normdeg(theta_p_deg  - alpha_deg);      % horiz vs P->polo
  ang_z_p   = normdeg(theta_p_deg  - theta_z_deg);    % P->cero vs P->polo (phi)
  ang_b_z   = normdeg(theta_z_deg  - theta_b_deg);    % bisectriz vs P->cero
  ang_b_p   = normdeg(theta_p_deg  - theta_b_deg);    % bisectriz vs P->polo

  % ----- Imprimir todo -----
  fprintf('P = (sigma, omega) = (%.4f, %.4f)\n', sigma, omega);
  fprintf('phi (compensación total)      = %.2f°\n\n', phi_deg);

  fprintf('ÁNGULOS ABSOLUTOS (respecto al eje real positivo):\n');
  fprintf('  alpha   (horizontal izq.)   = %.2f°\n', alpha_deg);
  fprintf('  beta    (P -> 0)            = %.2f°\n', beta_deg);
  fprintf('  theta_b (bisectriz)         = %.2f°\n', theta_b_deg);
  fprintf('  theta_z (P -> cero)         = %.2f°\n', theta_z_deg);
  fprintf('  theta_p (P -> polo)         = %.2f°\n\n', theta_p_deg);

  fprintf('ÁNGULOS EN EL PUNTO P (diferencias entre rectas):\n');
  fprintf('  ∠(horizontal, P->0)         = %.2f°   (APO)\n', ang_APO);
  fprintf('  ∠(horizontal, P->cero)      = %.2f°\n', ang_h_z);
  fprintf('  ∠(horizontal, P->polo)      = %.2f°\n', ang_h_p);
  fprintf('  ∠(P->cero, P->polo)         = %.2f°   (≈ phi)\n', ang_z_p);
  fprintf('  ∠(bisectriz, P->cero)       = %.2f°   (≈ -phi/2)\n', ang_b_z);
  fprintf('  ∠(bisectriz, P->polo)       = %.2f°   (≈ +phi/2)\n\n', ang_b_p);

  fprintf('Cero z = %.4f, Polo p = %.4f\n\n', z, p);

  % ---------- GRÁFICO ----------
  xs = [0, sigma, z, p];
  ys = [0, omega];
  dx = max(xs) - min(xs);
  dy = max(ys) - min(ys);
  if dx == 0, dx = 1; end
  if dy == 0, dy = 1; end
  margin = 0.3 * max(dx, dy);

  x_min = min(xs) - margin;
  x_max = max(xs) + margin;
  y_min = min([0, omega]) - margin;
  y_max = max([0, omega]) + margin;

  figure; hold on; grid on;
  axis([x_min x_max y_min y_max]);
  axis equal;
  xlabel('Re(s)');
  ylabel('Im(s)');
  title('Construcción geométrica del compensador (ángulos completos)');

  % Ejes
  plot([x_min x_max], [0 0], 'k-');  % eje real
  plot([0 0], [y_min y_max], 'k-');  % eje imaginario

  % Punto P, origen, cero y polo
  plot(sigma, omega, 'ro', 'MarkerFaceColor', 'r'); text(sigma, omega, '  P');
  plot(0, 0, 'ko', 'MarkerFaceColor', 'k');        text(0, 0, '  O');
  plot(z, 0, 'bo', 'MarkerFaceColor', 'b');        text(z, 0, '  z');
  plot(p, 0, 'go', 'MarkerFaceColor', 'g');        text(p, 0, '  p');

  % Recta horizontal por P (hacia la izquierda)
  plot([x_min sigma], [omega omega], 'b-', 'LineWidth', 1.5);

  % Recta P -> 0
  plot([sigma 0], [omega 0], 'g-', 'LineWidth', 1.5);

  % Bisectriz desde P
  L = max(dx, dy) * 1.5;
  bx = sigma + L * cos(theta_b);
  by = omega + L * sin(theta_b);
  plot([sigma bx], [omega by], 'm--', 'LineWidth', 1.5);

  % Recta P -> z
  plot([sigma z], [omega 0], 'r-', 'LineWidth', 1.5);

  % Recta P -> p
  plot([sigma p], [omega 0], 'c-', 'LineWidth', 1.5);

  % ----- Arcos de ángulo alrededor de P -----
  R = max(dx, dy);

  % 1) APO: horizontal vs P->0
  r_ap = 0.12 * R;
  ang1 = alpha;
  ang2 = beta;
  t = linspace(ang1, ang2, 50);
  plot(sigma + r_ap*cos(t), omega + r_ap*sin(t), 'k', 'LineWidth', 1.2);
  text(sigma + 1.1*r_ap*cos((ang1+ang2)/2), ...
       omega + 1.1*r_ap*sin((ang1+ang2)/2), ...
       sprintf('APO = %.1f°', ang_APO));

  % 2) horizontal vs P->cero
  r_hz = 0.18 * R;
  ang1 = alpha;
  ang2 = theta_z;
  t = linspace(ang1, ang2, 50);
  plot(sigma + r_hz*cos(t), omega + r_hz*sin(t), 'k-', 'LineWidth', 1.0);
  text(sigma + 1.1*r_hz*cos((ang1+ang2)/2), ...
       omega + 1.1*r_hz*sin((ang1+ang2)/2), ...
       sprintf('h-z = %.1f°', ang_h_z));

  % 3) horizontal vs P->polo
  r_hp = 0.22 * R;
  ang1 = alpha;
  ang2 = theta_p;
  t = linspace(ang1, ang2, 50);
  plot(sigma + r_hp*cos(t), omega + r_hp*sin(t), 'k-', 'LineWidth', 1.0);
  text(sigma + 1.1*r_hp*cos((ang1+ang2)/2), ...
       omega + 1.1*r_hp*sin((ang1+ang2)/2), ...
       sprintf('h-p = %.1f°', ang_h_p));

  % 4) φ total entre P->cero y P->polo
  ang1 = theta_z;
  ang2 = theta_p;
  r_phi = 0.28 * R;
  t = linspace(ang1, ang2, 50);
  plot(sigma + r_phi*cos(t), omega + r_phi*sin(t), 'k', 'LineWidth', 1.2);
  text(sigma + 1.1*r_phi*cos((ang1+ang2)/2), ...
       omega + 1.1*r_phi*sin((ang1+ang2)/2), ...
       sprintf('\\phi = %.1f°', ang_z_p));

  % 5) φ/2 entre bisectriz y P->cero
  ang1 = theta_b;
  ang2 = theta_z;
  r_bz = 0.34 * R;
  t = linspace(ang1, ang2, 40);
  plot(sigma + r_bz*cos(t), omega + r_bz*sin(t), 'k--', 'LineWidth', 1.0);
  text(sigma + 1.1*r_bz*cos((ang1+ang2)/2), ...
       omega + 1.1*r_bz*sin((ang1+ang2)/2), ...
       sprintf('\\phi/2 = %.1f°', abs(ang_b_z)));

  % 6) φ/2 entre bisectriz y P->polo
  ang1 = theta_b;
  ang2 = theta_p;
  r_bp = 0.40 * R;
  t = linspace(ang1, ang2, 40);
  plot(sigma + r_bp*cos(t), omega + r_bp*sin(t), 'k--', 'LineWidth', 1.0);
  text(sigma + 1.1*r_bp*cos((ang1+ang2)/2), ...
       omega + 1.1*r_bp*sin((ang1+ang2)/2), ...
       sprintf('\\phi/2 = %.1f°', abs(ang_b_p)));

  hold off;
end

% Polo deseado P = -2 + 3j, ángulo de compensación 40°
P = [-1.2, 3.81];        % o bien:  P = -2 + 3i;
phi = -44.84;
[z, p] = compensador_geo_plot_full(P, phi);

