%% Group_1_4508_Project_1_GUI.m
% Names:        Angel Guiso and David Ermakov-Spektor
% Group number: 1
close all

% Constants
buttonL = 85; % Button left horizontal position
buttonW = 110; % Button width
buttonH = 50; % Button height
scriptButtonTop = 430; % Top vertical location for script buttons
funcButtonTop = 220; % Top vertical location for function buttons

% Generate the GUI figure
GUIfig = figure;
set(GUIfig,'units','pix','Position',[300 100 700 600]) % [left bottom width height] in pixels

% Project title
projTitle = annotation('textbox', [0.05, 0.98, 0.85, 0]); % [leftCornerX leftCornerY length height] between 0 and 1
projTitle.String = 'BME 4508 Project 1 - Gait Analysis';
projTitle.FontSize = 20;
projTitle.FontWeight = 'bold';
projTitle.LineStyle = 'none';

% Student names
projTitle = annotation('textbox', [0.05, 0.94, 0.85, 0]); % [leftCornerX leftCornerY length height] between 0 and 1
projTitle.String = 'Angel Guiso and David Ermakov-Spektor';
projTitle.FontSize = 20;
projTitle.LineStyle = 'none';

%==================SCRIPTS==================
% Scripts heading
scriptsHeading = annotation('textbox', [0.05, 0.85, 0.85, 0]); % [leftCornerX leftCornerY length height] between 0 and 1
scriptsHeading.String = 'Scripts';
scriptsHeading.FontSize = 20;
scriptsHeading.FontWeight = 'bold';
scriptsHeading.LineStyle = 'none';

% BUILD button
button1 = uicontrol;
button1.Style = 'pushbutton';
button1.String = 'Build';
button1.Position = [buttonL scriptButtonTop buttonW buttonH]; % [left bottom width height] in pixels
button1.Callback = 'Group_1_4508_Build_models'; % Name of script to execute when pressed
button1.FontSize = 20;
% BUILD description
b1Text = annotation('textbox', [0.3, 0.785, 0.85, 0]); % [leftCornerX leftCornerY length height] between 0 and 1
b1Text.String = '-->   Build models from outdoor data';
b1Text.FontSize = 20;
b1Text.LineStyle = 'none';

% ESTIMATE button
button2 = uicontrol;
button2.Style = 'pushbutton';
button2.String = 'Estimate';
button2.Position = [buttonL scriptButtonTop-50 buttonW buttonH]; % [left bottom width height] in pixels
button2.Callback = 'Group_1_4508_Estimate_indoor'; % Name of script to execute when pressed
button2.FontSize = 20;
% ESTIMATE description
b2Text = annotation('textbox', [0.3, 0.7, 0.85, 0]); % [leftCornerX leftCornerY length height] between 0 and 1
b2Text.String = '-->   Estimate indoor distances from models';
b2Text.FontSize = 20;
b2Text.LineStyle = 'none';

% CLEAR button
button7 = uicontrol;
button7.Style = 'pushbutton';
button7.String = 'Clear';
button7.Position = [buttonL scriptButtonTop-100 buttonW buttonH]; % [left bottom width height] in pixels
button7.Callback = 'Group_1_4508_Clear'; % Name of script to execute when pressed
button7.FontSize = 20;
% CLEAR description
b7Text = annotation('textbox', [0.3, 0.615, 0.85, 0]); % [leftCornerX leftCornerY length height] between 0 and 1
b7Text.String = '-->   Clear data, figures, and models';
b7Text.FontSize = 20;
b7Text.LineStyle = 'none';

%==================FUNCTIONS==================
% Functions heading
funcsHeading = annotation('textbox', [0.05, 0.5, 0.85, 0]); % [leftCornerX leftCornerY length height] between 0 and 1
funcsHeading.String = 'Functions';
funcsHeading.FontSize = 20;
funcsHeading.FontWeight = 'bold';
funcsHeading.LineStyle = 'none';

% MODE selector label (sits to the right of the Functions heading)
modeLabel = uicontrol;
modeLabel.Style = 'text';
modeLabel.String = 'Mode:';
modeLabel.Position = [300 293 70 30]; % [left bottom width height] in pixels
modeLabel.FontSize = 16;
modeLabel.HorizontalAlignment = 'right';

% MODE selector dropdown: value 1 = outdoor, value 2 = indoor
modeMenu = uicontrol;
modeMenu.Style = 'popupmenu';
modeMenu.String = {'1 - Outdoor','2 - Indoor'}; % Items shown; list position = mode number
modeMenu.Value = 1; % Default to outdoor
modeMenu.Position = [380 297 160 30]; % [left bottom width height] in pixels
modeMenu.FontSize = 16;

