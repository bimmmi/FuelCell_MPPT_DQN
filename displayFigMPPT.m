clear
clc
% load('saveResults\DQN_worked_case1_v1000.mat')

% %% 1. Configuration and Loading
fileName = 'DQN_worked_MPPT_TchangeRchange_v3000.mat'; 
inputFolder = 'saveResults/chosen/';
baseOutputFolder = 'saveResults/test/';

% Extract base name 
[~, baseFileName, ~] = fileparts(fileName);

% % Load the file
fullFilePath = fullfile(inputFolder, fileName);
if exist(fullFilePath, 'file')
    load(fullFilePath);
    fprintf('Loaded: %s\n', fileName);
else
    error('File %s not found in %s', fileName, inputFolder);
end

% %% 2. Dynamic Folder Creation (Versioning Logic)
version = 999;
targetFolderName = sprintf('plot_%s_v%d', baseFileName, version);
folderPath = fullfile(baseOutputFolder, targetFolderName);

% % Check if folder exists; if so, increment version number
% while exist(folderPath, 'dir')
%     version = version + 1;
%     targetFolderName = sprintf('plot_%s_v%d', baseFileName, version);
%     folderPath = fullfile(baseOutputFolder, targetFolderName);
% end

% Create the folder
mkdir(folderPath);
fprintf('Target folder created: %s\n', folderPath);

% %% 3. Plotting Setup 
fontSizeBigTitle = 30;
fontSizeTitle = 25;
fontSizeLabel = 20;
fontSizeAx = 18;
LineWidth = 2;
fontSizeLegend = 20; 

axGridAlpha = 0.4;       % darker (0–1)
axLineWidth = 1.5;        % axis box thickness

close all
xpoints = out.MPPT_P.Time;
xlimVal = [0 30];
seconds = 'seconds';

%% Plot MPPT_P
if ismember('MPPT_P', who(out))
    MPPT_P = out.MPPT_P.Data;

    h11 = figure(11);
    MaximizeFigureWindow();
        plot(xpoints,MPPT_P, '-b','LineWidth',LineWidth)
        xlim(xlimVal)
        ylim([0 220])
    
        ylabel('P_{fc} (Watts)', 'FontSize', fontSizeLabel, 'FontWeight', 'bold');
        xlabel(seconds, 'FontSize', fontSizeLabel, 'FontWeight', 'bold');

        ax = gca; 
        ax.FontWeight = 'bold';
        ax.FontSize = fontSizeAx; 
        grid on
        ax.GridColor = [0 0 0];    % black grid
        ax.GridAlpha = axGridAlpha;       % darker (0–1)
        ax.LineWidth = axLineWidth ;        % axis box thickness
    sgtitle('Fuel Cells output Power', 'FontSize', fontSizeBigTitle, 'FontWeight', 'bold');


    saveas(h11, fullfile(folderPath, 'fc_gP.png'));

end

%% Plot MPPT_T
if ismember('MPPT_T', who(out)) && isequal(size(xpoints), size(out.MPPT_T.Data))
    MPPT_T = out.MPPT_T.Data;

    h21 = figure(21);
    MaximizeFigureWindow();
        plot(xpoints,MPPT_T, '-b','LineWidth',LineWidth)
        xlim(xlimVal)
        ylim([300 380])

        ylabel('Temperature (K)', 'FontSize', fontSizeLabel, 'FontWeight', 'bold');
        xlabel(seconds, 'FontSize', fontSizeLabel, 'FontWeight', 'bold');

        ax = gca; 
        ax.FontWeight = 'bold';
        ax.FontSize = fontSizeAx; 
        grid on
        ax.GridColor = [0 0 0];    % black grid
        ax.GridAlpha = axGridAlpha;       % darker (0–1)
        ax.LineWidth = axLineWidth ;        % axis box thickness
    sgtitle('Fuel Cells Temperature', 'FontSize', fontSizeBigTitle, 'FontWeight', 'bold');


    saveas(h21, fullfile(folderPath, 'fc_T.png'));

end

%% Plot MPPT_R
if ismember('MPPT_R', who(out)) && isequal(size(xpoints), size(out.MPPT_R.Data))
    MPPT_R = out.MPPT_R.Data;

    h31 = figure(31);
    MaximizeFigureWindow();
        plot(xpoints,MPPT_R, '-b','LineWidth',LineWidth)
        xlim(xlimVal)
        ylim([15 25])

        ylabel('Resistance (\Omega)', 'FontSize', fontSizeLabel, 'FontWeight', 'bold');
        xlabel(seconds, 'FontSize', fontSizeLabel, 'FontWeight', 'bold');

        ax = gca; 
        ax.FontWeight = 'bold';
        ax.FontSize = fontSizeAx; 
        grid on
        ax.GridColor = [0 0 0];    % black grid
        ax.GridAlpha = axGridAlpha;       % darker (0–1)
        ax.LineWidth = axLineWidth ;        % axis box thickness
    sgtitle('Resistor', 'FontSize', fontSizeBigTitle, 'FontWeight', 'bold');


    saveas(h31, fullfile(folderPath, 'fc_R.png'));

end

% % Save the plot to the new folder
% saveas(fig, fullfile(folderPath, 'myPlot.png'));