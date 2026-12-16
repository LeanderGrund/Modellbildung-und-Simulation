function multiSimThread()

fprintf('single thread\n');
maxNumCompThreads(1);
multiSimSerial();

fprintf('multi thread\n');
maxNumCompThreads('automatic');
multiSimSerial();

end