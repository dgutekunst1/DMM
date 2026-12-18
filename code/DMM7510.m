classdef DMM7510
    %UNTITLED2 Summary of this class goes here
    %   Detailed explanation goes here

    properties
        Range DMM7510_DVM_Ranges
        Aperture double = 1/60
        ADCSampleTime = .001
    end

    methods
        % % % % function obj = untitled2(inputArg1,inputArg2)
        % % % %     %UNTITLED2 Construct an instance of this class
        % % % %     %   Detailed explanation goes here
        % % % %     obj.Property1 = inputArg1 + inputArg2;
        % % % % end

        function unc = intCounts(obj)
            %METHOD1 Summary of this method goes here
            %   Detailed explanation goes here
            unc = round(obj.Aperture/obj.ADCSampleTime);
        end
    end
end