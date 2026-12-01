function demo(keim)
% demo Zeigt die Anlagerung beweglicher Teilchen an einen Keim in der Gittermitte.

if nargin < 1
    keim = "einzel";
end
[G,p] = myInit([200 200],N=0.02,keim=keim,dt=5,tend=1000);
startkeim = G(:,:,5);

t = 0;
h = myDrawnow(G,p,t,[],startkeim);
while t < p.tend && isgraphics(h)
    tnew = min(p.tend,t+p.dt);
    G = myUpdate(G,p,tnew-t);
    t = tnew;
    h = myDrawnow(G,p,t,h,startkeim);
end
end
