classdef DMM7510_Cur_Ranges   <handle
    %UNTITLED3 Summary of this class goes here
    %   Detailed explanation goes here

    properties
        Name char
        Value double
        Resolution double
        ppmReading double
        ppmRange double
    end

    enumeration
        A10u
        A100u
        A1m
        A10m
        A100m
        A1
        A3
    end    

      
    methods (Static)
        function  loadFromTable(tbl)
                %UNTITLED3 Construct an instance of this class
                %   Detailed explanation goes here
                for i=1:height(tbl)
                    
                   enumName =char(tbl.Properties.RowNames{i});
    
                    try
                    enumMember = DMM7510_Cur_Ranges.(enumName);
                    enumMember.Name = enumName;
                    enumMember.Value = tbl.Range(i);
                    enumMember.Resolution = tbl.Resolution(i);
                    enumMember.ppmReading = tbl.ppmRDG(i);
                    enumMember.ppmRange = tbl.ppmRNG(i);
                    catch
                        warning('No matching enum member found for row : %s',enumName)
                    end
                end
          end
    
     end
end