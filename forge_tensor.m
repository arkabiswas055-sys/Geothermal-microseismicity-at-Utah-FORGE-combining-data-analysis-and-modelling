function M = forge_tensor(strike, dip, rake, psi, Mw)
% Moment tensor in (north, east, down) coordinates. Angles in degrees.
% psi = 0 is pure sliding (double couple); psi = 90 is pure opening (tensile).
k = forge_const();
f = strike * pi / 180;  del = dip * pi / 180;
th = rake * pi / 180;   ps = psi * pi / 180;
n = [-sin(del) * sin(f); sin(del) * cos(f); -cos(del)];          % crack normal
u = [cos(th) * cos(f) + cos(del) * sin(th) * sin(f); ...
     cos(th) * sin(f) - cos(del) * sin(th) * cos(f); ...
     -sin(th) * sin(del)];                                       % slip direction
d = cos(ps) * u + sin(ps) * n;
M = k.lambda * (d' * n) * eye(3) + k.mu * (d * n' + n * d');
M = M * 10^(1.5 * Mw + 9.1) / sqrt(sum(M(:).^2) / 2);           % scale to Mw
end
