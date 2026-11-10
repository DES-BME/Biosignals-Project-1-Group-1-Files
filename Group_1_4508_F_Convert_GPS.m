%% Convert GPS Function
%This script takes latitude and longitude data from degrees and may convert
%it to radians if ran with uinput=1; 
%This generates a distance based on GPS data. It is used in Analyze_time
%and Analyze_Frequency.
%It works for one trial at a time.
function [distance, seg_i] = Group_1_4508_F_Convert_GPS(data,t_i,lat_i,long_i)
    i_size = length(t_i);
    for i = 1:i_size
        lat = data(:,lat_i(i));%latitude array from data lat_i from analyze time or freq
        long = data(:,long_i(i));%longitude array from data long_i from analyze time or freq
        distance(1) = 0;
    
        for j = 2:length(lat) %all values of haversine.
            delta_dist = a2b(lat,long,(j-1),j,1); %The 1 at the end means put to radians (default what haversine uses)
            distance(j) = distance(j-1)+delta_dist; %assuming distance is in meters 
                if delta_dist > 0 %if + GPS change, indicates GPS segment for analyze_time
                    t_seg_i = j; %writes the index the increase occurred.
                end
                seg_i(i) = t_seg_i; %writes to array for use in build_models;
        end
        
    %for modifying v, distance would need time to be based on the interval of
    %time for time(idx) where idx = diff(distance ~=0) aka there's a defined
    %interval of distance change.
    end
    
    %% Functions; Calculate distance traveled using Haversine formula
    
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
        
            val = (sind(((lat2-lat1)/2)).^2) + ((cosd(lat1))*(cosd(lat2))*(sind(((long2-long1)/2)).^2));
            distance = 6378137*2*atan2(deg2rad(sqrt(val)),deg2rad(sqrt(1-val)));
        end
    end
end