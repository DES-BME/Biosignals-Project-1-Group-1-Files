function [stats,z] = expmax2(in)
% This is used in the script to resolve which parts of the signal are walking/running and which parts of
% the signal are noise. This is used for time-trial thresholding and is
% applicable for the frequency thresholding in analyze_frequency and analyze_time
% This is the expectation maximization algorithm for 2 gaussians
% stats returns the means and standard deviation of the distributions
% z is an index I used for image processing. 
    
in = double(in);
    
    % sort data for smooth graphs
    [x,ind]   = sort(in(:));
    [~,ind]   = sort(ind);

    % initial guesses
    u1      = min(x); %healthy
    u2      = max(x); %sick
    sig1    = std(x);
    sig2    = std(x);
    pih     = 0.1;
    limit   = 1;

    while limit>0.0001

        % get responsibilities
        gammai  = pih*dens(x,u2,sig2)./...
            ((1-pih)*dens(x,u1,sig1)+pih*dens(x,u2,sig2));

        % maximization step: weighted means/variances
        u1      = sum((1-gammai).*x)/sum(1-gammai);
        u2      = sum(gammai.*x)/sum(gammai);
        sig1    = sqrt( sum((1-gammai).*(x-u1).^2)/sum(1-gammai));
        sig2    = sqrt( sum(gammai.*(x-u2).^2)/sum(gammai));

        % convergence condition
        pihtemp = sum(gammai)/numel(gammai);
        limit   = abs(pih-pihtemp);
        pih     = pihtemp;

        %d1      = dens(x,u1,sig1);
        %d2      = dens(x,u2,sig2);
        % normalize density for display

        %plot(x,d1/max(d1),x,d2/max(d2))
        %hold on,plot(x,gammai,'black:'),hold off
        %pause(1)
    end

    thr= u1 + 2*sig1;
    stats     = [u1, ... % mean of left population
                sig1, ... % std of left population
                u2, ... % mean of right population
                sig2, ... % std of Right
                pih, ... % probability of correctness
                thr]; % cutoff to distinguish between pops
    z=zeros(size(in));
    z(:)  = gammai(ind);
    
%     noiz=zeros(size(in));
%     noiz(:)=d1(ind)/max(d1);
%     
%     cell=zeros(size(in));
%     cell(:)=d2(ind)/max(d2);
    
    %figure,plot(x,d1/max(d1),x,d2/max(d2))
    %hold on,plot(x,gammai,'black:')
    %hold on,plot(ones(1,2)*thr,[0 1],'r:')

end

function out = dens(y,u,sig)
    % gaussian density function - can be any normalized distribution
    out = exp( -(y - u).^2/(2*sig^2) ) /(sqrt(2*pi)*sig);
end