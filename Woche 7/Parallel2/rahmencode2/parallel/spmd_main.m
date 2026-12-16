function [G,cps] = spmd_main(G,p,numcpu,dt)
% one cpu: dt = plot intervall
% multicore: dt = communication intervall, plot only at the end
% cps: computed cells per second

range = 1; % range of the local update rule
overlap = dt + range - 1;
tend = p.tend;

h = myDrawnow(G,p,0); % first plot

fprintf('\n+ Start %s, %.4g mio cells\n', mfilename , numel(G)/1e6 );

if numcpu == 1 % single core ---------------------------------------------

    timeVal = tic;
    t = 0;
    while t < tend
        tnew = min( tend , t + dt ); 
        G = myUpdate(G,p,tnew-t); % update rule
        t = tnew;
        myDrawnow(G,p,tnew,h); % update plot
    end    
    dT = toc(timeVal); % runtime    

else % multi core --------------------------------------------------------

    if isstruct(p) && isfield(p,'periodic') && ~p.periodic
        % non periodic
        spmd_add_space = @ spmd_nonperiodic_add_space;
        spmd_rem_space = @ spmd_nonperiodic_rem_space;
        spmd_update = @ spmd_nonperiodic_update;
    else
        % periodic
        spmd_add_space = @ spmd_periodic_add_space;
        spmd_rem_space = @ spmd_periodic_rem_space;
        spmd_update = @ spmd_periodic_update;
    end

    % setup cpu pool
    obj = gcp('nocreate');
    if isempty(obj)
        c = parcluster; c.NumWorkers = numcpu; c.parpool(numcpu);
    elseif obj.NumWorkers ~= numcpu
        delete(obj);
        c = parcluster; c.NumWorkers = numcpu; c.parpool(numcpu);
    end
    
    % split grid data
    [nx,ny,nc] = size(G);
    nodes = zeros(1,numcpu); % number of cells in one direction per cpu
    for i2 = 1:numcpu
        nodes(i2) = round( (ny - sum(nodes))/(numcpu - i2 + 1) );
    end
    G = mat2cell(G,nx,nodes,nc); % split G, G{i} hold i-th grid data    
    
    spmd % each worker: copy local data to each worker
        G_local = G{spmdIndex};
    end

    spmd % each worker: add extra space to local grid        
        G_local = spmd_add_space(G_local,overlap);
    end

    % parallel computing
    timeVal = tic;
    t = 0;
    spmd % each worker: interchange data and update rule
        while t < tend
            tnew = min( tend , t + dt );
            G_local = spmd_update(G_local,p,tnew-t,overlap); % update rule
            t = tnew;
        end
    end
    dT = toc(timeVal); % runtime

    spmd % each worker: remove extra space
        G_local = spmd_rem_space(G_local,overlap);
    end

    % gather data from workers
    G = ([G_local{:}]);

end % end multi core -----------------------------------------------------

myDrawnow(G,p,tend,h); % last plot

cps = numel(G)*tend/dT; % cells per second
fprintf('+ End, time = %.4g, %.4g mio cells / s\n\n', dT , cps/1e6 );

end

% ------------------------------------------------------------------------