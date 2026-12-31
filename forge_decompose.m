function pct = forge_decompose(M)
% Returns [ISO CLVD DC] in percent (Vavrycuk's decomposition).
m = sort(eig((M + M') / 2), 'descend');
I = mean(m);
C = 2/3 * (m(1) + m(3) - 2 * m(2));
S = 0.5 * (m(1) - m(3) - abs(m(1) + m(3) - 2 * m(2)));
pct = 100 * [I C S] / (abs(I) + abs(C) + S);
end
