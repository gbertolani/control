function usar_rlocusx(num, den, allow_negative, Kmax, interact_negativo)
  % USAR_RLOCUSX  Root locus interactivo rlocusx con planta parametrizable
  %
  % Uso básico (modo clásico, K >= 0 sobre G):
  %   usar_rlocusx(num, den)
  %
  % Con parámetros extra:
  %   usar_rlocusx(num, den, allow_negative)
  %   usar_rlocusx(num, den, allow_negative, Kmax)
  %   usar_rlocusx(num, den, allow_negative, Kmax, interact_negativo)
  %
  % num, den          : coeficientes polinomiales de G(s)
  % allow_negative    : true/false → intenta dibujar K negativos y positivos
  % Kmax              : límite máximo del valor absoluto de K
  % interact_negativo : true/false → si true, se dibuja -G(s) con K >= 0,
  %                      lo que equivale a G(s) con K <= 0.
  %
  % NOTA:
  %   - Si interact_negativo = true, se ignora allow_negative y se usan solo K >= 0
  %     sobre la planta -G(s). El K que muestra rlocusx corresponde a
  %     K_efectivo = -K en la planta original.

  pkg load control;

  % Defaults
  if nargin < 3
    allow_negative = false;    % por defecto: solo K>=0
  end

  if nargin < 4
    Kmax = 100;                % rango por defecto
  end

  if nargin < 5
    interact_negativo = false; % por defecto: no invertir la planta
  end

  % Aseguro formato fila
  num = num(:).';
  den = den(:).';

  % Chequeo de planta propia
  if length(num) > length(den)
    error(["La planta es IMPROPIA (grado(num) > grado(den)).\n", ...
           "rlocusx en Octave no la soporta bien.\n", ...
           "Asegurate de que grado(den) >= grado(num)."]);
  end

  G0 = tf(num, den);

  % ---- Modo interact_negativo: usar -G con K >= 0 ----
  if interact_negativo
    G = -G0;
    allow_negative = false;  % forzamos solo K>=0 en el dibujo
    fprintf("\nModo INTERACTIVO NEGATIVO activado:\n");
    fprintf("  • Se está dibujando el locus de -G(s) con K >= 0.\n");
    fprintf("  • El K que muestra rlocusx corresponde a K_efectivo = -K en la planta original.\n\n");
  else
    G = G0;
  end

  % ---- Definir rango de K ----
  if allow_negative
    K_range = linspace(-Kmax, Kmax, 1000);
    fprintf("\nModo extendido: se permiten K negativos y positivos (%.1f a %.1f)\n", -Kmax, Kmax);
  else
    K_range = linspace(0, Kmax, 800);
    if interact_negativo
      fprintf("K dibujado desde 0 hasta %.1f sobre -G(s) (equivalente a K <= 0 en G(s)).\n", Kmax);
    else
      fprintf("\nModo clásico: solo K >= 0 (0 a %.1f) sobre G(s).\n", Kmax);
    end
  end

  % ---- Dibujar rlocusx con rango especificado ----
  figure; clf;
  rlocusx(G, K_range);
  grid on;

  if interact_negativo
    title(sprintf('Root Locus interactivo de -G(s) (K >= 0, K_efectivo = -K)'));
  elseif allow_negative
    title(sprintf('Root Locus interactivo (K desde -%.1f hasta %.1f)', Kmax, Kmax));
  else
    title(sprintf('Root Locus interactivo (K desde 0 hasta %.1f)', Kmax));
  end

  fprintf("Hacé click en el root locus. rlocusx mostrará K y polos en consola.\n");
  if interact_negativo
    fprintf("Recordá: K_efectivo (sobre G original) = -K_mostrado.\n");
  end
end

num = [1 2 26];
den = [1 3 4 2];
% K >0
% usar_rlocusx(num, den);

% Dibujar K negativos
% usar_rlocusx(num, den, true, 200);   % K desde -200 a 200

% Modo interactivo negativo
% usar_rlocusx(num, den, false, 200, true);

usar_rlocusx(num, den, false, 200, true);
