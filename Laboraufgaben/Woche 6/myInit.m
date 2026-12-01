function [G,p] = myInit(siz,p)
% myInit Erzeugt bewegliche Teilchen und einen Keim in der Gittermitte.

arguments
    siz (1,2) double {mustBeReal,mustBeInteger,mustBePositive} = [200 200]
    p.N (1,1) double {mustBeReal,mustBeInRange(p.N,0,1)} = 0.02
    p.keim (1,1) string {mustBeMember(p.keim,["einzel","linie","block","offener-ring","geschlossener-ring","htw-logo"])} = "einzel"
    p.nachbarn (1,1) double {mustBeMember(p.nachbarn,[4 8])} = 8
    p.dt (1,1) double {mustBeReal,mustBeInteger,mustBePositive} = 5
    p.tend (1,1) double {mustBeReal,mustBeInteger,mustBePositive} = 1000
end

aggregat = false(siz);
mitte = ceil(siz/2);
zeile = mitte(1);
spalte = mitte(2);
switch p.keim
    case "einzel"
        aggregat(zeile,spalte) = true;
    case "linie"
        assert(siz(2) >= 9,'Die Linie braucht mindestens neun Spalten.');
        aggregat(zeile,spalte+(-4:4)) = true;
    case "block"
        assert(all(siz >= 3),'Der Block braucht mindestens ein 3 × 3 großes Gitter.');
        aggregat(zeile+(-1:1),spalte+(-1:1)) = true;
    case {"offener-ring","geschlossener-ring"}
        assert(all(siz >= 31),'Der Ring braucht mindestens ein 31 × 31 großes Gitter.');
        [x,y] = meshgrid(-15:15);
        radius = hypot(x,y);
        ring = radius >= 12 & radius <= 14;
        if p.keim == "offener-ring"
            ring(x > 0 & abs(y) <= 4) = false;
        end
        aggregat(zeile+(-15:15),spalte+(-15:15)) = ring;
    case "htw-logo"
        % Blockraster der HTW-Silhouette aus der Abbildung im Aufgabenblatt.
        raster = ['100001000000000'; ...
                  '011001100101010'; ...
                  '101001000101010'; ...
                  '101001100111101'] == '1';
        logo = repelem(raster,4,4);
        assert(all(siz >= size(logo)), ...
            'Das HTW-Logo braucht mindestens 16 Zeilen und 60 Spalten.');
        start = floor((siz-size(logo))/2)+1;
        aggregat(start(1)+(0:size(logo,1)-1),start(2)+(0:size(logo,2)-1)) = logo;
end

% p.N ist die Belegungswahrscheinlichkeit je Richtungskanal.
beweglich = (rand([siz 4]) < p.N) & ~aggregat;
G = cat(3,beweglich,aggregat);
end
