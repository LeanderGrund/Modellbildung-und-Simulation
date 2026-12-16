function [G,p] = myInit(siz)

p.plot = 1; % create plots?
p.tend = max(siz); % number of timesteps
p.periodic = 0; % periodic?

N0 = 0.1; % Grundbesetzung
N1 = 0.7; % Konzentrationserhöhung

mx = siz(1);
my = siz(2);

% Gitter mit Grundbesetzung N0
rng(132456);
G = rand(mx,my,4) <= N0;

% Konzentrationserhöhung in einem Rechteck
Gind = false(mx,my,4);
Gind( 1+0.2*end:0.4*end , 1+0.2*end:0.4*end , : ) = true;
G(Gind) = rand(nnz(Gind),1) <= N1;

p.anz = nnz(G);

end

% ------------------------------------------------------------------------