%% Pickering 40-575A Simscape Model and M-Script Test Harness Generator
% This script programmatically creates a clean, subsystem-based Simscape Electrical
% model of the Pickering 40-575A 84x4 BRIC PXI matrix, alongside a standalone
% M-Script test harness to sequence and validate matrix configurations.

clear;
close_system('Pickering_40_575A_Clean_Simscape', 0);

%% 1. Model Creation Parameters
modelName = 'Pickering_40_575A_Clean_Simscape';
new_system(modelName);
open_system(modelName);

numRows = 84;
numCols = 4;

% Setup basic layout anchors
solverX = 100; solverY = 100;
refX = 100; refY = 250;

% Add Solver Configuration and Electrical Reference
add_block('nesl_utility/Solver Configuration', [modelName, '/Solver_Config'], 'Position', [solverX, solverY, solverX+40, solverY+40]);
add_block('fl_lib/Electrical/Electrical Elements/Electrical Reference', [modelName, '/Elec_Ref'], 'Position', [refX, refY, refX+40, refY+40]);

% Create a dummy physical connection to anchor the solver globally
add_line(modelName, 'Elec_Ref/LConn 1', 'Solver_Config/RConn 1', 'autorouting', 'on');

%% 2. Generate Column Subsystems
for colIdx = 1:numCols
    subsysName = sprintf('Column_%d_Subsystem', colIdx);
    subsysPath = [modelName, '/', subsysName];
    
    % Position subsystem blocks cleanly in a row
    subX = 300 + (colIdx-1)*250;
    subY = 100;
    add_block('built-in/Subsystem', subsysPath, 'Position', [subX, subY, subX+150, subY+300]);
    
    % Internal Subsystem Generation
    % Add the Column Output physical port
    colPortPath = [subsysPath, '/Col_Out'];
    add_block('nesl_utility/Connection Port', colPortPath, 'Position', [100, 30, 130, 50]);
    set_param(colPortPath, 'Side', 'Right', 'Port', '1');

    gndPortPath = [subsysPath,'/GND'];
    add_block('nesl_utility/Connection Port', gndPortPath, 'Position', [100, 30, 130, 50]);
    
    % Add Gating Input port for the 84 control lines
    gatePortPath = [subsysPath, '/Gate_Vector'];
    add_block('built-in/Inport', gatePortPath, 'Position', [30, 150, 50, 170]);
    
    elecRefPath = [subsysPath, '/ElecRef'];
    add_block('fl_lib/Electrical/Electrical Elements/Electrical Reference', elecRefPath, 'Position', [30, 150, 50, 170]);



    
    % Demux to split the 84-element gating vector into individual lines
    demuxPath = [subsysPath, '/Demux'];
    add_block('built-in/Demux', demuxPath, 'Position', [100, 100, 110, 800]);
    set_param(demuxPath, 'Outputs', num2str(numRows));
    add_line(subsysPath, 'Gate_Vector/1', 'Demux/1', 'autorouting', 'on');
    
    for rowIdx = 1:numRows
        % Calculate vertical offsets for clean grid layout inside subsystem
        vOffset = 100 + (rowIdx-1)*60;
        
        % 84 Physical Row ports on the left side
        rowPortPath = sprintf('%s/Row_%d', subsysPath, rowIdx);
        add_block('nesl_utility/Connection Port', rowPortPath, 'Position', [30, vOffset, 50, vOffset+20]);
        set_param(rowPortPath, 'Side', 'Left', 'Port', num2str(rowIdx+1)); % Port 1 is Col_Out
        
        % Physical Ideal Switch
        switchPath = sprintf('%s/Switch_%d', subsysPath, rowIdx);
        add_block('fl_lib/Electrical/Electrical Elements/Switch', switchPath, 'Position', [250, vOffset, 290, vOffset+40]);
        
        % Simulink to PS Converter to convert logic signals to physical signals
        psConvPath = sprintf('%s/PS_Conv_%d', subsysPath, rowIdx);
        add_block('nesl_utility/Simulink-PS Converter', psConvPath, 'Position', [170, vOffset, 200, vOffset+20]);
        
        % Connect Demux -> PS Converter -> Switch Gating Port
        add_line(subsysPath, sprintf('Demux/%d', rowIdx), sprintf('PS_Conv_%d/1', rowIdx), 'autorouting', 'on');
        add_line(subsysPath, sprintf('PS_Conv_%d/RConn 1', rowIdx), sprintf('Switch_%d/RConn 1', rowIdx), 'autorouting', 'on');
        
        % Connect physical Row Port to Switch terminal positive (p)
        add_line(subsysPath, sprintf('Row_%d/RConn 1', rowIdx), sprintf('Switch_%d/LConn 1', rowIdx), 'autorouting', 'on');
        
        % Connect Switch terminal negative (n) to the common Column Output line
        add_line(subsysPath, sprintf('Switch_%d/RConn 2', rowIdx), 'Col_Out/RConn 1', 'autorouting', 'on');
    end
    
    % Close internal subsystem view
    close_system(subsysPath);
    
    %% 3. Wire Top-Level External Control Interfaces
    % Add external logic source for the Column Vector
    vecSourcePath = sprintf('%s/Control_Vector_Col%d', modelName, colIdx);
    add_block('built-in/Constant', vecSourcePath, 'Position', [subX-180, subY+130, subX-100, subY+170]);
    % Set placeholder initialization matrix array (84 zeros)
    set_param(vecSourcePath, 'Value', sprintf('zeros(%d, 1)', numRows));
    
    % Connect logic vector source straight to Column Subsystem
    add_line(modelName, sprintf('Control_Vector_Col%d/1', colIdx), sprintf('%s/1', subsysName), 'autorouting', 'on');
    
    % Tie Column Subsystem physical ground networks down to the global reference
    % add_line(modelName, sprintf('%s/GND', subsysName), 'Solver_Config/RConn 1', 'autorouting', 'on');
end

% Auto-arrange layout paths nicely and save
set_param(modelName, 'ZoomFactor', 'FitSystem');
save_system(modelName);
fprintf('Successfully generated subsystem-based model: %%s.slx\n', modelName);

%% =========================================================================
%% 4. Standalone M-Script Test Harness Initialization
%% =========================================================================
% Below is a generated script example that maps onto the created workspace model.
% To sequence matrix crosspoints dynamically, copy or execute the logic below.

%% Test Harness Execution Loop Example
%{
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
%}
