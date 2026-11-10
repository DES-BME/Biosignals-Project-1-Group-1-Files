function [data] = Group_1_4508_F_Load_data(mode)
%This function loads data from the smart watches data table of trial walk/runs from google sheets.
%function [data] = Group_1_4508_F_Load_data(mode) where mode=1 is outdoors
%and mode = 2 is indoors trials.

    %tic

    if nargin == 0 %if simply ran, mode = 1 for outdoor trials ran
        mode = 1;
    end

    switch mode
    
        case 1 %outdoor
    
            ID = '1NgCnruLgfefi5XADShGo1FAP7Fb4l5qBr96tsEb34fY';
            sheet_name = '2026_Fall_4508_Project_1_outdoor_data';
            url_name = sprintf('https://docs.google.com/spreadsheets/d/%s/gviz/tq?tqx=out:csv&sheet=%s',...
                ID, sheet_name);
            sheet_data = webread(url_name);
            weboptions('Timeout', 10);
            data = table2array(sheet_data);
            disp('Output complete');
    
        case 2 %indoor
    
            ID = '1nLrx--nIt52hB1Zhp9eFRtHRhZg6F91s0jSZa5HIpZA';
            sheet_name = '2026_Fall_4508_Project_1_indoor_data';
            url_name = sprintf('https://docs.google.com/spreadsheets/d/%s/gviz/tq?tqx=out:csv&sheet=%s',...
                ID, sheet_name);
            data = webread(url_name);
            weboptions('Timeout', 10);
            disp('Output complete');
    end		% end of switch case 		
        %outside switch case
   
    %{
    if (exist("mode","var") ~= 1)  %if mode is missing, exception thrown
            disp("Please run Group_1_4508_F_Load_data(mode) with mode = 1 or mode = 2");
    end
    if (mode ~= 1 || mode ~= 2) %if not equal to 1 or 2, exception thrown
            disp("Please run Group_1_4508_F_Load_data(mode) with mode = 1 or mode = 2");
    end
    %}
    toc
end    
