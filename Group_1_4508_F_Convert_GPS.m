%% Convert GPS Function
%This script takes latitude and longitude data from degrees and may convert
%it to radians if ran with uinput=1; 
%This generates a distance based on GPS data. It is used in Analyze_time
%and Analyze_Frequency.
%It works for one trial at a time.
function [distance, v] = Group_1_4508_F_Convert_GPS(data,t_i,lat_i,long_i,i)
if nargin == 0 %if simply ran, mode = 1 for outdoor trials ran
    mode = 1;
    data = Group_1_4508_F_Load_data(mode);		%loads data if not available as var in workspace.
    t_i = 1:6:115; 
    lat_i = 2:6:116;
    long_i = 3:6:117;
end

    lat = data(:,lat_i(i));%latitude array from data lat_i from analzye time or freq
    long = data(:,long_i(i));%longitude array from data long_i from analzye time or freq
    time = data(:,t_i(i)); %time array from data t_i from analzye time or freq
    distance(1) = 0;

    for j = 2:length(lat) %all values of haversine.
        delta_dist = a2b(lat,long,(j-1),j,1); %The 1 at the end means put to radians (default what haversine uses)
        distance(j) = distance(j-1)+delta_dist; %assuming distance is in meters 
    end
    v = sum(distance)/(time(end)-time(1)); %average velocity (m/s) per trial 
%for modifying v, distance would need time to be based on the interval of
%time for time(idx) where idx = diff(distance ~=0) aka there's a defined
%interval of distance change.

    
    %% Calculate distance traveled using Haversine formula
    
    function distance = a2b(lat,long,start,stop,rad)
    
        if rad == 1
            lat1 = deg2rad(lat(start));
            long1 = deg2rad(long(start));
            lat2 = deg2rad(lat(stop));
            long2 = deg2rad(long(stop));
            
            val = (sin(((lat2-lat1)/2)).^2) + ((cos(lat1))*(cos(lat2))*(sin(((long2-long1)/2)).^2));
            distance = 6378137*2*atan2(sqrt(val),sqrt(1-val));
        else
            lat1 =  lat(start);
            long1 = long(start);
            lat2 =  lat(stop);
            long2 = long(stop);
        
            val = (sin(((lat2-lat1)/2)).^2) + ((cos(lat1))*(cos(lat2))*(sin(((long2-long1)/2)).^2));
            distance = 6378137*2*atan2(sqrt(val),sqrt(1-val));
        end
    end
end