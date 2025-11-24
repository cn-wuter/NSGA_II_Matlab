
function y = Mutate(x, mu, sigma,lb,ub)

    nVar = numel(x);
    
    nMu = ceil(mu*nVar);

    j = randsample(nVar, nMu);%randsample无放回抽取
    
    y = x;
    
    y(j) = x(j)+sigma(1)*randn(size(j))';%randn标准正态分布
    
    if size(ub,2) > 1
        y(j) = min(y(j),ub(j));
        y(j) = max(y(j),lb(j));
    elseif size(ub,2) == 1
        y(j) = min(y(j),ub);
        y(j) = max(y(j),lb);
    end
    
end