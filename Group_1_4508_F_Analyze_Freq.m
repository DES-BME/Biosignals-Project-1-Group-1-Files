function [cadence, freq_cells] = Group_1_4508_F_Analyze_Freq(data)
%Analyzes all trials in the frequency domain, outputs as a cell of arrays:
%freq_cells{trials}(index_in_trial_var); It also outputs average
%cadence/trial as an array of dominant cadence/trial - this may be modified
%for a top 3 cadences /trial 

    if nargin == 0 %if simply ran, it will use outdoor trial data
        mode = 1;
        data = Group_1_4508_F_Load_data(mode);
    end
    %% Data import and processing
    % data  = Group_1_4508_F_Load_data(mode);	%formats for trial variables in data?	
    % data = {data_sheet, t_i, x_i, y_i, z_i, lat_i, long_i, a}
    % time = data(:,t_i);

    i_size = length(data{2}); %length = total trials
    %% Data Outdoor Trial 
        for i = 1:i_size
            t = data{1}(data{2}(i)); %writes time array
            a = data{8}(:,i); %add code here to remove the trail of 0s from array, a
            avg(i) = mean(a); %average
            a = a - avg(i); %mean normalize values

    time(isnan(time)) = [];
    
    %Simplest way of doing this: a -> dft(a) -> remove 0 Hz from dft spectrum
    %-> take largest magnitude frequency or max() of dft spectrum as cadence
    %for trial
    
    %% Analyze Outdoor Trial Data
    %var data should be loaded by this point 
                %% Cadence calculations
                freq_cells = cell(1, i_size); %preallocate for cell because an array won't work as a changes size by different amounts per trial
                cadence = zeros(1,i_size); %pre-allocates for cadences. 
                
                % for i=1:i_size %for all terms in vector a
                %     duration = time(end) - time(1); %trial duration
                %     a = hyp(data,x_i(i),y_i(i),z_i(i)); %calculates magnitude based on XYZ vectors
                %     %filtering and processing 
                %     a(isnan(a(:))) = []; %removes NaNs from var a.
                %     time(isnan(a(:))) = []; %removes NaNs from var t.
                %     a = a - mean(a); %mean-center normalization step
                %     fs = numel(a)/duration; %cleaned up a used for sampling frequency
                % 
                %     freq_cells{i} = dft(a); %fft function defined below.
                %     freq_cells{i}(1) = 0; %changes the 0 Hz or DC offset frequency to 0 in spectrum
                %     for r = 1:3
                %         [f_max,i_max_per_trial] = max(freq_cells{i}, [], "all"); %takes max frequency of freq-cell trial and creates it into a cadence.
                %     end
                % 
                %     cadence(i) = 60*f_max/duration; % This scales the cadence to steps/min. %This falls in the range of [66 168] or approximately 1 step/sec to 2.8 steps /sec across all trials
                % 
                end
    %% Calculate magnitude of three-dimensional acceleration using Pythagorean theorem
        function accel_xyz = hyp(data,x,y,z)
            accel_x = data(:,x);
            accel_y = data(:,y);
            accel_z = data(:,z);
            
            accel_xy = sqrt(accel_x.^2+accel_y.^2); 
            accel_xyz = sqrt(accel_z.^2+accel_xy.^2);
        end
        
        function Xm = dft(a) %this takes in a 1D vector and outputs half spectrum normalized Complex coefficients from analysis EQN.
            a = a(:);
            N = numel(a);
            n = 0:N-1;
            m = n.';
            Xm = exp(-2j*pi*m*n/N) * a;   % N-point DFT as a matrix multiply
        end
end
