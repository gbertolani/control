function info = analizar_punto_rlocus_grafico(num, den, K, Kmax_plot)
  % ANALIZAR_PUNTO_RLOCUS_GRAFICO
  % Igual que analizar_punto_rlocus, pero agrega plots:
  %  (1) Plano-s con polos, dominantes, líneas de zeta y wn
  %  (2) Respuesta al escalón con marcas tr, tp, ts(2%)
  %
  % Uso:
  %   info = analizar_punto_rlocus_grafico(num, den, K)
  %   info = analizar_punto_rlocus_grafico(num, den, K, Kmax_plot)

  pkg load control;

  if nargin < 4
    Kmax_plot = max(10, abs(K)*2);  % rango de dibujo automático
  end

  num = num(:).';
  den = den(:).';

  nd = length(den);
  nn = length(num);

  if nn > nd
    error("Planta impropia (grado num > grado den).");
  end

  num_pad = [zeros(1, nd-nn), num];
  char_poly = den + K*num_pad;

  poles_cl = roots(char_poly);

  % Ordenar polos por parte real (dominantes a la derecha)
  [~, idx] = sort(real(poles_cl), "descend");
  poles_sorted = poles_cl(idx);

  % Buscar primer par complejo conjugado dominante
  dom_pair = [];
  for i = 1:length(poles_sorted)
    p = poles_sorted(i);
    if imag(p) > 1e-8
      j = find(abs(poles_cl - conj(p)) < 1e-5, 1);
      if ~isempty(j)
        dom_pair = [p; conj(p)];
        break;
      end
    end
  end

  if isempty(dom_pair)
    dom_pair = poles_sorted(1);
  end

  % --- Parámetros 2º orden si hay par complejo ---
  if length(dom_pair) == 2
    p_dom = dom_pair(1);      % Im>0
    sigma = real(p_dom);
    wd = abs(imag(p_dom));
    wn = sqrt(sigma^2 + wd^2);
    zeta = -sigma/wn;

    theta = atan2(wd, -sigma);
    theta_deg = theta * 180/pi;

    tp = pi/wd;
    ts_2 = 4/(zeta*wn);
    ts_5 = 3/(zeta*wn);
    Mp = exp(-zeta*pi/sqrt(1-zeta^2))*100;

    phi = atan(sqrt(1-zeta^2)/zeta);
    tr = (pi - phi)/wd;

    orden = 2;
  else
    p_dom = dom_pair(1);
    sigma = real(p_dom);
    wd = 0;
    wn = abs(sigma);
    zeta = 1;

    theta_deg = 180;

    tp = NaN; ts_2 = NaN; ts_5 = NaN; Mp = 0; tr = NaN;
    orden = 1;
  end

  % --- Struct salida ---
  info = struct();
  info.K = K;
  info.char_poly = char_poly;
  info.poles_cl = poles_cl;
  info.poles_dominantes = dom_pair;

  info.orden_aprox = orden;
  info.sigma = sigma;
  info.zeta = zeta;
  info.wn = wn;
  info.wd = wd;
  info.angulo_deg = theta_deg;

  info.tr = tr;
  info.tp = tp;
  info.ts_2 = ts_2;
  info.ts_5 = ts_5;
  info.Mp = Mp;

  % =========================
  % (1) PLOT PLANO-S
  % =========================
  figure; clf; hold on; grid on;

  % Planteo límites de ejes
  re_min = min(real(poles_cl)) - 1;
  re_max = max(real(poles_cl)) + 1;
  im_max = max(abs(imag(poles_cl))) + 1;
  if im_max < 1, im_max = 1; end

  axis([re_min re_max -im_max im_max]);

  % Polos lazo cerrado
  plot(real(poles_cl), imag(poles_cl), 'x', 'markersize', 9, 'linewidth', 1.5);

  % Dominantes resaltados
  plot(real(dom_pair), imag(dom_pair), 'o', 'markersize', 9, 'linewidth', 2);

  % Ejes
  plot([re_min re_max],[0 0],'k-');
  plot([0 0],[-im_max im_max],'k-');

  % Si hay par complejo, dibujar ζ const + círculo wn + vector ángulo
  if orden == 2
    % Rayos de zeta constante (por ejemplo 0.2 a 0.9)
    zetas = [0.2 0.4 0.6 0.7 0.8 0.9];
    for z = zetas
      ang = acos(z);
      r = linspace(0, max(abs(real(poles_cl)))+max(abs(imag(poles_cl)))+2, 200);
      x1 = -r*cos(ang); y1 = r*sin(ang);
      x2 = -r*cos(ang); y2 = -r*sin(ang);
      plot(x1,y1,'--'); plot(x2,y2,'--');
    end

    % Círculo de wn del dominante
    t = linspace(0,2*pi,400);
    xw = wn*cos(t); yw = wn*sin(t);
    plot(xw, yw, ':', 'linewidth', 1.5);

    % Vector desde origen al polo dominante del 2º cuadrante
    plot([0 real(p_dom)], [0 imag(p_dom)], '-', 'linewidth', 2);

    % Texto
    text(real(p_dom), imag(p_dom),
         sprintf("  p_dom = %.3f %+.3fj", real(p_dom), imag(p_dom)));
    text(re_min*0.6, im_max*0.8,
         sprintf("ζ≈%.3f | ωn≈%.3f | ωd≈%.3f | θ≈%.1f°",
                 zeta, wn, wd, theta_deg));
  end

  title(sprintf("Plano-s en K = %.3g", K));
  xlabel("Re{s}");
  ylabel("Im{s}");
  legend("Polos LC", "Dominantes", "location", "bestoutside");
  hold off;

  % =========================
  % (2) PLOT RESPUESTA ESCALÓN
  % =========================
  G0 = tf(num, den);
  T = feedback(K*G0, 1);   % lazo cerrado unitario

  [y, t] = step(T);

  figure; clf; grid on; hold on;
  plot(t, y, 'linewidth', 1.8);

  % Marcas teóricas si orden 2
  if orden == 2
    % tr, tp, ts2
    yl = ylim();

    if ~isnan(tr)
      plot([tr tr], yl, '--', 'linewidth', 1.2);
      text(tr, yl(2)*0.9, sprintf("  tr≈%.2fs", tr));
    end

    if ~isnan(tp)
      plot([tp tp], yl, '--', 'linewidth', 1.2);
      text(tp, yl(2)*0.8, sprintf("  tp≈%.2fs", tp));
    end

    if ~isnan(ts_2)
      plot([ts_2 ts_2], yl, '--', 'linewidth', 1.2);
      text(ts_2, yl(2)*0.7, sprintf("  ts(2%%)≈%.2fs", ts_2));
    end

    % Valor final + banda 2%
    yfin = y(end);
    plot(t, yfin*ones(size(t)), ':', 'linewidth', 1.2);
    plot(t, 1.02*yfin*ones(size(t)), ':');
    plot(t, 0.98*yfin*ones(size(t)), ':');
    text(t(end)*0.6, yfin*1.03, "banda 2%");

    % Overshoot teórico
    text(t(end)*0.05, yl(2)*0.9, sprintf("Mp≈%.1f%%", Mp));
  end

  title(sprintf("Respuesta al escalón (K = %.3g)", K));
  xlabel("t [s]");
  ylabel("y(t)");
  hold off;

  % =========================
  % PRINT RESUMEN
  % =========================
  fprintf("\n=== Análisis en K = %.4g ===\n", K);
  fprintf("Polos lazo cerrado:\n");
  disp(poles_cl.');

  fprintf("Polos dominantes:\n");
  disp(dom_pair.');

  if orden == 2
    fprintf("sigma = %.4f\n", sigma);
    fprintf("wd (frecuencia amortiguada) = %.4f rad/s\n", wd);
    fprintf("wn (frecuencia natural)     = %.4f rad/s\n", wn);
    fprintf("zeta (ε) = %.4f\n", zeta);
    fprintf("angulo (Q2) = %.2f°\n", theta_deg);

    fprintf("\n--- Aproximación 2º orden ---\n");
    fprintf("Tiempo de subida tr ≈ %.4f s\n", tr);
    fprintf("Tiempo pico tp      = %.4f s\n", tp);
    fprintf("Tiempo estab. ts(2%%) ≈ %.4f s\n", ts_2);
    fprintf("Tiempo estab. ts(5%%) ≈ %.4f s\n", ts_5);
    fprintf("Sobreimpulso Mp ≈ %.2f %%\n", Mp);
  else
    fprintf("\nNo hay par complejo dominante → sobreamortiguado.\n");
  end
  fprintf("=============================\n");
end

num = [1 5];
den = [1 2 3 0];

K = 40;
info = analizar_punto_rlocus_grafico(num, den, K);

