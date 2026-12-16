function G_local = spmd_nonperiodic_rem_space(G_local,overlap)
% remove extra space for overlap
% !must be called inside spmd block!

cpu = spmdIndex;
numcpu = spmdSize;

% remove extra space
if cpu == 1
    G_local = G_local(:,1:end-overlap,:);
elseif cpu == numcpu
    G_local = G_local(:,overlap+1:end,:);
else
    G_local = G_local(:,overlap+1:end-overlap,:);
end

end

% ------------------------------------------------------------------------