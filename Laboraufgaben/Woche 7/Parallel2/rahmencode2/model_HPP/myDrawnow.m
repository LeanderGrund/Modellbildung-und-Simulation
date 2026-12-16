function h = myDrawnow(G,p,t,h)

switch p.plot
    
    case 1

        if nargout ~= 0
            % initiate figure
            clf;
            colormap( gray(5) ); % background black
            colormap( flipud(gray(5)) ); % background white
            s = sum(G,3);
            h = imagesc(s,[0,4]);
            axis equal; axis off;
            % colorbar;
        else
            % update handles
            s = sum(G,3);
            h.CData = s;
        end

    otherwise

        h = [];
        return

end

title( ['grid at timestep = ' num2str(t) ] );
drawnow;

end

% ------------------------------------------------------------------------