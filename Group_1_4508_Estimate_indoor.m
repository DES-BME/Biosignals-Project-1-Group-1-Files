%% Group_1_4508_Estimate_indoor.m
% Names:   [Name 1], [Name 2]
% Group:   1
% Purpose: Estimate treadmill distance for each indoor trial using the
%          stride-length-vs-cadence model built in Group_1_4508_Build_models.
%          For each trial: find cadence from the accelerometer, look up
%          stride length with polyval, then
%               distance = stride_length * cadence * duration_min.

%% User settings (edit these)
plot_raw        = true;     % true = plot raw indoor acceleration magnitude per trial
plot_compare    = true;     % true = bar plot of estimated (and actual) distances
actual_dist_m   = [];       % true treadmill distances [m], one per trial; leave [] until revealed
min_step_thresh = 0.75;     % minimum normalized peak height counted as a step [unitless]
model_file      = 'Group_1_4508_stride_model.mat';   % saved model from Build_models

%% Load the stride model (use Workspace copy if present)
if exist('stride_model','var')                      % model already in Workspace?
    disp('Stride model already in Workspace; not reloading.');   % report check result
else
    disp('Stride model not in Workspace; loading from file.');   % report check result
    load(model_file, 'stride_model');               % load model struct from disk
end
p = stride_model.p;                                 % polynomial coefficients

%% Load indoor data (check Workspace first)
if exist('indoor_data','var')                       % indoor data already loaded?
    disp('Indoor data already loaded; not importing again.');    % report check result
else
    disp('Indoor data not found; importing now.');               % report check result
    indoor_data = Group_1_4508_F_Load_data(2);      % mode 2 = indoor sheet
end
sheet_data = indoor_data;                           % working copy of the table

%% Column layout: 4 columns per trial (time, x, y, z)
n_trials = floor(width(sheet_data)/4);              % number of indoor trials
fprintf('Found %d indoor trials.\n', n_trials);     % report trial count
results = nan(n_trials, 5);                         % [trial cadence steps stride_m distance_m]

for i = 1:n_trials
    cols = (4*(i-1)+1):(4*i);                       % column indices for this trial
    t = to_numeric(sheet_data{:, cols(1)});         % time [s]
    x = to_numeric(sheet_data{:, cols(2)});         % x acceleration [g]
    y = to_numeric(sheet_data{:, cols(3)});         % y acceleration [g]
    z = to_numeric(sheet_data{:, cols(4)});         % z acceleration [g]

    ok = ~isnan(t) & ~isnan(x) & ~isnan(y) & ~isnan(z);   % rows with complete data
    t = t(ok); x = x(ok); y = y(ok); z = z(ok);     % drop incomplete rows
    a = sqrt(x.^2 + y.^2 + z.^2);                   % acceleration magnitude [g]

    duration_min = (t(end) - t(1))/60;              % trial duration [min]
    [steps_i, cadence_i] = count_steps(t, a, min_step_thresh);   % steps and cadence [steps, steps/min]

    if cadence_i < stride_model.cadence_range(1) || cadence_i > stride_model.cadence_range(2)   % outside training range?
        fprintf('  WARNING: trial %d cadence %.0f is outside the outdoor range [%.0f %.0f]; extrapolating.\n', ...
            i, cadence_i, stride_model.cadence_range);   % warn about extrapolation
    end

    stride_i = polyval(p, cadence_i);               % model stride length [m/step]
    dist_i = stride_i * cadence_i * duration_min;   % estimated distance [m]
    results(i,:) = [i cadence_i steps_i stride_i dist_i];   % store row
    fprintf('Trial %d: cadence %.0f steps/min, stride %.2f m, distance %.0f m\n', ...
        i, cadence_i, stride_i, dist_i);            % print result

    if plot_raw
        figure                                      % one figure per trial
        plot(t, a)                                  % raw magnitude vs time
        xlabel('Time (s)')                          % x label with units
        ylabel('Acceleration magnitude (g)')        % y label with units
        title(sprintf('Indoor Trial %d', i))        % title
    end
end

%% Output matrix of estimated distances
indoor_estimates = results(:,5);                    % estimated distances [m], accessible from Workspace

%% Comparison plot
if plot_compare
    figure                                          % new figure
    if isempty(actual_dist_m)
        bar(1:n_trials, indoor_estimates)           % estimates only
        legend('Estimated', 'Location', 'best')     % legend
    else
        bar(1:n_trials, [indoor_estimates(:) actual_dist_m(:)])   % estimates next to actual
        legend('Estimated', 'Actual (treadmill)', 'Location', 'best')   % legend
        err = 100*(indoor_estimates(:) - actual_dist_m(:))./actual_dist_m(:);   % percent error [%]
        fprintf('Mean absolute error: %.1f %%\n', mean(abs(err)));   % print average error
    end
    xlabel('Indoor trial')                          % x label
    ylabel('Distance (m)')                          % y label with units
    title('Estimated Indoor Distance by Trial')     % title
    grid on                                         % grid for readability
end

%% Local functions
function v = to_numeric(col)
    % Convert a table column (cell of strings or numeric) to a numeric column vector
    if iscell(col)                                  % strings from the Google sheet?
        v = str2double(col);                        % convert to numbers (NaN if blank)
    else
        v = double(col);                            % already numeric
    end
end

function [steps, cadence] = count_steps(t, a, min_thresh)
    % Count steps from acceleration magnitude using the same peak logic as Analyze_Freq
    a = a - mean(a);                                % remove gravity/DC offset [g]
    b = smoothdata(a, 'gaussian', 'SamplePoints', t);   % smooth the signal [g]
    [pks, ~] = findpeaks(b);                        % candidate step peaks [g]
    mean_pk = mean(findpeaks(pks));                 % typical peak height (peaks of peaks) [g]
    if isnan(mean_pk), mean_pk = mean(pks); end     % fallback if too few peaks
    pks = pks./mean_pk;                             % normalize peaks [unitless]

    [counts, edges] = histcounts(pks);              % histogram of peak heights
    if numel(counts) < 5                            % too few bins?
        [counts, edges] = histcounts(pks, 10);      % use more bins
    end
    [~, flocs] = findpeaks(counts);                 % histogram modes
    if isempty(flocs)
        thr = min_thresh;                           % no mode found; use minimum
    else
        thr = edges(1) + flocs(end)*(edges(2)-edges(1));   % threshold at last mode
    end
    thr = max(thr, min_thresh);                     % enforce minimum threshold

    steps = sum(pks > thr);                         % steps = peaks above threshold
    cadence = steps/((t(end)-t(1))/60);             % cadence [steps/min]
end
