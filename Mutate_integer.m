%
% Copyright (c) 2015, Mostapha Kalami Heris & Yarpiz (www.yarpiz.com)
% All rights reserved. Please read the "LICENSE" file for license terms.
%
% Project Code: YPEA120
% Project Title: Non-dominated Sorting Genetic Algorithm II (NSGA-II)
% Publisher: Yarpiz (www.yarpiz.com)
% 
% Developer: Mostapha Kalami Heris (Member of Yarpiz Team)
% 
% Cite as:
% Mostapha Kalami Heris, NSGA-II in MATLAB (URL: https://yarpiz.com/56/ypea120-nsga2), Yarpiz, 2015.
% 
% Contact Info: sm.kalami@gmail.com, info@yarpiz.com
%

function y = Mutate(CS, x)

    % nVar = numel(x);
    % 
    % nMu = ceil(mu*nVar);
    % 
    % j = randsample(nVar, nMu);
    
    y = x;
     
    flag = 1;
    while(flag ~= 0)
        flag = 0;
        rand_location = randi([1,4]);
        rand_value = randi([1,60]);
        y(rand_location) = rand_value;

        if(CS{rand_location}(rand_value).u >= 1)   
            flag = flag + 1;
        end
    end
    
end