function paramTable = slddToTable(dictionaryPath)
    % SLDDINFOTOTABLE Reads all parameters/variables from a Simulink Data Dictionary 
    % and returns them as a MATLAB table.
    %
    % Inputs:
    %   dictionaryPath - String containing the filename or path of the .sldd file (e.g., 'myModelData.sldd')
    %
    % Output:
    %   paramTable     - A MATLAB table containing Name, Value, Class, Unit, and Description.

    % Validate input file exists
    if ~isfile(dictionaryPath)
        error('The specified Simulink Data Dictionary file does not exist: %s', dictionaryPath);
    end

    % Open the Simulink Data Dictionary
    ddObj = Simulink.data.dictionary.open(dictionaryPath);
    
    % Ensure the dictionary is closed properly even if an error occurs
    cleanupObj = onCleanup(@() close(ddObj));

    % Access the 'Design Data' section
    sectionObj = getSection(ddObj, 'Design Data');
    
    % Find all entries within the section
    entries = find(sectionObj);
    
    % Initialize storage cell arrays
    names       = cell(numel(entries), 1);
    values      = cell(numel(entries), 1);
    dataClasses = cell(numel(entries), 1);
    units       = cell(numel(entries), 1);
    descriptions= cell(numel(entries), 1);
    
    % Loop through each entry and extract properties
    for i = 1:numel(entries)
        entry = entries(i);
        names{i} = entry.Name;
        
        % Get the underlying value stored in the entry
        val = get(entry, 'Value');
        
        % Check if the entry is a Simulink.Parameter object or a standard MATLAB variable
        if isa(val, 'Simulink.Parameter')
            values{i}       = val.Value;
            dataClasses{i}  = class(val.Value);
            units{i}        = val.Unit;
            descriptions{i} = val.Description;
        else
            values{i}       = val;
            dataClasses{i}  = class(val);
            units{i}        = '';
            descriptions{i} = '';
        end
    end
    
    % Construct the MATLAB table
    paramTable = table(names, values, dataClasses, units, descriptions, ...
        'VariableNames', {'Name', 'Value', 'Class', 'Unit', 'Description'});
    
    disp(['Successfully extracted ', num2str(height(paramTable)), ' parameters from: ', dictionaryPath]);
end