function k = forge_round_even(x)
% Rounds halves to the nearest EVEN number (2.5 -> 2), like Python.
% MATLAB's round() sends 2.5 to 3, which changes the b-value noticeably.
k = round(x);
tie = abs(x - fix(x)) == 0.5;
k(tie) = 2 * round(x(tie) / 2);
end
