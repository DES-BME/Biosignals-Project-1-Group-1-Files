function [cadence, steps] = Group_1_4508_F_Analyze_Time(data)
%This loads data for time-analysis based on the variable mode, if mode = 1 it loads outside
%data, if mode = 2 it loads indoor data. This script is used for generating
%the average cadence and distance per step (aka stride length in meters)
%for each trial. This is relevant because Cadence with a known stride...
%...length is useful for fitting and validating a model that approximates cadence vs GPS
%derived velocity.
%For this to work correctly, use mode=1 first! So models could be correctly
%built.
    format compact
    if nargin == 0 %if function simply ran, it will use outdoor trial data
        mode = 1;
        data = Group_1_4508_F_Load_data(mode);
    end
    i_size = length(data{2}); %length = total trials
    %% Data Outdoor Trial 
        if mode == 1  %if outside
            for i = 1:i_size
                t = data{1}(data{2}(i)); %writes time array
                a = data{8}(:,i); %add code here to remove the trail of 0s from array, a
                avg(i) = mean(a); %average
                a = a - avg(i); %mean normalize values
    
                %Pre-allocations
                mean_peaks = zeros(1,i_size);
                for r = 1:3 % outlier filter for top numel(r) sudden spikes or falls
                [~,max0] = max(a,[],"all"); %finds outlier in magnitude trial data.
                a(max0) = mean([a(max0-1) a(max0+1)]); %replaces outlier with 2 nearest neighbor
                end
        
                b = smoothdata(a,"gaussian","SamplePoints",t); %reduces double-counted peaks
                [pks,locs] = findpeaks(b);
                mean_peaks(i) = mean(findpeaks(pks)); %mean of smoothed found peaks
                a = a./mean_peaks(i); %raw data of 'a' that was normalized by mean_peaks
                b = b./mean_peaks(i); %smoothed data of 'a' that was normalized by mean_peaks, this is not a typo
                pks = pks./mean_peaks(i); %normalized peak values in trial.
                
         %% FORMATTING for plot and histogram
                %% Plot Outdoor Acceleration Data 
                figure
                hold on
                plot(t,a)
                scatter(t(locs),a(locs),'red')
                title(sprintf('Kinematic Data Over Time for trial #%d', i))
                xlabel('Time (s)')
                %plot(t,b,'o--',LineWidth=2.5) %plots smoothed signal
    
                figure
                h = histogram(pks);
                title(sprintf('Mag vs Freq for Trial #%d', i))
                peaks = h.Values;
        
                if (h.NumBins<5)
                    morebins(h)
                    peaks = h.Values;
                end
    
                [~,peak_idx] = findpeaks(peaks);  %peak finding 
    
                % thresholding peaks
                lower = h.BinLimits(1);
                inc =   h.BinWidth; %binwidth size
                thres(i) = lower+(peak_idx(end)*inc); % thresholding for histogram bins
        
                if (thres(i)<0.75)
                    thres(i) = 0.75; %reset threshold higher for cadences. 
                end
        
                places = find(pks > thres(i)); %find indexes above threshold (where a step would likely be counted) 
        
                minute = t(end)-t(1); %scaling time vector across the whole trial
                minute = minute/60; %this makes cadence scaled from seconds in the whole trial to minutes.
        
                steps(i) = length(places); %array of recorded steps past threshold
                cadence(i) = steps(i)/minute; %array; average cadence / trial
        
                if (cadence(i)<60) %if less than a step per second, use expectation maximization for noise & signal to be sorted into two different groups to extract more signal.
                    [stats, ~] = expmax2(a); %this takes info from the time domain and turns it into thresholding values
                    thres(i) = stats(6); %stats(6) is the threshold from expmax2() as the dotted line between samples.
                    places = find(pks > thres(i));
                    steps(i) = length(places); %works as intended for step counting
                    cadence(i) = steps(i)/minute;   
                end
                
                %% Plot Outdoor Position Data 
                figure;
                [distance, ~] = Group_1_4508_F_Convert_GPS(outdoor,t_i,lat_i,long_i,i); %Gps data
                distance = distance(~isnan(t));
                plot(t,distance/1000) %scaling factor for appearances
                title('Position vs. Time')
                
                %% Publish Results
                formatSpec1 = 'Trial %4.0f - Cadence: %4.0f\n';
                fprintf(formatSpec1,i,cadence(i))
            end
            i = 1; %reset trial iteration
        end
    
    
    %% Analyze Indoor Trial Data
    
        if mode == 2 %indoor val
        
            sheet_data = data; 
            [~, n] = size(sheet_data);  %row x column, column is trial_var
            t_i = 1:4:n-3;
            x_i = 2:4:n-2;
            y_i = 3:4:n-1;
            z_i = 4:4:n;
            i_size = length(t_i);
        
            for i = 1:i_size
                tt = t_i(i);
                t = str2double(sheet_data{:,tt});
                xx = x_i(i);
                x = sheet_data{:,xx};
                yy = y_i(i);
                y = sheet_data{:,yy};
                zz = z_i(i);
                z = sheet_data{:,zz};
                
    
                avg(i) = mean(a); %average
                a = a - avg(i); %mean normalize values
    
                %Pre-allocations
                
            end
            i = 1;
        end

    function [cadence, steps_all] = f(i_size, t, a) %per trial analysis
        mean_peaks = zeros(1,i_size);
        
        for r = 1:3 % outlier filter for top numel(r) sudden spikes or falls
            [~,max0] = max(a,[],"all"); %finds outlier in magnitude trial data.
            a(max0) = mean([a(max0-1) a(max0+1)]); %replaces outlier with 2 nearest neighbor
        end
        
        b = smoothdata(a,"gaussian","SamplePoints",t); %reduces double-counted peaks
        [pks,locs] = findpeaks(b);
        mean_peaks(i) = mean(findpeaks(pks)); %mean of smoothed found peaks
        a = a./mean_peaks(i); %raw data of 'a' that was normalized by mean_peaks
        b = b./mean_peaks(i); %smoothed data of 'a' that was normalized by mean_peaks, this is not a typo
        pks = pks./mean_peaks(i); %normalized peak values in trial.
        
        %% FORMATTING for plot and histogram
        %% Plot Outdoor Acceleration Data 
        figure
        hold on
        plot(t,a)
        scatter(t(locs),a(locs),'red')
        title(sprintf('Kinematic Data Over Time for trial #%d', i))
        xlabel('Time (s)')
        %plot(t,b,'o--',LineWidth=2.5) %plots smoothed signal
        
        %% Time Analysis
        figure
        h = histogram(pks);
        title(sprintf('Mag vs Freq for Trial #%d', i))
        peaks = h.Values;
        
        if (h.NumBins<5)
            morebins(h)
            peaks = h.Values;
        end
        
        [~,peak_idx] = findpeaks(peaks);  %peak finding 
        
        % thresholding peaks
        lower = h.BinLimits(1);
        inc =   h.BinWidth; %binwidth size
        thres(i) = lower+(peak_idx(end)*inc); % thresholding for histogram bins
        
        if (thres(i)<0.75)
            thres(i) = 0.75; %reset threshold higher for cadences. 
        end
        
        places = find(pks > thres(i)); %find indexes above threshold (where a step would likely be counted) 
        
        minute = t(end)-t(1); %scaling time vector across the whole trial
        minute = minute/60; %this makes cadence scaled from seconds in the whole trial to minutes.
        
        steps(i) = length(places); %array of recorded steps past threshold
        cadence(i) = steps(i)/minute; %array; average cadence / trial
        steps_all(i) = steps;
        if (cadence(i)<60) %if less than a step per second, use expectation maximization for noise & signal to be sorted into two different groups to extract more signal.
            [stats, ~] = expmax2(a); %this takes info from the time domain and turns it into thresholding values
            thres(i) = stats(6); %stats(6) is the threshold from expmax2() as the dotted line between samples.
            places = find(pks > thres(i));
            steps(i) = length(places); %works as intended for step counting
            cadence(i) = steps(i)/minute;   %indoor cadence 
        end
        
        figure
        plot(t, a_xyz)
        title('Indoor Acceleration vs. Time')
        xlabel('Time (s)')
        ylabel('Acceleration (g)')
    end
end