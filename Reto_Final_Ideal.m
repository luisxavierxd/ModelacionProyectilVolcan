%% =========================================================
% SIMULACIÓN DE PROYECTIL DE VOLCAN IDEAL
%% =========================================================
clc; clear; close all

% Parámetros iniciales
vi = 200;         % velocidad inicial (m/s)
theta = 45;      % ángulo (°)
g = 9.81;        % gravedad (m/s^2)
dt = 0.01;       % paso de integración (s)
y0 = 2500;       % altura inicial (m)

% Conversión de ángulo y componentes iniciales
theta = deg2rad(theta);
vx = vi * cos(theta);
vy = vi * sin(theta);

% Condiciones iniciales
x = 0;
y = y0;
t = 0;

% Vectores para guardar resultados
X = x;
Y = y;
T = t;
VX = vx;
VY = vy;

% Integración con Euler
while y >= 0
    ax = 0;
    ay = -g;
    
    vx = vx + ax * dt;
    vy = vy + ay * dt;
    
    x = x + vx * dt;
    y = y + vy * dt;
    
    t = t + dt;
    
    % Guardar resultados
    X(end+1) = x;
    Y(end+1) = y;
    T(end+1) = t;
    VX(end+1) = vx;
    VY(end+1) = vy;
end

%% Figura 1: Trayectoria
figure
plot(X, Y, 'b', 'LineWidth', 1.5)
xlabel('x (m)')
ylabel('y (m)')
title('Tiro parabólico con método de Euler (y_0 = 2500 m)')
grid on
axis equal

%% Figura 2: Velocidades vs tiempo
figure
plot(T, VX, 'r', 'LineWidth', 1.5)
hold on
plot(T, VY, 'g', 'LineWidth', 1.5)
xlabel('Tiempo (s)')
ylabel('Velocidad (m/s)')
title('Componentes de velocidad vs tiempo')
legend('Vx', 'Vy')
grid on

%% Figura 3: Posiciones vs tiempo
figure
plot(T, X, 'm', 'LineWidth', 1.5)
hold on
plot(T, Y, 'c', 'LineWidth', 1.5)
xlabel('Tiempo (s)')
ylabel('Posición (m)')
title('Posiciones x, y vs tiempo')
legend('x', 'y')
grid on
