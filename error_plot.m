
function [e_ss, r_ss, y_ss] = plot_ss_error(numG, denG, input_type, A, Tf)
  % plot_ss_error  Grafica entrada/salida y calcula error de régimen permanente
  %
  % [e_ss, r_ss, y_ss] = plot_ss_error(numG, denG, input_type, A, Tf)
  %
  % numG, denG   : coeficientes del numerador y denominador de la planta G(s)
  % input_type   : 'step' | 'ramp' | 'parabola'
  % A            : amplitud (escalón), pendiente (rampa) o factor (parábola)
  % Tf (opcional): tiempo final de simulación (por defecto 20 s)
  %
  % Requiere el paquete "control" de Octave.

  if (nargin < 4)
    error("Faltan parámetros. Uso: plot_ss_error(numG, denG, input_type, A, [Tf])");
  endif

  if (nargin < 5)
    Tf = 20;   % tiempo final por defecto
  endif

  pkg load control;

  % 1) Planta G(s)
  G = tf(numG, denG);

  % 2) Lazo cerrado con realimentación unitaria:
  %    M(s) = G(s) / (1 + G(s))
  M = feedback(G, 1);

  % 3) Vector tiempo
  dt = Tf / 2000;      % ~2000 puntos
  t  = (0:dt:Tf)';

  % 4) Señal de entrada r(t)
  switch input_type
    case 'step'
      r = A * ones(size(t));          % escalón: r(t) = A
    case 'ramp'
      r = A * t;                      % rampa: r(t) = A t
    case 'parabola'
      r = 0.5 * A * t.^2;             % parábola: r(t) = (A/2) t^2
    otherwise
      error("input_type debe ser 'step', 'ramp' o 'parabola'");
  endswitch

  % 5) Simulación de la salida
  [y, t_out] = lsim(M, r, t);

  % 6) Cálculo del error en régimen permanente (promedio último 10 %)
  N = floor(length(t_out) * 0.1);
  r_ss = mean(r(end-N+1:end));
  y_ss = mean(y(end-N+1:end));
  e_ss = r_ss - y_ss;

  % 7) Gráfico
  figure;
  plot(t_out, r, 'LineWidth', 2); hold on; grid on;
  plot(t_out, y, 'LineWidth', 2, 'LineStyle', '--');

  xlabel('t [s]');
  ylabel('Amplitud');
  legend('entrada r(t)', 'salida y(t)', 'Location', 'southeast');

  % puntos de régimen permanente
  plot(t_out(end), r_ss, 'ko', 'MarkerFaceColor', 'k');
  plot(t_out(end), y_ss, 'ko', 'MarkerFaceColor', 'w');

  % línea del error
  line([t_out(end) t_out(end)], [y_ss r_ss], 'Color', 'r', 'LineWidth', 2);

  % texto del error
  text(t_out(end), (r_ss + y_ss)/2, ...
       sprintf('  e_{ss} = %.4g', e_ss), ...
       'Color', 'r', 'FontSize', 12);

  title(sprintf('Entrada: %s  |  e_{ss} = %.4g', input_type, e_ss));

  printf('Error de estado estacionario e_ss = %.6g\n', e_ss);
endfunction

% Ejemplo 1: tu planta G(s) = 2 / [s (s^2 + 2s + 2)]
numG = [2];
denG = [1 2 2 0];   % s^3 + 2 s^2 + 2 s + 0

% Escalón de amplitud 1
plot_ss_error(numG, denG, 'step', 1, 20);

% Rampa de pendiente 3
plot_ss_error(numG, denG, 'ramp', 3, 40);

% Parábola con A = 1
plot_ss_error(numG, denG, 'parabola', 1, 40);
