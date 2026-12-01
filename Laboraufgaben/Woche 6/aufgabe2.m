function daten = aufgabe2(umfang)
% aufgabe2 Vergleicht Dichte, Nachbarschaft und Keimform aus Woche 6.
% aufgabe2("zusatz") berechnet nur die drei zusätzlichen Keimformen.

if nargin < 1
    umfang = "alle";
end
umfang = string(validatestring(umfang,["alle","zusatz"]));

ordner = fullfile(fileparts(mfilename('fullpath')),'ergebnisse');
if ~isfolder(ordner), mkdir(ordner); end
alterRng = rng;
restoreRng = onCleanup(@() rng(alterRng));
groesse = [200 200];
tEnde = 3000;
bildzeiten = [0 400 2000];
startSeeds = 101:105;
bewegungsSeeds = 201:205;

if umfang == "alle"
    namen = ["1 %","2 %","4 %","Vier Nachbarn","Linie","Block"];
    dichten = [.01 .02 .04 .02 .02 .02];
    nachbarn = [8 8 8 4 8 8];
    formen = ["einzel","einzel","einzel","einzel","linie","block"];
    [daten,laeufe] = berechneFaelle(groesse,tEnde,bildzeiten, ...
        startSeeds,bewegungsSeeds,namen,dichten,nachbarn,formen);
    writetable(daten,fullfile(ordner,'vergleich.csv'));
    save(fullfile(ordner,'laeufe.mat'),'daten','laeufe','namen','bildzeiten','tEnde');
    zeichneVergleiche(laeufe,namen,bildzeiten,ordner);
end

namen = ["Ring mit Lücke","Geschlossener Ring","HTW-Logo"];
formen = ["offener-ring","geschlossener-ring","htw-logo"];
bildzeiten = [0 1200];
[zusatz,laeufe] = berechneFaelle(groesse,tEnde,bildzeiten, ...
    startSeeds,bewegungsSeeds,namen,[.02 .02 .02],[8 8 8],formen);
writetable(zusatz,fullfile(ordner,'vergleich_zusatzkeime.csv'));
save(fullfile(ordner,'laeufe_zusatzkeime.mat'),'zusatz','laeufe','namen','bildzeiten','tEnde');
zeichneKeime(laeufe,namen,bildzeiten,'Zusatzkeime bei gleicher Teilchenbelegung', ...
    ordner,'2d_zusatzkeime.png');
if umfang == "alle"
    daten = [daten; zusatz];
else
    daten = zusatz;
end
fprintf('Ergebnisse: %s\n',ordner);
end

function [daten,laeufe] = berechneFaelle(groesse,tEnde,bildzeiten, ...
    startSeeds,bewegungsSeeds,namen,dichten,nachbarn,formen)
% Ein gemeinsamer freier Bereich hält die Teilchenstarts bei jeder Keimform gleich.
freihalten = false(groesse);
for form = unique(formen)
    keim = myInit(groesse,N=0,keim=form);
    freihalten = freihalten | keim(:,:,5);
end

daten = table;
for k = 1:numel(namen)
    for r = 1:numel(startSeeds)
        rng(startSeeds(r),'twister');
        [G,p] = myInit(groesse,N=dichten(k),keim=formen(k),nachbarn=nachbarn(k));
        G(:,:,1:4) = G(:,:,1:4) & ~freihalten;
        % Gleiche Zufallsbits je Ortszelle und Modellschritt in allen Paaren.
        rng(bewegungsSeeds(r),'twister');
        lauf = simuliere(G,p,tEnde,bildzeiten);
        laeufe(k,r) = lauf; %#ok<AGROW>
        fprintf('%s | Seed %d | Zellen %d → %d | beweglich am Ende %d\n', ...
            namen(k),startSeeds(r),lauf.aggregat(1),lauf.aggregat(end),lauf.beweglich(end));
        daten = [daten; table(namen(k),dichten(k),nachbarn(k),formen(k), ...
            startSeeds(r),bewegungsSeeds(r),lauf.beweglich(1),lauf.aggregat(end), ...
            lauf.beweglich(end),lauf.letzterZuwachs,lauf.erschoepft,lauf.randkontakt, ...
            'VariableNames',{'Fall','Dichte','Nachbarn','Keim','Startseed','Bewegungsseed', ...
            'StartBeweglich','AggregatEnde','BeweglichEnde','LetzterZuwachs', ...
            'KeineBeweglichenAb','Randkontakt'})]; %#ok<AGROW>
    end
