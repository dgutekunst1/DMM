classdef clsDMM7510_DVM_AC  < clsDMM7510
    %UNTITLED Summary of this class goes here
    %   Detailed explanation goes here

    properties
        Range AC_TestConfig
        Bandwidth clsBandwidth
    end

    methods
        function obj = clsDMM7510_DVM_AC()
            %UNTITLED Construct an instance of this class
            %   Detailed explanation goes here
            obj@clsDMM7510 (DMM_Functions.VOLTAC) ;
        end

        function  unc = CalculateUncertainty(obj,Value)
            %METHOD1 Summary of this method goes here

            index = FreqRange.findRange(Value).Index;
            %   Detailed explanation goes here
            percReading = obj.Range.percReading(index) * Value *1e-2;
            percRange = obj.Range.percRange(index) *obj.Range.Value(index) *1E-2;
            Tol =percReading +percRange;
            k= obj.k;
            unc = Tol/k;
       end
    end
end