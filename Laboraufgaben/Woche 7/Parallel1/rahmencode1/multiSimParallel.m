function multiSimParallel()

obj = gcp('nocreate');
if isempty(obj)
    parpool('Processes');
end

n = 1e3;
res = zeros(1,n); 

timeVal = tic;
parfor i1 = 1:n
    res(i1) = oneSimulation();
end
dT = toc(timeVal);

fprintf('Stichprobe: E(X) = %8.3g,  n = %8.3g \n' , mean(res) , n );
fprintf('Zeitbedarf: dT/n = %8.3g, dT = %8.3g \n' , dT/n , dT );
clf; histogram(res);

end