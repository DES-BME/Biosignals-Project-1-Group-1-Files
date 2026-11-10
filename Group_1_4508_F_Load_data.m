function data = Group_1_4508_F_Load_data(mode)
%This function loads data from the smart watches data table of trial walk/runs from google sheets.
%function [data] = Group_1_4508_F_Load_data(mode) where mode=1 is outdoors
%and mode = 2 is indoors trials.
if nargin == 0
    mode = 1; % default to outdoor trials when no mode is provided
elseif nargin ~= 1 || ~ismember(mode,[1 2]) %if number of inputs is not = 1 or if mode is does not contain either 1 or 2
    error('Mode must be 1 (outdoor) or 2 (indoor).');
end
    tic
    switch mode
    
        case 1 %outdoor
    
            ID = '1NgCnruLgfefi5XADShGo1FAP7Fb4l5qBr96tsEb34fY';
            sheet_name = '2026_Fall_4508_Project_1_outdoor_data';
            url_name = sprintf('https://docs.google.com/spreadsheets/d/%s/gviz/tq?tqx=out:csv&sheet=%s',...
                ID, sheet_name);
            sheet_data = webread(url_name);
            data_sheet = table2array(sheet_data);	%raw data table

            [m, n] = size(data_sheet);  %row x column, see above, column is trial_var
           
            t_i = 1:6:n-5; %dynamic index for each variable's array per trial
            x_i = 4:6:n-2;
            y_i = 5:6:n-1;
            z_i = 6:6:n;
            i_size = length(t_i); %number of trials
            lat_i = 2:6:n-4;
            long_i = 3:6:n-3;

            a = zeros(m,n/6); %pre-allocates for variable: a

            %writes the magnitude vector into variable: data
            for i = 1:i_size %for all trials
                  a(:,i) = hyp(data_sheet,x_i(i),y_i(i),z_i(i)); %calls custom function
            end

            % data_sheet(isnan(data_sheet(:,:))) = []; %removes the NaNs out from the matrix of data_sheet
            % data = data_sheet;
            data = {data_sheet, t_i, x_i, y_i, z_i, lat_i, long_i, a}; %writes all values to cell 'data'

        case 2 %indoor

            opts = weboptions;
            opts.Timeout = 20; % 20 seconds before timeout exception called  
            ID = '1nLrx--nIt52hB1Zhp9eFRtHRhZg6F91s0jSZa5HIpZA';
            sheet_name = '2026_Fall_4508_Project_1_indoor_data';
            url_name = sprintf('https://docs.google.com/spreadsheets/d/%s/gviz/tq?tqx=out:csv&sheet=%s',...
                ID, sheet_name);

            sheet_data = webread(url_name, opts);
            data_sheet = table2array(sheet_data);   %raw data table
            
            [m, n] = size(data_sheet);  %row x column, see above, column is trial_var
            t_i = 1:4:n-3; %dynamic index for each variable's array per trial
            x_i = 2:4:n-2;
            y_i = 3:4:n-1;
            z_i = 4:4:n;                            %debug help: n for outdoors is 120
            i_size = length(t_i); %number of trials
            lat_i=[];
            long_i=[];


            %writes the magnitude vector into variable: data
             a = zeros(m,n/4); %pre-allocates for variable: a

            %writes the magnitude vector into variable: data
            for i = 1:i_size %for all trials
                a(:,i) = hyp(data_sheet,x_i(i),y_i(i),z_i(i)); %calls custom function
            end

            % data_sheet(isnan(data_sheet(:,:))) = []; %removes the NaNs out from the matrix of data_sheet
            % data = data_sheet
            data = {data_sheet, t_i, x_i, y_i, z_i, a}; %writes all values to cell 'data'
   end		% end of switch case 		
   

    if (exist("mode","var") ~= 1)  %if mode is missing, exception thrown
            disp("Please run Group_1_4508_F_Load_data(mode) with mode = 1 or mode = 2");
    end
    if (mode ~= 1 || mode ~= 2) %if not equal to 1 or 2, exception thrown
            disp("Please run Group_1_4508_F_Load_data(mode) with mode = 1 or mode = 2");
    end

    toc %ends timer

    function accel_xyz = hyp(data,x,y,z) %calculates XYZ magnitude array for one trial
        accel_x = data(:,x); %arrays of xyz
        accel_y = data(:,y);
        accel_z = data(:,z);

        accel_xy = sqrt(accel_x.^2+accel_y.^2); 
        accel_xyz = sqrt(accel_z.^2+accel_xy.^2); %why is it written like this and not as x.^2 + y.^2 + z.^2 
    end
end    