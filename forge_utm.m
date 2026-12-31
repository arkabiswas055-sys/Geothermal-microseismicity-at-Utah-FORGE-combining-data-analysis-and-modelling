function [E, N] = forge_utm(lat, lon)
% WGS84 latitude/longitude to UTM zone 12N (metres).
a = 6378137; f = 1 / 298.257223563; e2 = f * (2 - f); ep = e2 / (1 - e2); k0 = 0.9996;
p = lat * pi / 180;  l = (lon + 111) * pi / 180;
V = a ./ sqrt(1 - e2 * sin(p).^2);  T = tan(p).^2;  C = ep * cos(p).^2;  A = cos(p) .* l;
M = a * ((1 - e2/4 - 3*e2^2/64 - 5*e2^3/256) * p - (3*e2/8 + 3*e2^2/32 + 45*e2^3/1024) * sin(2*p) ...
    + (15*e2^2/256 + 45*e2^3/1024) * sin(4*p) - (35*e2^3/3072) * sin(6*p));
E = 500000 + k0 * V .* (A + (1 - T + C) .* A.^3 / 6 + (5 - 18*T + T.^2 + 72*C - 58*ep) .* A.^5 / 120);
N = k0 * (M + V .* tan(p) .* (A.^2/2 + (5 - T + 9*C + 4*C.^2) .* A.^4/24 ...
    + (61 - 58*T + T.^2 + 600*C - 330*ep) .* A.^6/720));
end
