%生成真实Pareto前沿
function GenerateTPFPlotCosts(m,N,F)

    TPF_Costs = TPF(m,N,F)';
    
    %hold on;
    
    if size(TPF_Costs,1) == 2
        plot(TPF_Costs(1, :), TPF_Costs(2, :), 'bo', 'MarkerSize', 3,'MarkerFaceColor','b');
        xlabel('1^{st} Objective');
        ylabel('2^{nd} Objective');
    elseif size(TPF_Costs,1) == 3
        plot3(TPF_Costs(1, :), TPF_Costs(2, :), TPF_Costs(3, :), 'bo', 'MarkerSize', 3,'MarkerFaceColor','b');
        xlabel('1^{st} Objective');
        ylabel('2^{nd} Objective');
        zlabel('3^{th} Objective');
    end
    title('Non-dominated Solutions (F_{1})');
    grid on;
end