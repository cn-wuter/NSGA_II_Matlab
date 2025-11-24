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

function PlotCosts(pop)

    if isstruct(pop)
        Costs = [pop.Cost];
    else
        Costs = pop;
    end
    
    if size(Costs,1) == 2
        plot(Costs(1, :), Costs(2, :), 'r*', 'MarkerSize', 8);
        xlabel('1^{st} Objective');
        ylabel('2^{nd} Objective');
    elseif size(Costs,1) == 3
        plot3(Costs(1, :), Costs(2, :), Costs(3, :), 'r*', 'MarkerSize', 8);
        % xlabel('1^{st} Objective');
        % ylabel('2^{nd} Objective');
        % zlabel('3^{th} Objective');
        xlabel('x');
        ylabel('y');
        zlabel('z');
        view(3);
    end
    title('Elite Archive');
    grid on;

end