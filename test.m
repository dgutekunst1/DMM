% Define time vectors (0 to 2 seconds)
t = [0; 0.5; 1.0; 1.5; 2.0];

% Row selection over time (84 rows x 5 time steps)
% Example: Close row 1 at t=0.5, row 2 at t=1.0, row 84 at t=1.5
col1_data = zeros(4, 5);
col1_data(1, 2) = 1; % Close Row 1 at step 2
col1_data(2, 3) = 1; % Close Row 2 at step 3
col1_data(3, 4) = 1; % Close Row 84 at step 4

% Pack into timeseries arrays for Simulink From Workspace blocks
ts_in = timeseries(col1_data', t);
% ts_col2 = timeseries(zeros(5, 84), t);
% ts_col3 = timeseries(zeros(5, 84), t);
% ts_col4 = timeseries(zeros(5, 84), t);

% Execute model
simOut = sim('Pickering_40_575A_Sensors_Simscape');