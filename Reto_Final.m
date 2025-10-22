function simulacion_proyectil_volcan_flecha
%% =========================================================
% SIMULACIÓN DE PROYECTIL DE UN VOLCÁN CON ARRASTRE
%% =========================================================

%% ---------------- LIMPIEZA INICIAL ----------------
clc; clear; close all; 
% clc: limpia la ventana de comandos
% clear: elimina todas las variables en memoria
% close all: cierra todas las figuras abiertas

%% ---------------- CREACIÓN DE LA VENTANA ----------------
fig = figure('Name','Simulación de Proyectil Volcán','NumberTitle','off', ...
             'Position',[0 0 1920 1080]);
% figure: crea una ventana para gráficos
% Name: título de la ventana
% NumberTitle off: evita mostrar "Figura 1"
% Position: [posiciónX, posiciónY, ancho, alto] en píxeles

%% ---------------- CREACIÓN DE EJES ----------------
ax = axes('Parent',fig,'Position',[0.35 0.25 0.6 0.7]);
% axes: crea el sistema de coordenadas para la simulación
hold(ax,'on'); grid(ax,'on'); 
% hold on: permite dibujar múltiples objetos sin borrar los anteriores
% grid on: muestra la cuadrícula
xlabel(ax,'x (m)'); ylabel(ax,'y (m)');
title(ax,'Trayectoria del proyectil');

%% ---------------- OBJETOS INICIALES ----------------
hProj = plot(ax,0,0,'ro','MarkerFaceColor','r');
% punto rojo que representa el proyectil
hTray = plot(ax,0,0,'b-','LineWidth',1.5);
% línea azul que representa la trayectoria recorrida

%% ---------------- CREACIÓN DE CAJAS DE INPUT ----------------
inputs = struct(); labels = struct();

[inputs, labels] = crearInput('Velocidad (m/s)', 50, 570, '200', fig, inputs, labels, 'V');
[inputs, labels] = crearInput('Ángulo (°)', 50, 510, '45', fig, inputs, labels, 'A');
[inputs, labels] = crearInput('Diámetro (m)', 50, 450, '0.5', fig, inputs, labels, 'D'); % nuevo input
[inputs, labels] = crearInput('Beta (rebote)', 50, 390, '0.0', fig, inputs, labels, 'B');
[inputs, labels] = crearInput('Y inicial (m)', 50, 330, '2500', fig, inputs, labels, 'Y0');

%% ---------------- VARIABLES DINÁMICAS ----------------
% Mostrar en tiempo real las variables x, y, vx, vy y t
dynText.txtX = uicontrol('Style','text','Position',[50 210 150 20],'String','x = 0.00 m');
dynText.txtY = uicontrol('Style','text','Position',[50 190 150 20],'String','y = 0.00 m');
dynText.txtVx = uicontrol('Style','text','Position',[50 170 150 20],'String','vx = 0.00 m/s');
dynText.txtVy = uicontrol('Style','text','Position',[50 150 150 20],'String','vy = 0.00 m/s');
dynText.txtT  = uicontrol('Style','text','Position',[50 130 150 20],'String','t = 0.00 s');


%% ---------------- BOTÓN SIMULAR ----------------
uicontrol('Style','pushbutton','String','Simular','Position',[50 110 100 25],...
    'Callback',@(~,~) simular(fig, inputs, hProj, hTray, ax, dynText));
% uicontrol: crea un botón
% Callback: función que se ejecuta al presionar el botón

end

%% ======================= FUNCIONES AUXILIARES =======================

function [inputs, labels] = crearInput(nombre, px, py, valorDefault, fig, inputs, labels, campo)
    % Crear una caja de texto con su etiqueta y su label de valor
    uicontrol('Style','text','Position',[px py 120 20],'String',nombre);
    % Etiqueta que indica qué parámetro se está editando
    inputs.(campo) = uicontrol('Style','edit','Position',[px py-20 50 20],'String',valorDefault, ...
        'Callback',@(src,~) actualizarLabel(fig, src, campo));
    % Caja editable donde el usuario ingresa el valor
    labels.(campo) = uicontrol('Style','text','Position',[px+60 py-20 50 20],'String',valorDefault);
    % Label que muestra el valor actual ingresado

    setappdata(fig,'labels',labels);
    % Guardar la estructura labels en la ventana para usar en callbacks
end

function actualizarLabel(fig, src, campo)
    % Función para actualizar el label al lado de la caja cuando cambia el valor
    val = str2double(src.String);
    labels = getappdata(fig,'labels'); % obtener labels actuales
    if isempty(labels)
        labels = struct();
    end
    if isnan(val) || val < 0
        % Si el valor no es válido, revertir al anterior
        if isfield(labels, campo)
            val = str2double(labels.(campo).String);
            src.String = num2str(val);
        else
            val = 0;
        end
    end
    if isfield(labels, campo)
        labels.(campo).String = num2str(val);
    end
    setappdata(fig,'labels',labels); % guardar labels actualizados
end

