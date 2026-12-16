function G_local = spmd_nonperiodic_add_space(G_local,overlap)
% add extra space for overlap
% !must be called inside spmd block!

cpu = spmdIndex;
numcpu = spmdSize;
[nx,~,nc] = size(G_local);

% setup: extra overlapping nodes
if cpu == 1 % most left cpu
    G_local = [ G_local , zeros(nx,overlap,nc) ]; 
elseif cpu == numcpu % most right cpu
    G_local = [ zeros(nx,overlap,nc) , G_local ];
else % cpu in between
    G_local = [ zeros(nx,overlap,nc) , G_local , zeros(nx,overlap,nc) ];
end

end

% ------------------------------------------------------------------------