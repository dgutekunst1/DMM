classdef clsDMM7510  
    %UNTITLED2 Summary of this class goes here
    %   Detailed explanation goes here
    
   
       
    
    
    properties
        func DMM_Functions
        Aperture double = 1/60
        SampleRate = 1000
        NPLC double =1 
        k double =2;
    end

    methods
        % % % % function obj = untitled2(inputArg1,inputArg2)
        % % % %     %UNTITLED2 Construct an instance of this class
        % % % %     %   Detailed explanation goes here
        % % % %     obj.Property1 = inputArg1 + inputArg2;
        % % % % end
        
        function obj = clsDMM7510(FUNC)   
            arguments
                FUNC (1,1 )DMM_Functions
            end

            obj.func = FUNC;
        end
               
        
        function unc = intCounts(obj)
            %METHOD1 Summary of this method goes here
            %   Detailed explanation goes here
            unc = round(obj.Aperture * obj.SampleRate);
        end
        
        function obj = setNPLC(obj,NPLC)
            obj.NPLC = NPLC;
            aperture = NPLC/60;
            obj.setAperture(aperture);
        end

        function obj = setAperture(obj,Aperture)
            
            if Aperture <= 1/obj.SampleRate
                obj.Aperture = Aperture;
            else
                obj.Aperture = 1/obj.SampleRate;
            end

            obj.NPLC  = obj.Aperture *60 ;

        end
    end

    methods (Static)
        function obj = createInstance(FUNC)
            arguments
                FUNC (1,1 )DMM_Functions
            end

            switch FUNC
                case 'VOLT'
                    obj = clsDMM7510_DVM();
                % % case 'VOLTAC'
                % %     obj = clsDMM7510_DVM_AC();
                case 'CURR'
                    obj = clsDMM7510_CUR();
                % % case 'CURRAC'
                % %     obj = clsDMM7510_CUR_AC();
                case 'FRES'
                    obj = clsDMM7510_Ohm();
                % % % % case 'RES'
                % % % %     obj = clsDMM7510_2O();
                % % % % case 'PER'
                % % % %     obj = clsDMM7510_PER();
                % % % % case 'FREQ'
                % % % %     obj = clsDMM7510_FREQ();
                otherwise
                    obj = clsDMM7510();
            end
        end
    end


    
end