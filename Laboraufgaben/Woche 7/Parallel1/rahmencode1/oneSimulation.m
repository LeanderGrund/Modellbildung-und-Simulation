function meanV = oneSimulation()
% Systemparameter (Nagel-Schreckenberg-Modell)
L = 1000;       % Länge der Straße (Zellen)
N = 300;        % Anzahl der Fahrzeuge (Dichte = 0.3)
v_max = 5;      % Maximalgeschwindigkeit
p = 0.3;        % Trödelwahrscheinlichkeit
steps = 500;    % Anzahl der Zeitschritte

% Zufällige Startpositionen und Geschwindigkeiten
pos = sort(randperm(L, N));
vel = randi([0, v_max], 1, N);

% Simulationsschleife
for t = 1:steps
    % 1. Beschleunigen
    vel = min(vel + 1, v_max);

    % 2. Abbremsen (Abstand zum Vordermann)
    dist = mod(diff([pos, pos(1)]), L) - 1;
    vel = min(vel, dist);

    % 3. Trödeln
    rand_mask = (rand(1, N) < p) & (vel > 0);
    vel(rand_mask) = vel(rand_mask) - 1;

    % 4. Bewegung (periodische Randbedingung)
    pos = mod(pos - 1 + vel, L) + 1;
end

% Rückgabewert: Mittlere Geschwindigkeit am Ende
meanV = mean(vel);
end