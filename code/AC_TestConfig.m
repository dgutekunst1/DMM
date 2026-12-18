classdef AC_TestConfig
    properties
        Name char
        Value (1,6) double
        Resolution (1,6) double
        percReading (1,6) double
        percRange (1,6) double
    end
    
    methods (Static)
        function configMap = loadFromTable(tbl)
            names = {'VD1', 'V1', 'V10', 'V100', 'V700'};
            configMap = containers.Map();
            
            for i = 1:length(names)
                obj = AC_TestConfig();
                obj.Name = names{i};
                obj.Value = tbl(i,:,1);
                obj.Resolution = tbl(i,:,2);
                obj.percReading = tbl(i,:,3);
                obj.percRange = tbl(i,:,4);
                
                % Store in a map for easy lookup by name
                configMap(names{i}) = obj;
            end
        end
    end
end