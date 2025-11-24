function result = nsga2_loop(loop,problem_name,m,nPop,MaxIt)
    %% main函数测试版，不生成图片，只记录数据
    %% NSGA-II循环测试文件说明
    %Input
    %   loop            -问题循环次数
    %   problem_name    -问题名，ZDT、DTLZ、WFG系列，具体名称在test_function.m中
    %   m               -维度，对于DTLZ和WFG系列可以设置维度
    %   nPop            -种群数量
    %   MaxIt           -种群最大循环次数
    %Output
    %   result
    %     -pop          -迭代后的最终种群
    %     -archive      -归档集（或F1层）
    %     -time         -求解时间
    %     -metric_xx    -评价指标
    %% 测试代码，在控制台输入nsga2_loop(1,'ZDT1',2,100,200)
    %% Get Problem And Boundary

    tic;
    
    NDSortMethod = 2;%1代表NSGAII老方法，2代表田野新方法

    [ ub,lb,nVar ] = generate_boundary1( problem_name,m );%Upper and Lower Bound of Decision Variables  %%%获取决策空间中变量上界、下界和维度

    %CostFunction = @(x) MOP4(x);      % Cost Function

    VarSize = [1 nVar];   % Size of Decision Variables Matrix

    VarMin = lb;          % Lower Bound of Variables
    VarMax = ub ;          % Upper Bound of Variables

    % Number of Objective Functions，多目标函数有几个目标值
    %随机生成一组自变量值，带入目标函数计算出结果。以前是不指定维度，通过这种方式得到维度，现在只做测试用，循环前测试一次函数能否正常得出结果
    nObj = numel(test_function(unifrnd(lb, ub, VarSize),nVar,m,problem_name)');


    %% NSGA-II Parameters

    % MaxIt = 10000;      % Maximum Number of Iterations
    % 
    % nPop = 150;        % Population Size

    pCrossover = 0.7;                         % Crossover Percentage
    nCrossover = 2*round(pCrossover*nPop/2);  % Number of Parnets (Offsprings)

    pMutation = 0.4;                          % Mutation Percentage
    nMutation = round(pMutation*nPop);        % Number of Mutants

    mu = 0.05;                    % Mutation Rate

    sigma = 0.1*(VarMax-VarMin);  % Mutation Step Size


    %% Initialization
    disp(['Staring Loop ',num2str(loop),' ...']);
    empty_individual.Position = [];
    empty_individual.Cost = [];
    empty_individual.Rank = [];             %等级
    empty_individual.DominationSet = [];    %Sp，当前个体所支配的个体集合
    empty_individual.DominatedCount = [];   %np，能够支配当前个体的个数
    empty_individual.CrowdingDistance = []; %拥挤距离


    pop = repmat(empty_individual, nPop, 1);%初始化解空间


    for i = 1:nPop

        pop(i).Position = unifrnd(VarMin, VarMax, VarSize);

        pop(i).Cost = test_function(pop(i).Position,nVar,m,problem_name)';

    end


    % Non-Dominated Sorting，非支配排序，目的是为了获取每个个体的Rank值
    [pop, F] = NonDominatedSorting(pop,NDSortMethod);

    % Calculate Crowding Distance，目的是为了Rank内排序
    pop = CalcCrowdingDistance(pop, F);

    % Sort Population
    [pop, F] = SortPopulation(pop);


    %% NSGA-II Main Loop

    for it = 1:MaxIt

        % Crossover
        popc = repmat(empty_individual, nCrossover/2, 2);
        for k = 1:nCrossover/2

            i1 = randi([1 nPop]);
            p1 = pop(i1);

            i2 = randi([1 nPop]);
            p2 = pop(i2);

            [popc(k, 1).Position, popc(k, 2).Position] = Crossover(p1.Position, p2.Position);

            popc(k, 1).Cost = test_function(popc(k, 1).Position,nVar,m,problem_name)';
            popc(k, 2).Cost = test_function(popc(k, 2).Position,nVar,m,problem_name)';

        end
        popc = popc(:);

        % Mutation
        popm = repmat(empty_individual, nMutation, 1);
        for k = 1:nMutation

            i = randi([1 nPop]);
            p = pop(i);

            popm(k).Position = Mutate(p.Position, mu, sigma,lb,ub);

            popm(k).Cost = test_function(popm(k).Position,nVar,m,problem_name)';

        end

        % Merge，这种表达方式相当于pop = [pop;popc;popm]
        pop = [pop
             popc
             popm]; %#ok

        % Non-Dominated Sorting
        [pop, F] = NonDominatedSorting(pop,NDSortMethod);

        % Calculate Crowding Distance
        pop = CalcCrowdingDistance(pop, F);

        % Sort Population
        pop = SortPopulation(pop);

        % Truncate
        pop = pop(1:nPop);

        % Non-Dominated Sorting
        [pop, F] = NonDominatedSorting(pop,NDSortMethod);

        % Calculate Crowding Distance
        pop = CalcCrowdingDistance(pop, F);

        % Sort Population
        [pop, F] = SortPopulation(pop);

        % Store F1
        F1 = pop(F{1});

        % Show Iteration Information
        disp([problem_name,'_M',num2str(m),'_Loop ',num2str(loop),'_Iter ' num2str(it) ': F1 = ' num2str(numel(F1))]);

        % Plot F1 Costs
%         fig = figure(1);
%         set(fig,'Name',['NSGA-II_',problem_name]);
%         pos = get(fig,'Position');
%         pos(3:4) = [400 300];
%         set(fig,'Position',pos);
%         GenerateTPFPlotCosts(m,nPop,problem_name);
%         hold on;
%         PlotCosts(F1);
%         hold off;
%         pause(0.001);

    end

    time = toc;
 %% Metrics
    true_PF=TPF(m,nPop,problem_name);
    gd = GD([F1.Cost].', true_PF);               %收敛性-世代距离
    spacing = Spacing([F1.Cost].', true_PF);     %多样性-Spacing
    dm = DM([F1.Cost].', true_PF);               %多样性-网格多样性
    pd = PD([pop.Cost].', true_PF);              %多样性-生物多样性
    igd = IGD([F1.Cost].', true_PF);             %综合-IGD
    igdp = IGDp([F1.Cost].', true_PF);           %综合-IGD+
    deltaP = DeltaP([F1.Cost].', true_PF);       %综合-Δp
    hv = HV([F1.Cost].', true_PF);               %综合-HV
    cpf = CPF([F1.Cost].', true_PF);             %综合-CPF,田野老师提出
%% Results
    result.metric_gd = gd;               
    result.metric_spacing = spacing;     
    result.metric_dm = dm;            
    result.metric_pd = pd;            
    result.metric_igd = igd;            
    result.metric_igdp = igdp;           
    result.metric_deltaP = deltaP;       
    result.metric_hv = hv;             
    result.metric_cpf = cpf;           
    result.pop = pop;
    result.archive = F1;
    result.time = time;
    if exist('D:\Graduation_Requirements\1Code\Matlab-Result','dir')
        path = ['D:\Graduation_Requirements\1Code\Matlab-Result\NSGA2_',problem_name,'_M',num2str(m),'_nPop',num2str(nPop),'_MaxIt',num2str(MaxIt),'_Loop',num2str(loop),'.mat'];
    else
        path = ['D:\4QP\G_R\1Code\Matlab-Result\NSGA2_',problem_name,'_M',num2str(m),'_nPop',num2str(nPop),'_MaxIt',num2str(MaxIt),'_Loop',num2str(loop),'.mat'];
    end
    %保存单次loop的数据
    try
        save(path,'result');
        disp(['第',num2str(loop),'次LOOP保存成功，路径为',path]);
    catch
        disp(['第',num2str(loop),'保存失败']);
    end
end
