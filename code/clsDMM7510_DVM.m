classdef clsDMM7510_DVM  < clsDMM7510
    %UNTITLED Summary of this class goes here
    %   Detailed explanation goes here

    properties
        Range DMM7510_DVM_Ranges
    end

    methods
        function obj = clsDMM7510_DVM()
            %UNTITLED Construct an instance of this class
            %   Detailed explanation goes here
            obj@clsDMM7510 (DMM_Functions.VOLT) ;
        end

        function  unc = CalculateUncertainty(obj,Value)
            %METHOD1 Summary of this method goes here
            %   Detailed explanation goes here
            ppmReading =obj.Range.ppmReading * Value *1e-6;
            ppmRange = obj.Range.ppmRange *obj.Range.Value *1E-6;
            Tol =ppmReading +ppmRange;
            k=2;
            unc = Tol/k;
       end
    end
end