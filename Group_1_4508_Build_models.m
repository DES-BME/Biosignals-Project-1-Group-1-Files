%% Group_1_4508_Build_models.m
%This script creates two models for time and frequency respectively,
%it uses a base of cadence vs velocity per trial to estimate the following
%information. This is relevant for creating a distance and estimate_indoors
%script and should be ran before running estimate_indoors.

%PDF criteria:
% if (exist("data") == 1) & (exist("cadence_time") == 1) %check if data or
% cadence exists before running - if it does exist, don't run
% load_data(outdoor)

%% 3 methods to build model
%GOAL: get a model that relates cadence to velocity BECAUSE if you have
%cadence you can do fit(cadence (steps/min)) = velocities (m/min) for estimate_indoors, then
%create a distance (m) = (averaged) velocities (m/min) * time or duration (per trial)

    %1. average velocity vs cadence fit  (CURRENT)
    %2. speed intervals based on gps velocity in trial matched with steps for approximate velocity = cadence fitting
    %3. stride length vs cadence (this is where stride length * steps = distance, since they're both rates)

    %% Loading in data
    data = Group_1_4508_F_Load_data(1);
    [cadence_time, steps] = Group_1_4508_F_Analyze_Time(1); % runs script outdoors
    outdoor = data; %re-assign var to matrix data_num x trial_var
    [~, n] = size(outdoor);  %row x column, see above, column is trial_var
    t_i = 1:6:n-5; %dynamic index
    x_i = 4:6:n-2;
    y_i = 5:6:n-1;
    z_i = 6:6:n;
    i_size = length(t_i); %index for all variables per trial 
    lat_i = 2:6:n-4;
    long_i = 3:6:n-3;

    %% Loading in trials
    for i = 1:i_size %this reads in new var arrays for a new trial
        t = outdoor(:,t_i(i)); 
        % x = outdoor(:,x_i(i));
        % y = outdoor(:,y_i(i));
        % z = outdoor(:,z_i(i));
        t(isnan(t)) = []; %filters out NaNs
        steps = steps(~isnan(t)); %filters out NaNs
        % x = x(~isnan(t));
        % y = y(~isnan(t));
        % z = z(~isnan(t));
        [GPS_tot_distance, seg_i] = Group_1_4508_F_Convert_GPS(outdoor,t_i,lat_i,long_i,i); %for each trial loads in trial i for distance
        GPS_tot_distance = GPS_tot_distance(~isnan(t));
        t_seg = time(seg_i); 
        d_seg = GPS_tot_distance(seg_i);
        s_seg = steps(seg_i);
    %distance array = d_seg
        for j = 2:length(seg_i)-1
            v_seg(j+1) = (d_seg(j)-d_seg(j-1))/(t_seg(j)-t_seg(j-1)); %velocity segments based on GPS segments where a difference in distance was detected
            s_seg(j+1) = s_seg(j)-s_seg(j-1); %cadence intervals
        end
        fit(i) = polyfit(s_seg,v_seg); %fit per model
    %% GPS velocity calculation 
    duration = t(end)-t(1);
    avg_velocity = GPS_tot_distance(end)/duration; %creates a average velocity per trial
    % avg_velocities(i) = 

    end
    [coefficients, error, mean]  = polyfit(avg_velocities, cadence_time,1); %This fits using method 
    % polyfit(cadence_freq, avg_velocity,2);
    
    % fitmodel1 = polyfit(velocity_GPS,cadence_time); %average velocity traveled vs cadence
    
% else 
    % data = Group_1_4508_F_Load_data(1);
    % cadence_freq = Group_1_4508_F_Analyze_Freq(1); % runs script outdoors
    % [cadence_time, steps] = Group_1_4508_F_Analyze_Time(1); % runs script outdoors
    % Group_1_4508_Build_models; %recursion 
    %%This also calls convert_gps in the analyze function for time
% end

%logic for estimate_indoors
% GPS_tot_distance = v * duration; 
