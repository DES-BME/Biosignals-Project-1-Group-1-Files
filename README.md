# Biosignals-Project-1-Group-1-Files
This is the accelerometer spreadsheet project for Biosignals, this takes raw time, x,y,z, and latitude and longitude data and processes them to create distance measurements

I'm new to github, a push request is for code review with teammate

The overall progress:
mode = 1 (outdoor trials)
load_data > analysis Time/Freq & Convert_GPS > Build Models > 
mode = 2
load_data> analysis Time/Freq > Estimate Indoors

the Gui is available but optional to use.

the process for decision making follows this outline for the scripts:

load_data
-input: mode = 1 or mode = 2
-outputs: data (variables from each trial)

analyze_time
-input: none OR data 
-output: cadence_time

