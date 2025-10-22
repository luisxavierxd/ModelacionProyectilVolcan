%% =========================================================
% SIMULACIÓN DE ALCANCE MÁXIMO DE PROYECTILES
%% =========================================================

clc; clear; close all;

%% ---------------- PARÁMETROS GENERALES ----------------
numProyectiles = 100000;    % cantidad de simulaciones
angulo = 45;             % ángulo fijo (°)
y0 = 2500;                 % altura inicial (m)
rho_aire = 0.9;          % kg/m^3
rho_piedra = 2900;       % kg/m^3

dt = 0.01;               % paso de tiempo
g = 9.8;                % gravedad
maxTime = 60;            % tiempo máximo de simulación

alcances = zeros(1,numProyectiles); % vector para guardar alcance máximo

%% ---------------- SIMULACIÓN PARA CADA PROYECTIL ----------------
for i = 1:numProyectiles
    % Parámetros aleatorios
    diam = 0.5 + 1.5*rand();          % diámetro 
    Cd   = 0.3 + 0.5*rand();          % coef. de arrastre 
    v0   = 100 + 200*rand();          % velocidad entre

    % Cálculos derivados
    r = diam/2;
    A = pi*r^2;
    V = (4/3)*pi*r^3;
    m = rho_piedra * V;
    k = 0.5 * rho_aire * Cd * A;

    % Condiciones iniciales
    theta = deg2rad(angulo);
    vx = v0*cos(theta);
    vy = v0*sin(theta);
    x = 0; y = y0;

    % Integración Verlet
    t = 0;
    F = sumafuerzas(vx, vy, m, g, k);

    while t < maxTime
        % ----- Aproximación de Euler -----
        F = sumafuerzas(vx, vy, m, g, k); % fuerza actual
        ax = F(1)/m; ay = F(2)/m;
    
        x_new = x + vx*dt;        % actualización de posición
        y_new = y + vy*dt;
    
        vx = vx + ax*dt;          % actualización de velocidad
        vy = vy + ay*dt;
    
        % Rebote en el suelo
        if y_new < 0
            y_new = 0;
            break; % terminar simulación al tocar el suelo
        end
    
        x = x_new;
        y = y_new;
        t = t + dt;
    end


    alcances(i) = x; % guardar alcance máximo
end

%% ---------------- HISTOGRAMA Y DISTRIBUCIÓN ----------------
figure('Name','Distribución de Alcance de Proyectiles','NumberTitle','off');

% Crear histograma con frecuencia absoluta
h = histogram(alcances,15,'FaceColor',[0.6 0.8 1]); 
hold on;

% Obtener alturas de las barras
alturas = h.Values;

% Calcular distribución gaussiana
mu = mean(alcances);
sigma = std(alcances);
xGauss = linspace(min(alcances), max(alcances), 200);
yGauss = (1/(sigma*sqrt(2*pi))) * exp(-(xGauss - mu).^2/(2*sigma^2));

% Escalar gaussiana al máximo del histograma
yGauss = yGauss / max(yGauss) * max(alturas);

plot(xGauss, yGauss, 'r-', 'LineWidth',2);

xlabel('Alcance máximo (m)');
ylabel('Cantidad de proyectiles');
title('Histograma de Alcances con Distribución Gaussiana Ajustada');
legend('Histograma','Distribución Gaussiana');
grid on;

%% ================= FUNCIONES AUXILIARES =================
function F = sumafuerzas(vx, vy, m, g, k)
    v = sqrt(vx^2 + vy^2);
    if v < 1e-6
        Fx = 0;
        Fy = -m*g;
    else
        Fx = -k*v*vx;
        Fy = -m*g - k*v*vy;
    end
    F = [Fx, Fy];
end
