function launchVolley( app )

% Extract parameters from app properties
p.mu = app.mu;  % normalized gravitational constant
p.ns = app.ns;  % number spaceships (2)
p.ps = app.ps;  % x-y position of spaceships
p.Rs = app.Rs;  % radius of circle encompassing ship
p.nb = app.nb;  % number gravitational bodies
p.pb = app.pb;  % x-y position of bodies
p.Rb = app.Rb;  % radius of bodies

% Integrate equations of motion until event occurs
tspan = [0, app.Tmax];  % maximum time span of integration
s0 = [app.p0; app.v0];  % initial state
opts = odeset( Events=@(t,s) astro.collisionEvent(t,s,p), ...
    RelTol=2.5e-14, AbsTol=2.5e-16 );
[time,traj,~,~,app.iEvent] = ode113( ...
    @(t,s) astro.gravityField(t,s,p), tspan, s0, opts );

% Remove points outside axes limits if trajectory does not return inside
xa = app.UIAxes.XLim([2,1,1,2]);
ya = app.UIAxes.YLim([2,2,1,1]);
in = inpolygon( traj(:,1), traj(:,2), xa, ya );
npts = size( traj, 1 );
npts = min( find(in,1,"last")+1, npts ); % find last point still inside
x = traj(1:npts,1);
y = traj(1:npts,2);

% Only keep two (app.ns) most recent comets, delete oldest
h = findobj( app.UIAxes.Children, Tag="tail" );
if (numel(h) >= app.ns)
    delete( h(end) )
    h = findobj( app.UIAxes.Children, Tag="body" );
    delete( h(end) )
    h = findobj( app.UIAxes.Children, Tag="head" );
    delete( h(end) )
end
delete( app.hQuiver )

% Create line objects for comet head, body, and tail
shipColor = app.cs(app.ship,:);
tailColor = [0.5,0.5,0.5];
hTail = animatedline( app.UIAxes, Color=tailColor, Tag="tail" );
hBody = animatedline( app.UIAxes, Color=shipColor, Tag="body", ...
    LineWidth=2, MaximumNumPoints=max( 2, round(npts/10) ) );
hHead = line( app.UIAxes, x(1), x(2), Color=shipColor, Tag="head", ...
    LineStyle="none", Marker="o", MarkerSize=8, ...
    MarkerFaceColor=shipColor, MarkerEdgeColor=tailColor );

% For faster animation, limit number of plotting frames (fmax)
if app.IsOnline
    % Small, fixed limit to avoid graphics timeout in MATLAB Online
    fmax = 16;
    tau = 0.05; % seconds, pause time to slow down animation
else
    % Limit to max of ~200 frames per orbital period (Tmax ~ 2 periods)
    % (very unlikely but ensure at least 2 frames)
    fmax = max( 2, 200*time(npts)/(app.Tmax/2) );
    tau = 0; % no pause
end
fpts = max( 1, round((npts-1)/(fmax-1)) ); % points plotted per frame

% Plot new comet trajectory (animation speed is based on the number of points,
% which ironically makes it slower during the faster portions of the trajectory)
for k = 1:fpts:(npts-fpts+1)
    idx = k:(k+fpts-1);
    addpoints( hTail, x(idx), y(idx) );
    addpoints( hBody, x(idx), y(idx) );
    set( hHead, XData=x(idx(end)), YData=y(idx(end)) );
    drawnow
    pause( tau )
end

% Remove trailing body points and ensure last point is plotted
hBody.MaximumNumPoints = 1;
if (npts > idx(end))
    idx = (idx(end)+1):npts;
    addpoints( hTail, x(idx), y(idx) );
    addpoints( hBody, x(npts), y(npts) );
    set( hHead, XData=x(npts), YData=y(npts) );
end
drawnow

end % function

% Copyright 2022-2026 The MathWorks, Inc.