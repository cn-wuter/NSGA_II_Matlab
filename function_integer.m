function result =function_integer(x,nVar) 
%读取数据表
load("data_CS.mat");
%分别计算cost\time\u
for i = 1:nVar
    cost(i) = CS{i}(x(i)).Cost;
    time(i) = CS{i}(x(i)).Time;
    u(i) = CS{i}(x(i)).u;
end
result(1) = sum(cost);
result(2) = sum(time);
result(3) = 1 - mean(u);
end