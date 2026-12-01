function h = myDrawnow(G,~,t,h,startkeim)
% myDrawnow Zeigt leere, beweglich belegte und aggregierte Zellen.

bild = double(any(G(:,:,1:4),3));
bild(G(:,:,5)) = 2;
if nargin >= 5
    bild(startkeim) = 3;
end

if isempty(h)
    f = figure('Name','Aggregation – Woche 6','NumberTitle','off');
    ax = axes('Parent',f);
    h = imagesc(ax,bild,[0 3]);
    axis(ax,'image');
    axis(ax,'off');
    colormap(ax,[1 1 1; 0.88 0.45 0.12; 0.22 0.56 0.83; 0.06 0.14 0.29]);
else
    ax = h.Parent;
    h.CData = bild;
end

title(ax,sprintf('Schritt %d: beweglich (orange), Zuwachs (blau), Keim (dunkelblau)',t));
drawnow;
end
