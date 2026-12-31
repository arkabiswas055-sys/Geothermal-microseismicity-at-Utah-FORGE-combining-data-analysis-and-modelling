function A = forge_amps(M, src, rec, e)
% Far-field P and S amplitudes at many receivers at once.
% src is 1x3, rec is n x 3 (north east down, metres).
% Geophones (e = []): A is n x 6 = [P north/east/down, S north/east/down].
% Fibre (e = n x 3 cable direction): A is n x 2 = [P strain, S strain].
k = forge_const();
dx = rec - src;
r = sqrt(sum(dx.^2, 2));
g = dx ./ r;                                   % unit vector source -> receiver
Mg = g * M;
gMg = sum(g .* Mg, 2);
P = (g .* gMg) ./ (4 * pi * k.rho * k.alpha^3 * r);
S = (Mg - g .* gMg) ./ (4 * pi * k.rho * k.beta^3 * r);
if isempty(e)
    A = [P S];
else
    eg = sum(e .* g, 2);
    A = [eg .* sum(e .* P, 2) / k.alpha, eg .* sum(e .* S, 2) / k.beta];
end
end
