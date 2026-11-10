function [cadence] = Group_1_4508_F_Analyze_Freq(mode)

%% Data import and processing
if nargin == 0 %if simply ran, mode = 1 for outdoor trials ran
    mode = 1;
end
data = Group_1_4508_F_Load_data(mode);		

%% Analyze Outdoor Trial Data
    if mode == 1 %outdoor
        [~, n] = size(data);  %row x column, see above, column is trial_var
        t = 1:6:n-5; %dynamic index
        x = 4:6:n-2;
        y = 5:6:n-1;
        z = 6:6:n;
        dim = length(t);

        for i = 1:dim
            xx = data(:,x(i));
            yy = data(:,y(i));
            zz = data(:,z(i));
            tt = data(:,t(i));
            tt = tt(~isnan(tt));
            a = hyp(data,x(i),y(i),z(i)); %combining X,Y,Z into magnitude
            a = a(~isnan(tt));

        %filtering and processing 
        duration = tt(end) - tt(1); %duration for cadence & for fs
        a = a - mean(a,"all"); %mean-center normalization step
        fs = numel(a)/duration; %cleaned up a used for sampling frequency

        freq_cells{i} = dft(a); %fft function defined below.
        freq_cells{i}(1) = 0; %changes the 0 Hz or DC offset frequency to 0 in spectrum
        [f_max,~] = max(freq_cells{i}, [], "all"); %takes max frequency of freq-cell trial and creates it into a cadence.

        cadence(i) = 60*f_max/duration; % This scales the cadence. %This falls in the range of [66 168] or approximately 1 step/sec to 2.8 steps /sec across all trials

        end
    elseif mode == 2 %indoor 
        [~, n] = size(data);  %row x column, column is trial_var
        t_i = 1:4:n-3;
        x_i = 2:4:n-2;
        y_i = 3:4:n-1;
        z_i = 4:4:n;
        dim = length(t_i);

%Cadence calculations
            freq_cells = cell(1, dim); %preallocate for cell because an array won't work as a changes size by different amounts per trial
            cadence = zeros(1,dim); %pre-allocates for cadences. 

            for i=1:dim %for all terms in vector a
                tt = t_i(i); %time array per trial assigned for calculation
                
                if mode == 1
                a = hyp(data,x_i(i),y_i(i),z_i(i)); %calculates magnitude based on XYZ vectors
                elseif mode == 2
                tt = data{:,t_i(i)};
                tt = str2double(tt);
                xx = data{:,x_i(i)};
                xx = xx(~isnan(tt));
                yy = data{:,y_i(i)};
                yy = yy(~isnan(tt));
                zz = data{:,z_i(i)};
                zz = zz(~isnan(tt));
                a_xy = sqrt(xx.^2+yy.^2); 
                a_xyz = sqrt(zz.^2+a_xy.^2);
                a = a_xyz;
                end
    
                %% Adjust this section to improve accuracy
                %filtering and processing 
                tt = tt(~isnan(tt));
                duration = tt(end) - tt(1); %duration for cadence & for fs
                a = a - mean(a,"all"); %mean-center normalization step
                fs = numel(a)/duration; %cleaned up a used for sampling frequency

                freq_cells{i} = dft(a); %fft function defined below.
                freq_cells{i}(1) = 0; %changes the 0 Hz or DC offset frequency to 0 in spectrum
                [f_max,~] = max(freq_cells{i}, [], "all"); %takes max frequency of freq-cell trial and creates it into a cadence.

                cadence(i) = 60*f_max/duration; % This scales the cadence. %This falls in the range of [66 168] or approximately 1 step/sec to 2.8 steps /sec across all trials
            end
    end
disp('Output complete')

%% Calculate magnitude of three-dimensional acceleration using Pythagorean theorem
function accel_xyz = hyp(data,x,y,z)
        accel_x = data(:,x);
        accel_x = accel_x(~isnan(accel_x));
        accel_y = data(:,y);
        accel_y = accel_y(~isnan(accel_y));
        accel_z = data(:,z);
        accel_z = accel_z(~isnan(accel_z));
        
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
