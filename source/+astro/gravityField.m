function dsdt = gravityField(~,s,p)

%GRAVITYFIELD  Differential equations of motion for an N-Body gravity field.
%   For simplicity (and fun), ignore body interactions (bodies assumed fixed).
%
%   dsdt = GRAVITYFIELD(~,s,p)
%
%   State Vector (s) and Derivative (ds/dt)
%     s(1:2)    = [px; py] position
%     s(3:4)    = [vx; vy] velocity
%     dsdt(1:2) = [vx; vy] velocity = s(3:4)
%     dsdt(3:4) = [ax; ay] acceleration due to gravity
%
%   Parameters (p)
%     p.mu = normalized gravitational constant (for use with Rb^3 instead of mass)
%     p.Rb = 1xN array of radius values of N bodies (N = p.nb)
%     p.pb = 2xN array of [x; y] positions of N bodies (N = p.nb)
%
%   See also COLLISIONEVENT

% Compute position vectors and distances from each body
pvec = s(1:2) - p.pb; % 2xN position vectors from each body to projectile
rho2 = pvec(1,:).^2 + pvec(2,:).^2; % 1xN squared distances from each body
rho3 = rho2 .* sqrt( rho2 );        % 1xN cubed distances from each body

% Compute total acceleration due to gravity (sum from each body)
GM = p.mu*(p.Rb).^3; % 1xN gravity constants * body masses (based on body size)
gsum = -pvec*(GM./rho3).'; % 2x1 total acceleration vector due to gravity

% Construct state derivative vector
% Note, gsum := sum( -(GM.*pvec)./rho3, 2 ), via matrix multiplication
dsdt = [s(3:4); gsum];

end

% Copyright 2022 The MathWorks, Inc.