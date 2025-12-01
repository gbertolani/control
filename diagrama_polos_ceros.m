
% ===========================================
% Diagrama de Polos y Ceros de Z2(s)
% ===========================================

clear all; close all; clc;

% Función Z(s) = (2s^2 + 2s + 5) / (s^2 + s + 4)
num = [1];
den = [2 4];

% Obtener polos y ceros
z = roots(num);
p = roots(den);

% Crear figura
figure;
hold on; grid on;

% Graficar ejes
plot([-10 10], [0 0], 'k', 'LineWidth', 1.5);   % eje real
plot([0 0], [-10 10], 'k', 'LineWidth', 1.5);   % eje imaginario

% Colores aclarados
light_red   = [1.0, 0.6, 0.6];
light_blue  = [0.4, 0.6, 1.0];

% Graficar ceros
plot(real(z), imag(z), 'o', ...
     'Color', light_red, 'MarkerSize', 10, 'LineWidth', 2);

% Graficar polos
plot(real(p), imag(p), 'x', ...
     'Color', light_blue, 'MarkerSize', 12, 'LineWidth', 2);

% Límites del gráfico
axis equal;
xmin = min([real(p); real(z)]) - 2;
xmax = max([real(p); real(z)]) + 2;
ymin = min([imag(p); imag(z)]) - 2;
ymax = max([imag(p); imag(z)]) + 2;
xlim([xmin xmax]);
ylim([ymin ymax]);

% --------------------------------------------
% ESCALA PRINCIPAL CADA 1 + TICKS EN POLOS/CEROS
% --------------------------------------------

% Ticks base cada 1
xticks_base = floor(xmin):1:ceil(xmax);
yticks_base = floor(ymin):1:ceil(ymax);

% Agregar los exactos de polos y ceros
xticks_extra = unique([xticks_base, real(z).', real(p).']);
yticks_extra = unique([yticks_base, imag(z).', imag(p).']);

set(gca, 'XTick', xticks_extra);
set(gca, 'YTick', yticks_extra);

% Etiquetas
xlabel('σ (eje real)', 'FontSize', 12);
ylabel('jω (eje imaginario)', 'FontSize', 12);

% Título
title('Diagrama de polos y ceros de Z3(s)', 'FontSize', 14);

% Leyenda
legend('Eje real','Eje imaginario','Ceros','Polos');

hold off;

