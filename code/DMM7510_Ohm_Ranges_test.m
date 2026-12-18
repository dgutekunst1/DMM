classdef DMM7510_Ohm_Ranges_test   <handle
    %UNTITLED3 Summary of this class goes here
    %   Detailed explanation goes here

    properties
        Name char
        Value double
        Resolution double
        Current double
        ppmReading double
        ppmRange double
    end

    enumeration
        Ohm1
        Ohm10
        Ohm100
        Ohm1K
        Ohm10K
        Ohm100K
        Ohm1M
    end    

    methods
        function obj = DMM7510_Ohm_Ranges_test(table)
            DMM7510_Ohm_Ranges_test.loadFromTable(table);
        end
    end

    
    
    methods (Static)
        function  loadFromTable(tbl)
            %UNTITLED3 Construct an instance of this class
            %   Detailed explanation goes here
            for i=1:height(tbl)
                
               enumName =char(tbl.Properties.RowNames{i});

                try
                    enumMember = DMM7510_Ohm_Ranges.(enumName);
                    enumMember.Name = enumName;
                    enumMember.Value = tbl.Range{i};
                    enumMember.Resolution = tbl.Resolution{i};
                    enumMember.Current= tbl.Current{i};
                    enumMember.ppmReading = tbl.ppmRDG{i};
                    enumMember.ppmRange = tbl.ppmRNG{i};
                catch
                    warning('No matching enum member found for row : %s',enumName)
                end
            end

        end

        
    end
end