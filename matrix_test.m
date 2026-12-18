 % Configure execution timing parameters
    simTime = 10.0;
    set_param('Pickering_40_575A_Clean_Simscape', 'StopTime', num2str(simTime));

    % Define programmatic crosspoint connections
    % Grid matrix: Rows (1-84) x Columns (1-4)
    % 1 = Closed/Connected, 0 = Open/Disconnected
    col1_profile = zeros(84, 1);
    col2_profile = zeros(84, 1);
    col3_profile = zeros(84, 1);
    col4_profile = zeros(84, 1);

    % Connect Row 5 and 12 directly to Column 1
    col1_profile(5) = 1;
    col1_profile(12) = 1;

    % Connect Row 84 to Column 4
    col4_profile(84) = 1;

    % Inject dynamic connection parameters into active workspace blocks
    set_param('Pickering_40_575A_Clean_Simscape/Control_Vector_Col1', 'Value', 'col1_profile');
    set_param('Pickering_40_575A_Clean_Simscape/Control_Vector_Col2', 'Value', 'col2_profile');
    set_param('Pickering_40_575A_Clean_Simscape/Control_Vector_Col3', 'Value', 'col3_profile');
    set_param('Pickering_40_575A_Clean_Simscape/Control_Vector_Col4', 'Value', 'col4_profile');

    % Execute the structural simulation and collect diagnostic results
    simOut = sim('Pickering_40_575A_Clean_Simscape');
    disp('Simscape simulation executed successfully.');