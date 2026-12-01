function G = myUpdate(G,p,dt)
% myUpdate Bewegt Teilchen und lagert sie am Aggregat an.

a = G(:,:,1); b = G(:,:,2); c = G(:,:,3); d = G(:,:,4);
aggregat = G(:,:,5);
% Ohne Angabe gilt weiterhin die Achter-Nachbarschaft aus Aufgabe 1.
mitDiagonalen = ~isfield(p,'nachbarn') || p.nachbarn == 8;

for t = 1:dt
    % Bewegungsregel aus Woche 4: Rotation und periodisches Streaming.
    if mod(t-1,32) == 0
        z = randi([0 double(intmax('uint32'))],size(a),'uint32');
    end
    xi = bitget(z,mod(t-1,32)+1);
    [a2,b2,c2,d2] = collision(a,b,c,d,xi);
    [a,b,c,d] = streaming(a2,b2,c2,d2);

    % Neu: Anlagerung nach der Bewegung anhand der bisherigen Maske.
    hatTeilchen = a | b | c | d;
    hatAggregatnachbar = aggregatNachbarn(aggregat,mitDiagonalen);
    aggregat = aggregat | (hatTeilchen & hatAggregatnachbar);

    % In allen Aggregatzellen die beweglichen Teilchen entfernen.
    a = a & ~aggregat;
    b = b & ~aggregat;
    c = c & ~aggregat;
    d = d & ~aggregat;
end

G = cat(3,a,b,c,d,aggregat);
end

function nachbarn = aggregatNachbarn(aggregat,mitDiagonalen)
% Verschiebungen erfassen auch Nachbarn über den periodischen Rand.
nachbarn = circshift(aggregat,[-1  0]) | circshift(aggregat,[1  0]) | ...
           circshift(aggregat,[ 0 -1]) | circshift(aggregat,[0  1]);
if mitDiagonalen
    nachbarn = nachbarn | circshift(aggregat,[-1 -1]) | circshift(aggregat,[-1 1]) | ...
           circshift(aggregat,[ 1 -1]) | circshift(aggregat,[ 1 1]);
end
end

function [a2,b2,c2,d2] = collision(a,b,c,d,xi)

noxi = ~xi;
a2 = xi & b | noxi & c;
b2 = xi & d | noxi & a;
c2 = xi & a | noxi & d;
d2 = xi & c | noxi & b;

end

% ------------------------------------------------------------------------

function [a,b,c,d] = streaming(a,b,c,d)

shift = 1;
a = circshift(a,[-shift  0  0]);
b = circshift(b,[ 0 -shift  0]);
c = circshift(c,[ 0 +shift  0]);
d = circshift(d,[+shift  0  0]);

end
