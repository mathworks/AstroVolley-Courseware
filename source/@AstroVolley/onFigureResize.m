function onFigureResize( app )

% Width and height relative to reference dimensions
currentSize = app.UIFigure.Position(3:4);
widthRatio  = currentSize(1) / app.RefSize(1);
heightRatio = currentSize(2) / app.RefSize(2);

% Compute font scaling
sizeRatio = min( widthRatio, heightRatio );
fontScale = max( 0.6, sizeRatio^0.4 );
fontScale = min( fontScale, 1.5 );

% Apply font scaling
fontSizes = cellfun( @(fsz) fontScale*fsz, app.FontSizes );
arrayfun( @(obj,fsz) set( obj, FontSize=fsz), app.FontComps, fontSizes );

end