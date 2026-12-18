classdef FreqRange
    %UNTITLED3 Summary of this class goes here
    %   Detailed explanation goes here

    properties
        Index int8
        Min double
        Max double
    end   
    
    
    enumeration
        A (1,3, 5)
        B (2,5,10)
        C (3,10, 20e3)
        D (4,20e3, 50e3)
       E (5, 50e3 ,100e3)
        F (6, 100e3, 300e3)
    end

    methods
        function obj = FreqRange (index, min, max)
            obj.Index = index;
            obj.Min = min;
            obj.Max = max;
        end

                    
    end

    methods (Static)
        % Static method to find the matching range for a given frequency
        function selectedBand = findRange(freq)
            allBands = enumeration('FreqRange');
            selectedBand = [];
            
            for i = 1:numel(allBands)
                if freq >= allBands(i).Min && freq <= allBands(i).Max
                    selectedBand = allBands(i);
                    break;
                end
            end
            
            if isempty(selectedBand)
                warning('Frequency %.2f Hz is out of range for all defined bands.', freq);
            end
        end
    end

   
end