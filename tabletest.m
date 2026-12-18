T = table([10; 15; 12; 18; 20], ...
          [5.5; 6.2; 5.8; 6.0; 6.5], ...
          'VariableNames', {'Height', 'Weight'});

disp('Original Table:');
disp(T);

% 2. Calculate the mean and standard deviation for the numeric data
meanRow = mean(T);
stdRow  = std(T);

% 3. Append the Mean row

meanRow.Properties.RowNames = "Mean";

% 4. Append the Standard Deviation row

stdRow.Properties.RowNames = "StdDev";

T = [T;meanRow]
T = [T;stdRow]

% 5. Display the updated table
disp('Updated Table with Statistical Summary Rows:');
disp(T);