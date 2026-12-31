function G = forge_G(model, use, src)
% Matrix G in d = G*m for the sensor groups listed in "use", e.g. {'78B','fib'}.
% Each row is divided by the noise level of its group.
G = [];
for u = 1:numel(use)
    s = model.sensor(strcmp({model.sensor.name}, use{u}));
    block = [];
    for j = 1:6
        A = forge_amps(model.E{j}, src, s.rec, s.e);
        block(:, j) = A(:) / s.sigma;
    end
    G = [G; block];
end
end
