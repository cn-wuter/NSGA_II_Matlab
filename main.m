function main(problem_name,m)
    %% usage: main('problem_name',m)
    %% NSGA-II的总测试流程
    % Input
    %   -problem_name    %问题名
    %   -m               %维度
    % Output
    %   -save .mat文件

    % clc
    % clear
    % close all

    MaxLoop = 20;
    nPop = 150;
    MaxIt = 10000;
    % m = 3;%维度
    % problem_name = 'DTLZ4';

    for loop = 1:MaxLoop
        Result(loop) = nsga2_loop(loop,problem_name,m,nPop,MaxIt);
    end
    
    % 我的电脑保存在D，服务器保存在
    if exist('D:\Graduation_Requirements\1Code\Matlab-Result','dir')
        path = ['D:\Graduation_Requirements\1Code\Matlab-Result\NSGA2_',problem_name,'_M',num2str(m),'_nPop',num2str(nPop),'_MaxIt',num2str(MaxIt),'MaxLoop',num2str(MaxLoop),'_LoopAll','.mat'];
    else
        path = ['D:\4QP\G_R\1Code\Matlab-Result\NSGA2_',problem_name,'_M',num2str(m),'_nPop',num2str(nPop),'_MaxIt',num2str(MaxIt),'_MaxLoop',num2str(MaxLoop),'_LoopAll','.mat'];
    end
    
    try
        save(path,'Result');
        disp(['保存成功_',problem_name,'的',num2str(MaxLoop),'次测试结果，路径为',path]);
    catch
        disp(['保存失败',problem_name,'的',num2str(MaxLoop),'次测试未保存']);
    end

end