% Programmatic Generator for Pickering 40-575A Simscape Matrix with Subsystems & Sensors
% Generates a clean 84x4 physical matrix model with Timeseries Inputs and Inline Sensors

% =========================================================================
% TEST HARNESS EXECUTION LOOP EXAMPLE (Copy-paste to run simulation)
% =========================================================================
% % Define time vectors (0 to 2 seconds)
% t = [0; 0.5; 1.0; 1.5; 2.0];
% 
% % Row selection over time (84 rows x 5 time steps)
% % Example: Close row 1 at t=0.5, row 2 at t=1.0, row 84 at t=1.5
% col1_data = zeros(84, 5);
% col1_data(1, 2) = 1; % Close Row 1 at step 2
% col1_data(2, 3) = 1; % Close Row 2 at step 3
% col1_data(84, 4) = 1; % Close Row 84 at step 4
% 
% % Pack into timeseries arrays for Simulink From Workspace blocks
% ts_col1 = timeseries(col1_data', t);
% ts_col2 = timeseries(zeros(5, 84), t);
% ts_col3 = timeseries(zeros(5, 84), t);
% ts_col4 = timeseries(zeros(5, 84), t);
% 
% % Execute model
% simOut = sim('Pickering_40_575A_Sensors_Simscape');
% =========================================================================

modelName = 'Pickering_40_575A_Sensors_Simscape';

% Reset / clean environment
if bdIsLoaded(modelName)
    close_system(modelName, 0);
end
new_system(modelName);
open_system(modelName);

% Set model parameters
set_param(modelName, 'Solver', 'daessc');
% set_param(modelName, 'SimscapeLogType', 'all');

% Top Level Coordinates Layout Config
x_start = 100;
y_start = 100;
subsystem_width = 160;
subsystem_height = 120;
spacing_x = 250;

% 1. Add Environment and Utility Blocks
add_block('nesl_utility/Solver Configuration', [modelName '/Solver_Config'], 'Position', [100, 30, 140, 70]);
add_block('fl_lib/Electrical/Electrical Elements/Electrical Reference', [modelName '/Electrical_Ref'], 'Position', [180, 45, 210, 75]);
add_line(modelName, 'Electrical_Ref/LConn 1', 'Solver_Config/RConn1', 'autorouting', 'on');

% Loop through the 4 hardware columns
for col = 1:4
    col_name = sprintf('Column_%d', col);
    subsys_path = [modelName '/' col_name];
    
    % Position top-level subsystem blocks
    pos_x = x_start + (col-1) * spacing_x;
    pos_y = y_start + 150;
    set_param(add_block('built-in/Subsystem', subsys_path), 'Position', [pos_x, pos_y, pos_x + subsystem_width, pos_y + subsystem_height]);
    
    % --- POPULATE INTERNAL SUBSYSTEM ARCHITECTURE ---
    % Add timeseries data entry hooks inside the subsystem boundary
    add_block('built-in/Inport', [subsys_path '/Gating_Vector'], 'Position', [40, 100, 70, 114], 'Port', '1');
    add_block('built-in/Demux', [subsys_path '/Demux_84'], 'Position', [120, 20, 130, 1000]);
    set_param([subsys_path '/Demux_84'], 'Outputs', '84');
    add_line(subsys_path, 'Gating_Vector/1', 'Demux_84/1');
    
    % Instantiate 84 physical terminal interface ports
    for row = 1:84
        port_name = sprintf('Row_%d', row);
        add_block('nesl_utility/Connection Port', [subsys_path '/' port_name], 'Position', [40, row*30 + 10, 70, row*30 + 25], 'Port', num2str(row+1), 'Side', 'Left');
    end
    
    % Column high-power terminal port boundary
    add_block('nesl_utility/Connection Port', [subsys_path '/Column_Out'], 'Position', [600, 100, 630, 115], 'Port', '1', 'Side', 'Right');
    
    % Drop internal physical switches and control linkages
    for row = 1:84
        sw_name = sprintf('Switch_%d', row);
        conv_name = sprintf('PS_Conv_%d', row);
        
        sw_pos = [350, row*30, 390, row*30 + 40];
        conv_pos = [220, row*30 + 10, 260, row*30 + 30];
        
        add_block('fl_lib/Electrical/Electrical Elements/Switch', [subsys_path '/' sw_name], 'Position', sw_pos);
        add_block('nesl_utility/Simulink-PS Converter', [subsys_path '/' conv_name], 'Position', conv_pos);
        
        % Connect logic gating signal array
        add_line(subsys_path, sprintf('Demux_84/%d', row), [conv_name '/1']);
        add_line(subsys_path, [conv_name '/RConn 1'], [sw_name '/RConn 1']);
        
        % Tie rows across the backplane structure
        add_line(subsys_path, sprintf('Row_%d/RConn 1', row), [sw_name '/LConn 1']);
        
        % Bus the common column nodes together cleanly
        if row == 1
            add_line(subsys_path, [sw_name '/RConn 2'], 'Column_Out/RConn 1');
        else
            add_line(subsys_path, [sw_name '/RConn 2'], sprintf('Switch_1/RConn 2'));
        end
    end
    
    % --- TOP LEVEL EXTERNAL HOOKS & DIAGNOSTIC SENSORS ---
    % 1. Timeseries signal tracking source blocks
    ts_src = sprintf('TS_Source_Col%d', col);
    add_block('built-in/FromWorkspace', [modelName '/' ts_src], 'Position', [pos_x - 30, y_start, pos_x + 70, y_start + 30]);
    set_param([modelName '/' ts_src], 'VariableName', sprintf('ts_col%d', col));
    add_line(modelName, [ts_src '/1'], [col_name '/1']);
    
    % 2. Inline Current Sensor Integration
    i_sens = sprintf('Current_Sensor_Col%d', col);
    add_block('fl_lib/Electrical/Electrical Sensors/Current Sensor', [modelName '/' i_sens], 'Position', [pos_x + 50, y_start + 350, pos_x + 90, y_start + 390]);
    
    % 3. Parallel Voltage Sensor Integration
    v_sens = sprintf('Voltage_Sensor_Col%d', col);
    add_block('fl_lib/Electrical/Electrical Sensors/Voltage Sensor', [modelName '/' v_sens], 'Position', [pos_x + 150, y_start + 350, pos_x + 190, y_start + 390]);
    
    % 4. PS-Simulink Converters and Scope monitors
    i_ps2sim = sprintf('I_PS2Sim_Col%d', col);
    v_ps2sim = sprintf('V_PS2Sim_Col%d', col);
    scope_block = sprintf('Scope_Col%d', col);
    
    add_block('nesl_utility/PS-Simulink Converter', [modelName '/' i_ps2sim], 'Position', [pos_x + 45, y_start + 430, pos_x + 75, y_start + 450]);
    add_block('nesl_utility/PS-Simulink Converter', [modelName '/' v_ps2sim], 'Position', [pos_x + 145, y_start + 430, pos_x + 175, y_start + 450]);
    add_block('built-in/Scope', [modelName '/' scope_block], 'Position', [pos_x + 90, y_start + 490, pos_x + 130, y_start + 530]);
    set_param([modelName '/' scope_block], 'NumInputPorts', '2');
    
    % 5. Link Sensor Terminals and Outputs
    add_line(modelName, [col_name '/1'], [i_sens '/LConn 1']);
    add_line(modelName, [i_sens '/RConn 1'], [i_ps2sim '/1']);
    add_line(modelName, [v_sens '/Rconn 1'], [v_ps2sim '/1']);
    add_line(modelName, [i_ps2sim '/1'], [scope_block '/1']);
    add_line(modelName, [v_ps2sim '/1'], [scope_block '/2']);
    
    % Connect Solver configuration to circuit paths
    if col == 1
        add_line(modelName, [col_name '/1'], 'Solver_Config/R');
    end
end

save_system(modelName);
disp('Programmatic creation of Pickering 40-575A Matrix with Timeseries & Sensors complete.');
