function main()

diary('logfile.txt');

% dummy model ------------------------------------------------------------

addpath('parallel','model_Dummy');

siz = [100 1000 4];
[G,p] = myInit(siz);
dt = 5;

% run multithread
maxNumCompThreads('automatic');
numcpu = 1;
spmd_main(G,p,numcpu,dt);

% run multicore (spmd, parallel toolbox)
numcpu = maxNumCompThreads;
spmd_main(G,p,numcpu,dt);

rmpath('parallel','model_Dummy');

% HPP model --------------------------------------------------------------

addpath('parallel','model_HPP');

scale = 600; % <-- 600 => 10 s total time
siz = [scale scale];
[G,p] = myInit(siz);
dt = 5;

% run multithread
figure(1);
maxNumCompThreads('automatic');
numcpu = 1;
G1 = spmd_main(G,p,numcpu,dt);

% run multicore (spmd, parallel toolbox)
figure(2);
numcpu = maxNumCompThreads;
G2 = spmd_main(G,p,numcpu,dt);

if any(G1(:) ~= G2(:))
    error('solution not equal');
end

rmpath('parallel','model_HPP');

% ------------------------------------------------------------------------

diary('off');

end