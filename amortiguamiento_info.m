function info = analizar_punto_rlocus(num, den, K, criterio)
  % ANALIZAR_PUNTO_RLOCUS
  % Dado num, den y K, calcula polos de lazo cerrado,
  % elige polos dominantes y estima parámetros de 2º orden:
  % zeta (ε), wn, wd, ángulo, tr, tp, ts, Mp, etc.
  %
  % Uso:
  %   info = analizar_punto_rlocus(num, den, K)
  %   info = analizar_punto_rlocus(num, den, K, criterio)
  %
  % criterio: (opcional) "real-part" (default) o "slowest"
  %   - "real-part": dominantes = los más cercanos al eje jw (Re más grande)
  %   - "slowest":  dominantes = los de menor |Re| (similar pero más robusto)

  pkg load control;

  if nargin < 4
    criterio = "real-part";
  end

  num = num(:).';
  den = den(:).';

  % --- Polos lazo cerrado ---
  % Polinomio característico: den + K*num (alineando grados)
  nd = length(den);
  nn = length(num);

  if nn > nd
    error("Planta impropia para este análisis (grado num > grado den).");
  end

  num_pad = [zeros(1, nd-nn), num];
  char_poly = den + K*num_pad;

  poles_cl = roots(char_poly);

  % --- Elegir polos dominantes ---
  % ordeno por parte real (más a la derecha = más dominante)
  [~, idx] = sort(real(poles_cl), "descend");
  poles_sorted = poles_cl(idx);

  % busco el primer par complejo conjugado dominante (si existe)
  dom_pair = [];
  for i = 1:length(poles_sorted)
    p = poles_sorted(i);
    if imag(p) > 1e-8
      % busco su conjugado
      j = find(abs(poles_cl - conj(p)) < 1e-5, 1);
      if ~isempty(j)
        dom_pair = [p; conj(p)];
        break;
      end
    end
  end

  if isempty(dom_pair)
    % no hay par complejo: el dominante es real
    dom_pair = poles_sorted(1);
  end

  % --- Si hay par complejo, calculo parámetros de 2º orden ---
  if length(dom_pair) == 2
    p_dom = dom_pair(1);               % el del 2º cuadrante (Im>0)
    sigma = real(p_dom);              % sigma < 0
    wd = abs(imag(p_dom));            % frecuencia amortiguada
    wn = sqrt(sigma^2 + wd^2);        % natural
    zeta = -sigma/wn;                 % constante de amortiguamiento (ε)

    % ángulo respecto al eje real negativo (vector desde origen al polo)
    theta = atan2(wd, -sigma);        % rad
    theta_deg = theta * 180/pi;
    zeta_from_angle = cos(theta);     % debería coincidir con zeta

    % --- Métricas temporales típicas (2º orden) ---
    % Peak time
    tp = pi/wd;

    % Settling time (2%)
    ts_2 = 4/(zeta*wn);

    % Settling time (5%)
    ts_5 = 3/(zeta*wn);

    % Overshoot %
    Mp = exp(-zeta*pi/sqrt(1-zeta^2))*100;

    % Rise time (0–100%) aproximada:
    % tr ≈ (π - φ)/wd,  φ = atan( sqrt(1-zeta^2)/zeta )
    phi = atan(sqrt(1-zeta^2)/zeta);
    tr = (pi - phi)/wd;

    orden = 2;
  else
    % Caso sobreamortiguado / polos reales dominantes
    p_dom = dom_pair(1);
    sigma = real(p_dom);
    wd = 0;
    wn = abs(sigma);
    zeta = 1;  % no aplica realmente como 2º orden complejo

    theta_deg = 180;
    zeta_from_angle = NaN;

    tp = NaN;
    ts_2 = NaN;
    ts_5 = NaN;
    Mp = 0;
    tr = NaN;

    orden = 1;
  end

  % --- Armar salida ---
  info = struct();
  info.K = K;
  info.char_poly = char_poly;
  info.poles_cl = poles_cl;
  info.poles_dominantes = dom_pair;

  info.orden_aprox = orden;
  info.sigma = sigma;
  info.zeta = zeta;                  % ε (amortiguamiento)
  info.zeta_from_angle = zeta_from_angle;
  info.wn = wn;
  info.wd = wd;
  info.angulo_deg = theta_deg;

  info.tr = tr;
  info.tp = tp;
  info.ts_2 = ts_2;
  info.ts_5 = ts_5;
  info.Mp = Mp;

  % --- Print lindo ---
  fprintf("\n=== Análisis en K = %.4g ===\n", K);
  fprintf("Polos lazo cerrado:\n");
  disp(poles_cl.');

  fprintf("Polos dominantes:\n");
  disp(dom_pair.');

  if orden == 2
    fprintf("sigma = %.4f\n", sigma);
    fprintf("wd    = %.4f rad/s\n", wd);
    fprintf("wn    = %.4f rad/s\n", wn);
    fprintf("zeta (ε) = %.4f\n", zeta);
    fprintf("angulo (Q2) = %.2f°  => cos(angulo)=%.4f\n", theta_deg, zeta_from_angle);

    fprintf("\n--- Aproximación 2º orden ---\n");
    fprintf("Tiempo de subida tr ≈ %.4f s\n", tr);
    fprintf("Tiempo pico tp      = %.4f s\n", tp);
    fprintf("Tiempo establec. ts(2%%) ≈ %.4f s\n", ts_2);
    fprintf("Tiempo establec. ts(5%%) ≈ %.4f s\n", ts_5);
    fprintf("Sobreimpulso Mp ≈ %.2f %%\n", Mp);
  else
    fprintf("\nNo hay par complejo dominante → sistema sobreamortiguado.\n");
    fprintf("Dominante real: %.4f\n", p_dom);
  end
  fprintf("=============================\n");
end

% num = [1 5];
% den = [1 2 3 0];

% K = 40;   % el K que quieras analizar
% info = analizar_punto_rlocus(num, den, K);
