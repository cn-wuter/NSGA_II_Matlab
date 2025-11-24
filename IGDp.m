function Score = IGDp(PopCosts,PF)
    %IGD+
    [Nr,M] = size(PF);
    [N,~]  = size(PopCosts);
    delta  = zeros(Nr,1);
    for i = 1 : Nr
        delta(i) = min(sqrt(sum(max(PopCosts - repmat(PF(i,:),N,1),zeros(N,M)).^2,2)));
    end
    Score = mean(delta);
end