end

end

function lauf = simuliere(G,p,tEnde,bildzeiten)
lauf.start = G;
lauf.bilder = cell(size(bildzeiten));
lauf.aggregat = zeros(tEnde+1,1);
lauf.beweglich = zeros(tEnde+1,1);
lauf.randkontakt = NaN;
lauf.erschoepft = NaN;

for t = 0:tEnde
    if t > 0 && isnan(lauf.erschoepft)
        G = myUpdate(G,p,1);
    end
    A = G(:,:,5);
    M = G(:,:,1:4);
    lauf.aggregat(t+1) = nnz(A);
    lauf.beweglich(t+1) = nnz(M);
    assert(~any(any(M,3) & A,'all'),'Bewegliches Teilchen im Aggregat.');
    if t > 0
        assert(all(A | ~alteMaske,'all'),'Das Aggregat ist geschrumpft.');
        entfernt = lauf.beweglich(t)-lauf.beweglich(t+1);
        assert(entfernt >= lauf.aggregat(t+1)-lauf.aggregat(t), ...
            'Mehr neue Aggregatzellen als entfernte Teilchen.');
    end
    alteMaske = A;
    if isnan(lauf.erschoepft) && lauf.beweglich(t+1)==0
        lauf.erschoepft = t;
    end
    if isnan(lauf.randkontakt) && (any(A([1 end],:),'all') || any(A(:,[1 end]),'all'))
        lauf.randkontakt = t;
    end
    idx = find(bildzeiten==t,1);
    if ~isempty(idx), lauf.bilder{idx} = G; end
end
lauf.letzterZuwachs = find(diff(lauf.aggregat)>0,1,'last');
if isempty(lauf.letzterZuwachs), lauf.letzterZuwachs = NaN; end
end

function zeichneVergleiche(L,namen,bildzeiten,ordner)
farben = lines(3);
f = neueFigur([1200 790]);
tl = tiledlayout(f,2,3,'TileSpacing','compact','Padding','compact');
fenster = bildFenster(L(1:3,1),2);
for j = 1:3
    zustand(nexttile(tl),L(j,1),2,bildzeiten(2),namen(j),fenster);
end
ax = nexttile(tl,[1 3]);
kurven(ax,L(1:3,:),namen(1:3),farben,'aggregat',false);
randlinie(ax,L(1:3,:));
ylabel(ax,'Aggregierte Zellen');
title(tl,'2a · Anfangsdichte je Richtungskanal');
exportiere(f,ordner,'2a_dichte.png');

f = neueFigur([1200 680]);
tl = tiledlayout(f,2,2,'TileSpacing','compact','Padding','compact');
for zeile = 1:2
    for spalte = 1:2
        k = spalte+1;
        ax = nexttile(tl);
        feld = 'aggregat';
        if zeile == 2, feld = 'beweglich'; end
        kurven(ax,L(k,:),namen(k),farben(spalte,:),feld,false);
        if zeile == 1
            ylabel(ax,'Aggregierte Zellen');
            title(ax,namen(k)+' Anfangsdichte');
            marke = L(k,1).letzterZuwachs;
            beschriftung = 'Letzter Zuwachs';
        else
            ylabel(ax,'Bewegliche Teilchen');
            marke = L(k,1).erschoepft;
            beschriftung = 'Keine beweglichen Teilchen';
        end
        y = L(k,1).(feld);
        plot(ax,0:numel(y)-1,y,':','Color',[.25 .25 .25], ...
            'DisplayName','Beispiellauf');
        if ~isnan(marke)
            xline(ax,marke,'--',beschriftung,'HandleVisibility','off', ...
                'LabelVerticalAlignment','middle','FontSize',9);
        end
        randlinie(ax,L(k,:));
        if zeile == 1
            legend(ax,'Location','southeast');
        else
            legend(ax,'Location','northeast');
        end
    end
end
title(tl,'2b · Wachstum und verbleibende bewegliche Teilchen');
exportiere(f,ordner,'2b_wachstum.png');

