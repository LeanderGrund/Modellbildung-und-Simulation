function G_local = spmd_nonperiodic_update(G_local,p,dt,overlap)
% interchange data with neighbours and update local grid
% !must be called inside spmd block!

cpu = spmdIndex;
numcpu = spmdSize;

% communication
if cpu == 1
    G_right_inner = G_local(:,end-2*overlap+1:end-overlap,:);
    G_right_outer = spmdSendReceive(cpu+1,cpu+1,G_right_inner);
    G_local(:,end-overlap+1:end,:) = G_right_outer;
elseif cpu == numcpu
    G_left_inner = G_local(:,overlap+1:2*overlap,:);
    G_left_outer = spmdSendReceive(cpu-1,cpu-1,G_left_inner);
    G_local(:,1:overlap,:) = G_left_outer;
else
    G_left_inner = G_local(:,overlap+1:2*overlap,:);
    G_right_inner = G_local(:,end-2*overlap+1:end-overlap,:);
    if mod(cpu,2) == 0
        G_left_outer = spmdSendReceive(cpu-1,cpu-1,G_left_inner);
        G_right_outer = spmdSendReceive(cpu+1,cpu+1,G_right_inner);
    else
        G_right_outer = spmdSendReceive(cpu+1,cpu+1,G_right_inner);
        G_left_outer = spmdSendReceive(cpu-1,cpu-1,G_left_inner);
    end
    G_local(:,1:overlap,:) = G_left_outer;
    G_local(:,end-overlap+1:end,:) = G_right_outer;
end

% calculation
G_local = myUpdate(G_local,p,dt);

end

% ------------------------------------------------------------------------