% LOAD button
button3 = uicontrol;
button3.Style = 'pushbutton';
button3.String = 'Load';
button3.Position = [buttonL funcButtonTop buttonW buttonH]; % [left bottom width height] in pixels
button3.Callback = {@loadCalled, modeMenu}; % Name of script to execute when pressed
button3.FontSize = 20;
% LOAD description
b3Text = annotation('textbox', [0.3, 0.435, 0.85, 0]); % [leftCornerX leftCornerY length height] between 0 and 1
b3Text.String = '-->   Load data from spreadsheet';
b3Text.FontSize = 20;
b3Text.LineStyle = 'none';

% ANALYZE time button (runs the function with the selected mode)
button4 = uicontrol;
button4.Style = 'pushbutton';
button4.String = 'Analyze';
button4.Position = [buttonL funcButtonTop-50 buttonW buttonH]; % [left bottom width height] in pixels
button4.Callback = {@analyzeTimeCalled, modeMenu}; % Passes the mode dropdown handle to the callback
button4.FontSize = 20;
% ANALYZE time description
b4Text = annotation('textbox', [0.3, 0.353, 0.85, 0]); % [leftCornerX leftCornerY length height] between 0 and 1
b4Text.String = '-->   Analyze data in time domain';
b4Text.FontSize = 20;
b4Text.LineStyle = 'none';

% ANALYZE frequency button (runs the function with the selected mode)
button5 = uicontrol;
button5.Style = 'pushbutton';
button5.String = 'Analyze';
button5.Position = [buttonL funcButtonTop-100 buttonW buttonH]; % [left bottom width height] in pixels
button5.Callback = {@analyzeFreqCalled, modeMenu}; % Passes the mode dropdown handle to the callback
button5.FontSize = 20;
% ANALYZE frequency description
b5Text = annotation('textbox', [0.3, 0.268, 0.85, 0]); % [leftCornerX leftCornerY length height] between 0 and 1
b5Text.String = '-->   Analyze data in frequency domain';
b5Text.FontSize = 20;
b5Text.LineStyle = 'none';

% GPS button
button6 = uicontrol;
button6.Style = 'pushbutton';
button6.String = 'GPS';
button6.Position = [buttonL funcButtonTop-150 buttonW buttonH]; % [left bottom width height] in pixels
button6.Callback = @convertGPSCalled; % Name of script to execute when pressed
button6.FontSize = 20;
% GPS description
b6Text = annotation('textbox', [0.3, 0.185, 0.85, 0]); % [leftCornerX leftCornerY length height] between 0 and 1
b6Text.String = '-->   Calculate distance from GPS coordinates';
b6Text.FontSize = 20;
b6Text.LineStyle = 'none';

% Course and year
footer = annotation('textbox', [0.05, 0.05, 0.85, 0]); % [leftCornerX leftCornerY length height] between 0 and 1
footer.String = 'BME 4508, Fall 2026';
footer.FontSize = 14;
footer.LineStyle = 'none';

% LOAD button call function
function loadCalled(src,event,modeMenu)
    mode = get(modeMenu,'Value'); % Reads selected mode (1 = outdoor, 2 = indoor)
    assignin('base','mode',mode); % Makes mode visible in the base Workspace
    fprintf('Running Load_Data with mode = %d\n',mode) % Tells the user what is running

    nameL = length(mfilename('path'));
    dirPath = mfilename('fullpath');
    dirPath(end-nameL+1:end) = '';
    dirPath = [dirPath 'Group_1_4508_F_Load_data.m'];
    % open(dirPath) % Opens matlab function file
    Group_1_4508_F_Load_data(mode); %runs file
end

% ANALYZE time button call function: runs Analyze_Time with the selected mode
function analyzeTimeCalled(src,event,modeMenu)
    mode = get(modeMenu,'Value'); % Reads selected mode (1 = outdoor, 2 = indoor)
    assignin('base','mode',mode); % Makes mode visible in the base Workspace
    fprintf('Running Analyze_Time with mode = %d\n',mode) % Tells the user what is running
    Group_1_4508_F_Analyze_Time(mode); % Runs the time-domain analysis function
end

% ANALYZE frequency button call function: runs Analyze_Freq with the selected mode
function analyzeFreqCalled(src,event,modeMenu)
    mode = get(modeMenu,'Value'); % Reads selected mode (1 = outdoor, 2 = indoor)
    assignin('base','mode',mode); % Makes mode visible in the base Workspace
    fprintf('Running Analyze_Freq with mode = %d\n',mode) % Tells the user what is running
    Group_1_4508_F_Analyze_Freq(mode); % Runs the frequency-domain analysis function
end

% GPS button call function
function convertGPSCalled(src,event)
    nameL = length(mfilename('path'));
    dirPath = mfilename('fullpath');
    dirPath(end-nameL+1:end) = '';
    dirPath = [dirPath 'Group_1_4508_F_Convert_GPS.m'];
    % open(dirPath) % Opens matlab function file
    Group_1_4508_F_Convert_GPS; %runs file
end
