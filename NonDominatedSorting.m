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

function [pop, F] = NonDominatedSorting(pop,method)
% Input
%   pop     - struct
%   method  - 1,2(1代表老方法，2代表新方法)
    if nargin < 2
        method = 2;
    end

    if method == 1
        [pop, F] = old(pop);
    else
        nSort = numel(pop);
        [pop, F] = new(pop,nSort);%田野，nSort表示要排序的个数，大部分情况下默认为种群个数
    end

%% 老方法
function [pop, F] = old(pop)
    nPop = numel(pop);

    % 初始化Sp和np
    for i = 1:nPop
        pop(i).DominationSet = [];
        pop(i).DominatedCount = 0;
    end

    %先遍历，找到前沿，即第一层F{1}
    F{1} = [];

    for i = 1:nPop
        for j = i+1:nPop
            p = pop(i);
            q = pop(j);

            if Dominates(p, q)
                p.DominationSet = [p.DominationSet j];
                q.DominatedCount = q.DominatedCount+1;
            end

            if Dominates(q.Cost, p.Cost)
                q.DominationSet = [q.DominationSet i];
                p.DominatedCount = p.DominatedCount+1;
            end

            pop(i) = p;
            pop(j) = q;
        end

        if pop(i).DominatedCount == 0
            F{1} = [F{1} i];
            pop(i).Rank = 1;
        end
    end

    % 依次确定其他个体的层数
    k = 1;

    while true

        % Q暂时存储下一层的个体
        Q = [];

        % 以第一层为例，遍历第一层每个个体，然后遍历它所支配的个体，将这些被支配的个体的np-1
        for i = F{k}
            p = pop(i);

            for j = p.DominationSet
                q = pop(j);

                q.DominatedCount = q.DominatedCount-1;

                % 如果执行完np-1后，np变成0了，说明此时除了第一层没有可以支配它的，也就是这个个体在第二层
                if q.DominatedCount == 0
                    Q = [Q j]; %#ok
                    q.Rank = k+1;
                end

                pop(j) = q;
            end
        end

        if isempty(Q)
            break;
        end

        F{k+1} = Q; %把Q中暂存的个体放入下一层F

        k = k+1;

    end
end
%% 新方法
function [pop, F] = new(pop,nSort)
    PopObj = [pop.Cost]';
    [PopObj,~,Loc] = unique(PopObj,'rows');%排序;Loc 记录原始 PopObj 中排序前的位置
    Table   = hist(Loc,1:max(Loc));%统计 Loc 向量中各个索引值出现的次数，并存储在 Table 向量中
    [N,M]   = size(PopObj);%种群的规模，N行-个体个数，M列-目标函数维数
    FrontNo = inf(1,N);
    MaxFNo  = 0;
    while sum(Table(FrontNo<inf)) < min(nSort,length(Loc))
        MaxFNo = MaxFNo + 1;
        for i = 1 : N
            if FrontNo(i) == inf
                Dominated = false;%先默认第i个是不被前面的值支配的
                for j = i-1 : -1 : 1%每个解都与它前面的解进行比较，这是小技巧，倒序比较。因为这个解更有机会落到相邻的解的支配域中
                    if FrontNo(j) == MaxFNo%只有要对比的解在当前层，才会进行对比
                        m = 2;
                        while m <= M && PopObj(i,m) >= PopObj(j,m)
                            m = m + 1;
                        end
                        Dominated = m > M;%上面的意思是，当前面的解所有维度都小于i的值时，i就是被支配的，不能去当前层
                        if Dominated || M == 2
                            break;
                        end
                    end
                end
                if ~Dominated%不是被支配，就可以去当前层
                    FrontNo(i) = MaxFNo;
                end
            end
        end
    end
    FrontNo = FrontNo(:,Loc);
    FrontNoCell = num2cell(FrontNo);% 将 FrontNo 转换为单元数组并暂存  
    [pop.Rank] = deal(FrontNoCell{:}); % 通过 deal 函数批量赋值.这两行实现的就是功能pop(k).Rank = FrontNo(k); 
    
    %返回F值
    for i = 1:max(FrontNo)
       F{i} = []; 
    end
    for j = 1:numel(pop)
        F{pop(j).Rank} = [F{pop(j).Rank} j];
    end
end

end