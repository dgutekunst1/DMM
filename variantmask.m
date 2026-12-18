% 1. Define block names (Replace 'TopModelName' with your actual model name)
modelName = 'TopModelName';
sysBlock1 = [modelName, '/VariantSubsystemInstance1'];
sysBlock2 = [modelName, '/VariantSubsystemInstance2'];

% 2. Create the Mask on the first instance
maskObj = Simulink.Mask.create(sysBlock1);

% 3. Add an Edit parameter to the Mask for local control
paramObj = maskObj.addParameter('Type', 'edit', 'Name', 'InstanceChoice', 'Prompt', 'Select Variant Choice (1 or 2):');

% 4. Set the variant control expressions inside the subsystem choices
% Assumes internal choices are named 'VariantSubsystem1' and 'VariantSubsystem2'
set_param([sysBlock1 '/VariantSubsystem1'], 'VariantControl', 'InstanceChoice == 1');
set_param([sysBlock1 '/VariantSubsystem2'], 'VariantControl', 'InstanceChoice == 2');

% 5. Duplicate the block to create Instance 2 (inherits the same mask and internal rules)
add_block(sysBlock1, sysBlock2);

% 6. Assign unique instance-specific selections
set_param(sysBlock1, 'InstanceChoice', '1'); % Instance 1 runs Choice 1
set_param(sysBlock2, 'InstanceChoice', '2'); % Instance 2 runs Choice 2