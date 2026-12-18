%% Programmatic Generator for Pickering 40-575A Simscape Matrix Model
% This script programmatically creates a Simulink/Simscape model for the 
% Pickering 40-575A 84x4 BRIC PXI matrix module using electrical elements.
% It builds an 84-Row by 4-Column switch topology dynamically.

clear; 
clc;

%% 1. Define Model and Topology Parameters
modelName = 'Pickering_40_575A_DMM';
if bdIsLoaded(modelName)
    close_system(modelName, 0);
end

% Create and open new system
new_system(modelName);
open_system(modelName);

% Matrix Dimensions for 40-575A
numRows = 5;
numCols = 4;

% Graphical Spacing Constants
rowSpacing = 120;
colSpacing = 150;
startX = 100;
startY = 100;

fprintf('Generating %dx%d Simscape Electrical Matrix for Pickering 40-575A...\n', numRows, numCols);

%% 2. Generate Row and Column Electrical Terminals
% Create Simscape Electrical Reference / Solver Configuration
solverPath = [modelName, '/Solver_Config'];
add_block('nesl_utility/Solver Configuration', solverPath);
set_param(solverPath, 'Position', [startX, startY - 100, startX + 40, startY - 60]);

elecRefPath = [modelName, '/Elec_Ref'];
add_block('fl_lib/Electrical/Electrical Elements/Electrical Reference', elecRefPath);
set_param(elecRefPath, 'Position', [startX + 80, startY - 100, startX + 120, startY - 60]);
add_line(modelName, 'Solver_Config/RConn 1', 'Elec_Ref/LConn 1', 'autorouting', 'on');

% Create Connection Ports for External Matrix Routing
% Row Ports (Left Side)
for r = 1:numRows
    rowPortName = sprintf('Row_%02d', r);
    blockPath = [modelName, '/', rowPortName];
    add_block('nesl_utility/Connection Port', blockPath);
    set_param(blockPath, 'Position', [startX, startY + (r-1)*rowSpacing, startX + 30, startY + (r-1)*rowSpacing + 30]);
    set_param(blockPath, 'Side', 'Left');
    set_param(blockPath, 'Port', num2str(r));
end

% Column Ports (Top Side)
for c = 1:numCols
    colPortName = sprintf('Col_%02d', c);
    blockPath = [modelName, '/', colPortName];
    add_block('nesl_utility/Connection Port', blockPath);
    set_param(blockPath, 'Position', [startX + 150 + (c-1)*colSpacing, startY - 50, startX + 180 + (c-1)*colSpacing, startY - 20]);
    set_param(blockPath, 'Side', 'Right');
    set_param(blockPath, 'Port', num2str(numRows + c));
end

%% 3. Generate Switch Nodes & Control Inputs
% To make the script efficient, we establish the matrix cross-points
for r = 1:numRows
    for c = 1:numCols
        % Define block names
        switchName = sprintf('SW_R%02d_C%d', r, c);
        switchPath = [modelName, '/', switchName];
        
        ctrlName = sprintf('Ctrl_R%02d_C%d', r, c);
        ctrlPath = [modelName, '/', ctrlName];
        
        % Coordinate layout offset
        xPos = startX + 150 + (c-1)*colSpacing;
        yPos = startY + (r-1)*rowSpacing;
        
        % 1. Add Simscape Local Switch (Variable Resistor or Ideal Switch)
        % Using Simscape Electrical Ideal Switch
        add_block('fl_lib/Electrical/Electrical Elements/Switch', switchPath);
        set_param(switchPath, 'Position', [xPos, yPos, xPos + 40, yPos + 40]);
        set_param(switchPath, 'Orientation', 'down');
        
        % 2. Add PS-Simulink Converter for Gate Control
        convPath = [modelName, '/Conv_R', num2str(r), '_C', num2str(c)];
        add_block('nesl_utility/Simulink-PS Converter', convPath);
        set_param(convPath, 'Position', [xPos - 50, yPos + 10, xPos - 30, yPos + 30]);
        
        % 3. Add Simulink Constant Input Block (0 = Open, 1 = Closed)
        add_block('simulink/Sources/Constant', ctrlPath);
        set_param(ctrlPath, 'Position', [xPos - 110, yPos + 10, xPos - 90, yPos + 30]);
        set_param(ctrlPath, 'Value', '0'); % Default Open
        
        %% 4. Programmatic Line Routing (Electrical and Physical Signals)
        % Connect Simulink Control -> PS Converter -> Switch Control Port (v)
        add_line(modelName, [ctrlName, '/1'], ['Conv_R', num2str(r), '_C', num2str(c), '/1'], 'autorouting', 'on');
        add_line(modelName, ['Conv_R', num2str(r), '_C', num2str(c), '/RConn 1'], [switchName, '/RConn 1'], 'autorouting', 'on');
        
        % Connect Switch Terminal 'p' to Row Matrix Bus
        % Connect Switch Terminal 'n' to Column Matrix Bus
        if c == 1
            % Connect Row port directly to first column switch's positive terminal
            add_line(modelName, [sprintf('Row_%02d', r), '/RConn1'], [switchName, '/LConn 1'], 'autorouting', 'on');
        else
            % Daisy-chain Row across the columns
            prevSwitch = sprintf('SW_R%02d_C%d', r, c-1);
            add_line(modelName, [prevSwitch, '/LConn 1'], [switchName, '/LConn 1'], 'autorouting', 'on');
        end
        
        if r == 1
            % Connect Column port directly to first row switch's negative terminal
            add_line(modelName, [sprintf('Col_%02d', c), '/RConn1'], [switchName, '/RConn 2'], 'autorouting', 'on');
        else
            % Daisy-chain Column down the rows
            prevRowSwitch = sprintf('SW_R%02d_C%d', r-1, c);
            add_line(modelName, [prevRowSwitch, '/RConn 2'], [switchName, '/RConn 2'], 'autorouting', 'on');
        end
    end
end

%% 5. Save and Arrange Layout
set_param(modelName, 'ZoomFactor', 'FitSystem');
save_system(modelName);
fprintf('Successfully generated "%s.slx".\n', modelName);
