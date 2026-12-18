classdef DMM7510_DVM_Ranges_AC
    %UNTITLED Summary of this class goes here
    %   Detailed explanation goes here

    properties
        
        Value double
        Resolution double
        percReading double
        percRange double
        
    
       

    end

    enumeration
        VD1 
        V1 
        V10 
        V100 
        V700 
    end 
    
    % % % methods (Static)
    % % %     function  loadFromTable(tbl)
    % % %         %UNTITLED3 Construct an instance of this class
    % % %         %   Detailed explanation goes here
    % % %         allBands = enumeration ('FreqRange');
    % % %         selectedBand = [];
    % % % 
    % % % 
    % % %         for i=1:numel(allBands)
    % % % 
    % % %            enumMember = allBands(i);
    % % % 
    % % % 
    % % %                 % % % enumMember = DMM7510_Cur_Ranges.(enumName);
    % % %                 % % enumMember.Name = enumName;
    % % %                 enumMember.Value = tbl(i,:,1);
    % % %                 enumMember.Resolution = tbl(i,:,2);
    % % %                 enumMember.percReading = tbl(i,:,3);
    % % %                 enumMember.percRange = tbl(i,:,4);
    % % % 
    % % % 
    % % % 
    % % %         end
    % % % 
    % % %     end


    end
end