ind = [4 2];
labels = ["Vier Nachbarn","Acht Nachbarn"];
f = neueFigur([900 750]);
tl = tiledlayout(f,2,2,'TileSpacing','compact','Padding','compact');
fenster = bildFenster(L(ind,1),3);
for j = 1:2
    zustand(nexttile(tl),L(ind(j),1),3,bildzeiten(3),labels(j),fenster);
end
ax = nexttile(tl,[1 2]);
kurven(ax,L(ind,:),labels,farben(1:2,:),'aggregat',false);
randlinie(ax,L(ind,:));
ylabel(ax,'Aggregierte Zellen');
title(tl,'2c · Vier gegen acht Nachbarn');
exportiere(f,ordner,'2c_nachbarschaft.png');

zeichneKeime(L([2 5 6],:),["Einzelzelle","Linie","3 × 3-Block"], ...
    bildzeiten([1 3]),'2d · Keimgeometrie bei gleicher Teilchenbelegung', ...
    ordner,'2d_keime.png',[1 3]);
end

function zeichneKeime(L,labels,zeiten,titel,ordner,datei,bilder)
if nargin < 7
    bilder = 1:2;
end
f = neueFigur([1200 960]);
tl = tiledlayout(f,3,3,'TileSpacing','compact','Padding','compact');
fenster = bildFenster(L(:,1),bilder(end));
for j = 1:2
    for k = 1:3
        zustand(nexttile(tl),L(k,1),bilder(j),zeiten(j),labels(k),fenster);
    end
end
ax = nexttile(tl,[1 3]);
kurven(ax,L,labels,lines(3),'aggregat',true);
randlinie(ax,L);
ylabel(ax,'Neu aggregierte Zellen');
title(tl,titel);
exportiere(f,ordner,datei);
end

function f = neueFigur(siz)
f = figure('Visible','off','Color','white','Position',[50 50 siz]);
end

function exportiere(f,ordner,name)
exportgraphics(f,fullfile(ordner,name),'Resolution',150);
close(f);
end

function fenster = bildFenster(laeufe,bild)
% Gemeinsamer Ausschnitt, der alle Aggregate des Vergleichs einschließt.
sz = size(laeufe(1).start,[1 2]);
mitte = ceil(sz/2);
radius = 10;
for L = reshape(laeufe,1,[])
    [zeilen,spalten] = find(L.bilder{bild}(:,:,5));
    radius = max([radius; abs(zeilen-mitte(1)); abs(spalten-mitte(2))]);
end
r = radius+6.5;
fenster = [max(.5,mitte(2)-r) min(sz(2)+.5,mitte(2)+r) ...
           max(.5,mitte(1)-r) min(sz(1)+.5,mitte(1)+r)];
end

function zustand(ax,L,bild,zeit,name,fenster)
G = L.bilder{bild};
C = double(any(G(:,:,1:4),3));
C(G(:,:,5)) = 2;
C(L.start(:,:,5)) = 3;
imagesc(ax,C,[0 3]);
colormap(ax,[1 1 1; .97 .78 .59; .15 .48 .75; .06 .14 .29]);
axis(ax,'image');
axis(ax,fenster);
ax.XTick = []; ax.YTick = [];
title(ax,sprintf('%s · t = %d · %d Aggregatzellen',name,zeit,nnz(G(:,:,5))), ...
    'FontSize',10);
end

function kurven(ax,L,namen,farben,feld,zuwachs)
hold(ax,'on');
for j = 1:size(L,1)
    y = [L(j,:).(feld)];
    if zuwachs, y = y-y(1,:); end
    t = 0:size(y,1)-1;
    tief = min(y,[],2).';
    hoch = max(y,[],2).';
    fill(ax,[t fliplr(t)],[tief fliplr(hoch)],farben(j,:), ...
        'FaceAlpha',.16,'EdgeColor','none','HandleVisibility','off');
    plot(ax,t,median(y,2),'LineWidth',1.8,'Color',farben(j,:),'DisplayName',namen(j));
end
grid(ax,'on');
xlim(ax,[0 t(end)]);
xlabel(ax,'Zeitschritt');
legend(ax,'Location','northwest','AutoUpdate','on');
end

function randlinie(ax,L)
zeit = min([L.randkontakt],[],'omitnan');
if ~isnan(zeit)
    xline(ax,zeit,':k','Erster Gitterrand','HandleVisibility','off', ...
        'LabelHorizontalAlignment','right','FontSize',9);
end
end
