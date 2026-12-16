function G = myUpdate(G,p,dt)

n1 = size(G,1);
n2 = size(G,2);

for t = 1:dt

    anz = nnz(G);

    % Kollision

    ind = ( G(:,:,1) & ~G(:,:,2) & G(:,:,3) & ~G(:,:,4) ) | ...
        ( ~G(:,:,1) & G(:,:,2) & ~G(:,:,3) & G(:,:,4) );

    ind = find(ind);
    for i1 = 0:3
        G(ind + i1*n1*n2) = ~G(ind + i1*n1*n2);
    end

    % Versetzung

    G(:,:,1) = circshift(G(:,:,1),+1,1);
    G(:,:,2) = circshift(G(:,:,2),+1,2);
    G(:,:,3) = circshift(G(:,:,3),-1,1);
    G(:,:,4) = circshift(G(:,:,4),-1,2);

    % Randbedingung: Bounce Back, d.h. Über den Rand zurückversetzen

    if ~p.periodic
        R1 = G(1,:,1);
        R2 = G(:,1,2);
        R3 = G(end,:,3);
        R4 = G(:,end,4);

        G(1,:,1) = false;
        G(:,1,2) = false;
        G(end,:,3) = false;
        G(:,end,4) = false;

        G(end,:,3) = R1;
        G(:,end,4) = R2;
        G(1,:,1) = R3;
        G(:,1,2) = R4;
    end

    % Test auf verlorene Partikel

    if anz ~= nnz(G)
        error('particles lost');
    end

end

end