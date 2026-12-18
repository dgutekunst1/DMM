classdef DMM7510_DVM_Ranges
    %UNTITLED Summary of this class goes here
    %   Detailed explanation goes here

    properties
        Name char
        Value double
        Resolution double
        ppmReading double
        ppmRange double
       

    end

    enumeration
        VD1 ('VD1',0.1,1e-8,12,9)
        V1 ('V1',1,1e-7,9,2)
        V10 ('V10',10,1e-6,9,12)
        V100 ('V100',100,1e-5,40,5)
        V1000 ('V1000',1000,1e-5,40,5)
    end 
    
    methods
        function obj = DMM7510_DVM_Ranges(name,value,res,rdg,rng)
            %UNTITLED Construct an instance of this class
            %   Detailed explanation goes here
            obj.Name = name;
            obj.Value = value;
            obj.Resolution = res;
            obj.ppmReading =rdg;
            obj.ppmRange = rng;
            
        end

        
    end
end