%% ======================= FUNCION DE SIMULACION =======================
function simular(fig, inputs, hProj, hTray, ax, dynText)
    % Detener cualquier simulación anterior
    setappdata(fig,'simulando',false);
    pause(0.05);

    % ---- eliminar slider y su listener si existen ----
    oldSlider = findobj(fig,'Tag','sliderRecorrido');
    if ~isempty(oldSlider)
        try delete(oldSlider); end
    end
    oldListener = getappdata(fig,'sliderListener');
    if ~isempty(oldListener) && isvalid(oldListener)
        try delete(oldListener); end
    end
    if isappdata(fig,'slider')
        rmappdata(fig,'slider');
    end
    if isappdata(fig,'sliderListener')
        rmappdata(fig,'sliderListener');
    end

    % ---- eliminar flecha anterior si existe ----
    hOldArrow = getappdata(fig,'hArrow');
    if ~isempty(hOldArrow) && isgraphics(hOldArrow)
        try delete(hOldArrow); end
        if isappdata(fig,'hArrow'), rmappdata(fig,'hArrow'); end
    end

    % ---- eliminar imagen del proyectil anterior si existe ----
    hOldImg = getappdata(fig,'hImg');
    if ~isempty(hOldImg) && isgraphics(hOldImg)
        try delete(hOldImg); end
        if isappdata(fig,'hImg'), rmappdata(fig,'hImg'); end
    end

    % ---- eliminar imagen del volcán previo si existe ----
    hOldVolc = getappdata(fig,'hVolc');
    if ~isempty(hOldVolc) && isgraphics(hOldVolc)
        try delete(hOldVolc); end
        if isappdata(fig,'hVolc'), rmappdata(fig,'hVolc'); end
    end

    % Iniciar nueva simulación
    setappdata(fig,'simulando',true);

    %% ---------------- PARÁMETROS FÍSICOS ----------------
    g = 9.81; dt = 0.01; maxTime = 120;
    hTray.XData = []; hTray.YData = [];

    %% ---------------- LEER INPUTS ----------------
    v0 = str2double(inputs.V.String); if isnan(v0), v0 = 20; end
    angulo = str2double(inputs.A.String); if isnan(angulo), angulo = 45; end
    diam = str2double(inputs.D.String); if isnan(diam), diam = 0.5; end
    beta = str2double(inputs.B.String); if isnan(beta), beta = 0.8; end
    y0 = str2double(inputs.Y0.String); if isnan(y0), y0 = 10; end

    %% ---------------- CÁLCULOS DERIVADOS ----------------
    rho_aire = 0.9;           % kg/m^3 a ~2-3 km
    rho_piedra = 2900;        % kg/m^3 basáltica
    Cd = 0.47;                % coeficiente de arrastre esfera
    r = diam/2;               % radio
    A = pi*r^2;               % área proyectada
    V = (4/3)*pi*r^3;         % volumen esfera
    m = rho_piedra * V;       % masa en kg
    k = 0.5 * rho_aire * Cd * A; % coef de resistencia aerodinámica

    theta = deg2rad(angulo);
    vx = v0*cos(theta); vy = v0*sin(theta);
    x = 0; y = y0; t = 0;

    X = x; Y = y;
    F = sumafuerzas(vx, vy, m, g, k);
    rebote_delay = 5; counter = 0;
    escala = 0.5;

    hArrow = quiver(ax,x,y,vx*escala,vy*escala,'r','LineWidth',1.5,...
        'MaxHeadSize',2,'AutoScale','off'); 
    setappdata(fig,'hArrow',hArrow);

    axis(ax,[0 inf 0 inf]);
    axis manual;

    %% ---------------- BUCLE PRINCIPAL ----------------
    % Guardar velocidades y tiempo para graficar
    Vx_hist = vx; Vy_hist = vy; T_hist = t;

    while t < maxTime && getappdata(fig,'simulando')
        drawnow limitrate;
        counter = counter + 1;

        % ----- Aproximación de Euler -----
        F = sumafuerzas(vx, vy, m, g, k); % fuerza actual
        ax = F(1)/m; ay = F(2)/m;

        x_new = x + vx*dt;        % actualización de posición
        y_new = y + vy*dt;

        vx = vx + ax*dt;          % actualización de velocidad
        vy = vy + ay*dt;

        % Rebote
        if y_new < 0, y_new = 0; end
        if y_new <= 0 && counter > rebote_delay
            vy = -vy*sqrt(beta);
            vx = vx*sqrt(beta);
            if (vy^2)/(2*g) < 0.05 && counter > 2*rebote_delay
                break;
            end
        end

        if isnan(vx) || isnan(vy), vx = 0; vy = 0; end

        x = x_new; y = y_new; t = t + dt;
        X(end+1) = x; Y(end+1) = y;

        Vx_hist(end+1) = vx;
        Vy_hist(end+1) = vy;
        T_hist(end+1)  = t;

        hProj.XData = x; hProj.YData = y;
        hTray.XData = X; hTray.YData = Y;

        hArrow = getappdata(fig,'hArrow');
        if ~isempty(hArrow) && isvalid(hArrow)
            set(hArrow,'XData',x,'YData',y,'UData',vx*escala,'VData',vy*escala);
        end

        % Actualizar texto
        set(dynText.txtX,'String',sprintf('x = %.2f m',x));
        set(dynText.txtY,'String',sprintf('y = %.2f m',y));
        set(dynText.txtVx,'String',sprintf('vx = %.2f m/s',vx));
        set(dynText.txtVy,'String',sprintf('vy = %.2f m/s',vy));
        set(dynText.txtT,'String',sprintf('t = %.2f s',t));
    end

    setappdata(fig,'simulando',false);
    axis(ax,[0 max(X)*1.1 0 max([Y y0])*1.1]);
    
    %% ---------------- MOSTRAR IMAGEN DEL VOLCÁN Y PROYECTIL ----------------
   
    figure(fig);  % Asegura que dibujamos en la ventana principal
    
    [imgVolc, ~, alphaVolc] = imread('volcan.png');
    if isempty(alphaVolc)
        alphaVolc = ones(size(imgVolc,1), size(imgVolc,2));
    end
    imgVolc = flipud(imgVolc);
    alphaVolc = flipud(alphaVolc);
    altoVolc = y0;
    factorEscalaY = altoVolc / size(imgVolc,1);
    anchoVolc = size(imgVolc,2) * factorEscalaY;
    xVolc = [0 anchoVolc];
    yVolc = [0 altoVolc];
    hVolc = image(ax, 'CData', imgVolc, 'XData', xVolc, 'YData', yVolc, 'AlphaData', alphaVolc);
    uistack(hVolc,'bottom');
    setappdata(fig,'hVolc',hVolc);
    
    [img, ~, alpha] = imread('roca.png');
    imgGray = im2gray(img);  
    imgGray = repmat(imgGray,1,1,3); 
    factorEscala = 500; 
    hImg = image(ax, 'CData', imgGray, ...
                 'XData', [X(1)-factorEscala/2 X(1)+factorEscala/2], ...
                 'YData', [Y(1)-factorEscala/2 Y(1)+factorEscala/2], ...
                 'AlphaData', alpha);
    uistack(hImg,'top');
    setappdata(fig,'hImg',hImg);
    
    % Slider continuo
    N = length(X); paso = max(1, round(N/1000));
    X_reducido = X(1:paso:end);
    Y_reducido = Y(1:paso:end);
    numPasos = 50;
    slider = uicontrol('Parent',fig,'Style','slider','Tag','sliderRecorrido', ...
        'Min',1,'Max',length(X_reducido),'Value',1, ...
        'SliderStep',[1/(length(X_reducido)-1) , numPasos/(length(X_reducido)-1)], ...
        'Position',[350 60 600 20]);
    addlistener(slider,'ContinuousValueChange', @(src,~) moverImagenRapido(src,hImg,X_reducido,Y_reducido,factorEscala));
    moverImagenRapido(slider,hImg,X,Y,factorEscala);
  
    
    %% ---------------- FIGURA 2: Posición vs Tiempo ----------------
    figure('Name','Posición vs Tiempo','NumberTitle','off');
    plot(T_hist, X, 'b-', 'LineWidth',1.5); hold on;
    plot(T_hist, Y, 'r-', 'LineWidth',1.5);
    xlabel('Tiempo (s)'); ylabel('Posición (m)');
    title('Posición del proyectil vs Tiempo');
    legend('x(t)','y(t)'); grid on;
    
    %% ---------------- FIGURA 3: Velocidad vs Tiempo ----------------
    figure('Name','Velocidad vs Tiempo','NumberTitle','off');
    plot(T_hist, Vx_hist, 'b-', 'LineWidth',1.5); hold on;
    plot(T_hist, Vy_hist, 'r-', 'LineWidth',1.5);
    xlabel('Tiempo (s)'); ylabel('Velocidad (m/s)');
    title('Velocidades del proyectil vs Tiempo');
    legend('vx(t)','vy(t)'); grid on;
end


%% ======================= FUNCION DE FUERZAS =======================
function F = sumafuerzas(vx, vy, m, g, k)
    % Calcula las fuerzas aerodinámicas y de gravedad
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

%% ======================= FUNCION SLIDER =======================
% Mueve la imagen del proyectil sobre la trayectoria en función del valor del slider

function moverImagenRapido(src,hImg,X,Y,factorEscala)
    idx = round(get(src,'Value'));
    idx = max(1,min(idx,length(X))); % limitar índice

    % Calcular centro y mover imagen
    xC = X(idx); yC = Y(idx);
    anchoImg = factorEscala; altoImg = factorEscala;

    % Actualiza solo las coordenadas
    set(hImg,'XData',[xC-anchoImg/2 xC+anchoImg/2], ...
             'YData',[yC-altoImg/2 yC+altoImg/2]);

    % Forzar render rápido sin bloquear la UI
    drawnow limitrate nocallbacks
end
