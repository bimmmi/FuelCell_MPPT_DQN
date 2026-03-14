clear
clc
% load('saveResults\Simulation_results_v1.mat')

%% 1. Configuration and Loading
fileName = 'Simulation_results_v1.mat';  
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

%% 2. Dynamic Folder Creation (Versioning Logic)
version = 1;
targetFolderName = sprintf('plot_%s_v%d', baseFileName, version);
folderPath = fullfile(baseOutputFolder, targetFolderName);

% Check if folder exists; if so, increment version number
while exist(folderPath, 'dir')
    version = version + 1;
    targetFolderName = sprintf('plot_%s_v%d', baseFileName, version);
    folderPath = fullfile(baseOutputFolder, targetFolderName);
end

% Create the folder
mkdir(folderPath);
fprintf('Target folder created: %s\n', folderPath);

%% 3. Plotting Setup 
fontSizeBigTitle = 30;
fontSizeTitle = 25;
fontSizeLabel = 20;
fontSizeAx = 18;
LineWidth = 2;
fontSizeLegend = 20; 

axGridAlpha = 0.4;       % darker (0–1)
axLineWidth = 1.5;        % axis box thickness

close all
xpoints = out.fc_i.Time;
xlimVal = [0 100];
seconds = 'seconds';

%% Plot FC_i
if ismember('fc_i', who(out)) 
    h11 = figure(11);
    fc_i = out.fc_i.Data;
        V_fc_cnt =1;
        I_fc_cnt =1;
        P_fc_cnt =1;
    for k = 1:1:size(fc_i, 2)
        if mod(k, 3) == 1
            V_fc_i(:, V_fc_cnt) = fc_i(:,k);
            V_fc_cnt =V_fc_cnt +1;
        end
        if mod(k, 3) == 2
            I_fc_i(:, I_fc_cnt) = fc_i(:,k);
            I_fc_cnt =I_fc_cnt +1;
        end
        if mod(k, 3) == 0
            P_fc_i(:, P_fc_cnt) = fc_i(:,k);
            P_fc_cnt =P_fc_cnt +1;
        end
    end
    MaximizeFigureWindow();

    hold on
    for k = 1:1:size(P_fc_i, 2)
        subplot(2,3,k);
        plot(xpoints,P_fc_i(:, k), 'b','LineWidth',LineWidth)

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
        title(sprintf('fuel cell %d ', k), 'FontSize', fontSizeTitle, 'FontWeight', 'bold');
    end
    sgtitle('Fuel Cells output Power', 'FontSize', fontSizeBigTitle, 'FontWeight', 'bold');


    saveas(h11, fullfile(folderPath, 'fcPower.png'));
end


%% Plot I_i
if ismember('I_i', who(out)) && (ismember('iref_i1', who(out)) || ismember('iref_i', who(out)))
    I_i = out.I_i.Data;
    % iref_i1 = out.iref_i1.Data;

    h21 = figure(21);
    MaximizeFigureWindow();
    for k = 1:1:size(I_i, 2)
        subplot(2,3,k);
        hold on
        plot(xpoints,I_i(:, k), '-b','LineWidth',LineWidth)
        % plot(xpoints,iref_i1(:, k), '--r','LineWidth',LineWidth-1)
        hold off
        xlim(xlimVal)
        ylim([0 0.6])

        ylabel('I_{node} (A)', 'FontSize', fontSizeLabel, 'FontWeight', 'bold');
        xlabel(seconds, 'FontSize', fontSizeLabel, 'FontWeight', 'bold');

        ax = gca; 
        ax.FontWeight = 'bold';
        ax.FontSize = fontSizeAx; 
        grid on
        ax.GridColor = [0 0 0];    % black grid
        ax.GridAlpha = axGridAlpha;       % darker (0–1)
        ax.LineWidth = axLineWidth ;        % axis box thickness
        title(sprintf('Node %d ', k), 'FontSize', fontSizeTitle, 'FontWeight', 'bold');
    end
    sgtitle('Node Currents', 'FontSize', fontSizeBigTitle, 'FontWeight', 'bold');


    saveas(h21, fullfile(folderPath, 'Ii_grid6.png'));


    h22 = figure(22);
    MaximizeFigureWindow();
    hold on
    % for k = 1:1:size(I_i, 2)
    %     plot(xpoints,I_i(:, k),'LineWidth',LineWidth)
    %     xlim([0 xlimVal])
    %     ylim([0 0.6])
    % end

    plot(xpoints, I_i(:, 1),'-','Color', '#000000','LineWidth',LineWidth);
    plot(xpoints, I_i(:, 2),'-','Color', '#FF0000','LineWidth',LineWidth);
    plot(xpoints, I_i(:, 3),'-','Color', '#7e2f8e','LineWidth',LineWidth);
    plot(xpoints, I_i(:, 4),'-','Color', ' #008000','LineWidth',LineWidth);
    plot(xpoints, I_i(:, 5),'-','Color', ' #009865','LineWidth',LineWidth);
    plot(xpoints, I_i(:, 6),'-','Color', ' #0000FF','LineWidth',LineWidth);
        xlim(xlimVal)
        ylim([0 0.6])

    legend_entries = {...
        "Node Current 1", ...
        "Node Current 2", ...
        "Node Current 3", ...
        "Node Current 4", ...
        "Node Current 5", ...
        "Node Current 6"};

    % Create legend with box and background color
    hLegend = legend(legend_entries, 'Location', 'northeast', 'FontSize', fontSizeLegend, 'EdgeColor', 'k', 'TextColor', 'black');


        ylabel('I_{nodes} (A)', 'FontSize', fontSizeLabel, 'FontWeight', 'bold');
        xlabel(seconds, 'FontSize', fontSizeLabel, 'FontWeight', 'bold');

        ax = gca; 
        ax.FontWeight = 'bold';
        ax.FontSize = fontSizeAx; 
        grid on
        ax.GridColor = [0 0 0];    % black grid
        ax.GridAlpha = axGridAlpha;       % darker (0–1)
        ax.LineWidth = axLineWidth ;        % axis box thickness
    sgtitle('Node Currents', 'FontSize', fontSizeBigTitle, 'FontWeight', 'bold');


    saveas(h22, fullfile(folderPath, 'Ii_grid1.png'));

end



%% Plot U_i
if ismember('u_i', who(out)) && ismember('uref_i', who(out))
    u_i = out.u_i.Data;
    % uref_i = out.uref_i.Data;

    h31 = figure(31);
    MaximizeFigureWindow();
    for k = 1:1:size(u_i, 2)
        subplot(2,3,k);
        hold on
        plot(xpoints,u_i(:, k), '-b','LineWidth',LineWidth)
        % plot(xpoints,uref_i(:, k), '--r','LineWidth',LineWidth-1)
        hold off
        xlim(xlimVal)
        ylim([0 200])

        ylabel('u_{node} (V)', 'FontSize', fontSizeLabel, 'FontWeight', 'bold');
        xlabel(seconds, 'FontSize', fontSizeLabel, 'FontWeight', 'bold');

        ax = gca; 
        ax.FontWeight = 'bold';
        ax.FontSize = fontSizeAx; 
        grid on
        ax.GridColor = [0 0 0];    % black grid
        ax.GridAlpha = axGridAlpha;       % darker (0–1)
        ax.LineWidth = axLineWidth ;        % axis box thickness
        title(sprintf('Node %d ', k), 'FontSize', fontSizeTitle, 'FontWeight', 'bold');
    end
    sgtitle('Node Voltages', 'FontSize', fontSizeBigTitle, 'FontWeight', 'bold');


    saveas(h31, fullfile(folderPath, 'Ui_grid6.png'));


    h32 = figure(32);
    MaximizeFigureWindow();
    hold on
    % for k = 1:1:size(u_i, 2)
    %     plot(xpoints,u_i(:, k),'LineWidth',LineWidth)
        % xlim(xlimVal)
    %     ylim([0 200])
    % end


    plot(xpoints, u_i(:, 1),'-','Color', '#000000','LineWidth',LineWidth);
    plot(xpoints, u_i(:, 2),'-','Color', '#FF0000','LineWidth',LineWidth);
    plot(xpoints, u_i(:, 3),'-','Color', '#7e2f8e','LineWidth',LineWidth);
    plot(xpoints, u_i(:, 4),'-','Color', ' #008000','LineWidth',LineWidth);
    plot(xpoints, u_i(:, 5),'-','Color', ' #009865','LineWidth',LineWidth);
    plot(xpoints, u_i(:, 6),'-','Color', ' #0000FF','LineWidth',LineWidth);
        xlim(xlimVal)
        ylim([0 200])

    legend_entries = {...
        "Node Voltage 1", ...
        "Node Voltage 2", ...
        "Node Voltage 3", ...
        "Node Voltage 4", ...
        "Node Voltage 5", ...
        "Node Voltage 6"};

    % Create legend with box and background color
    hLegend = legend(legend_entries, 'Location', 'northeast', 'FontSize', fontSizeLegend, 'EdgeColor', 'k', 'TextColor', 'black');

        ylabel('u_{node} (V)', 'FontSize', fontSizeLabel, 'FontWeight', 'bold');
        xlabel(seconds, 'FontSize', fontSizeLabel, 'FontWeight', 'bold');

        ax = gca; 
        ax.FontWeight = 'bold';
        ax.FontSize = fontSizeAx; 
        grid on
        ax.GridColor = [0 0 0];    % black grid
        ax.GridAlpha = axGridAlpha;       % darker (0–1)
        ax.LineWidth = axLineWidth ;        % axis box thickness
    sgtitle('Node Voltages', 'FontSize', fontSizeBigTitle, 'FontWeight', 'bold');


    saveas(h32, fullfile(folderPath, 'Ui_grid1.png'));

end


%% Plot U_bus
if ismember('ubus', who(out))
    ubus = out.ubus.Data;

    h41 = figure(41);
    MaximizeFigureWindow();

        hold on
        plot(xpoints,ubus, 'b', 'LineWidth',LineWidth)
        plot(xpoints,ones(size(ubus))*50, '--r', 'LineWidth',LineWidth-1)
        hold off
        xlim(xlimVal)
        ylim([0 65])

        ylabel('U_{bus} (V)', 'FontSize', fontSizeLabel, 'FontWeight', 'bold');
        xlabel(seconds, 'FontSize', fontSizeLabel, 'FontWeight', 'bold');

        ax = gca; 
        ax.FontWeight = 'bold';
        ax.FontSize = fontSizeAx; 
        grid on
        ax.GridColor = [0 0 0];    % black grid
        ax.GridAlpha = axGridAlpha;       % darker (0–1)
        ax.LineWidth = axLineWidth ;        % axis box thickness
    sgtitle('Load Voltage', 'FontSize', fontSizeBigTitle, 'FontWeight', 'bold');


    saveas(h41, fullfile(folderPath, 'Ubus.png'));
end


%% Plot I_bat
if ismember('ibat', who(out)) 
    ibat = out.ibat.Data;

    h51 = figure(51);
    MaximizeFigureWindow();
    for k = 1:1:size(ibat, 2)
        subplot(2,3,k);
        hold on
        plot(xpoints,ibat(:, k), '-b','LineWidth',LineWidth)
        hold off
        xlim(xlimVal)
        ylim([-1.5 0.5])

        ylabel('I_{bat} (A)', 'FontSize', fontSizeLabel, 'FontWeight', 'bold');
        xlabel(seconds, 'FontSize', fontSizeLabel, 'FontWeight', 'bold');

        ax = gca; 
        ax.FontWeight = 'bold';
        ax.FontSize = fontSizeAx; 
        grid on
        ax.GridColor = [0 0 0];    % black grid
        ax.GridAlpha = axGridAlpha;       % darker (0–1)
        ax.LineWidth = axLineWidth ;        % axis box thickness
        title(sprintf('battery %d ', k), 'FontSize', fontSizeTitle, 'FontWeight', 'bold');
    end
    sgtitle('Battery Current', 'FontSize', fontSizeBigTitle, 'FontWeight', 'bold');


    saveas(h51, fullfile(folderPath, 'Ibat_grid6.png'));


    h52 = figure(52);
    MaximizeFigureWindow();
    hold on
    % for k = 1:1:size(ibat, 2)
    %     plot(xpoints,ibat(:, k),'LineWidth',LineWidth)
    %     xlim([0 xlimVal])
    %     ylim([-1.5 1.5])
    % 
    % end


    plot(xpoints, ibat(:, 1),'-','Color', '#000000','LineWidth',LineWidth);
    plot(xpoints, ibat(:, 2),'-','Color', '#FF0000','LineWidth',LineWidth);
    plot(xpoints, ibat(:, 3),'-','Color', '#7e2f8e','LineWidth',LineWidth);
    plot(xpoints, ibat(:, 4),'-','Color', ' #008000','LineWidth',LineWidth);
    plot(xpoints, ibat(:, 5),'-','Color', ' #009865','LineWidth',LineWidth);
    plot(xpoints, ibat(:, 6),'-','Color', ' #0000FF','LineWidth',LineWidth);
        xlim(xlimVal)
        ylim([-1.5 0.5])

    legend_entries = {...
        "Baterry Current 1", ...
        "Baterry Current 2", ...
        "Baterry Current 3", ...
        "Baterry Current 4", ...
        "Baterry Current 5", ...
        "Baterry Current 6"};

    % Create legend with box and background color
    hLegend = legend(legend_entries, 'Location', 'northeast', 'FontSize', fontSizeLegend, 'EdgeColor', 'k', 'TextColor', 'black');

        ylabel('I_{bat} (A)', 'FontSize', fontSizeLabel, 'FontWeight', 'bold');
        xlabel(seconds, 'FontSize', fontSizeLabel, 'FontWeight', 'bold');

        ax = gca; 
        ax.FontWeight = 'bold';
        ax.FontSize = fontSizeAx; 
        grid on
        ax.GridColor = [0 0 0];    % black grid
        ax.GridAlpha = axGridAlpha;       % darker (0–1)
        ax.LineWidth = axLineWidth ;        % axis box thickness
    sgtitle('Battery Current', 'FontSize', fontSizeBigTitle, 'FontWeight', 'bold');


    saveas(h52, fullfile(folderPath, 'Ibat_grid1.png'));

end


%% Plot boost_D
if ismember('boost_Di', who(out))
    boost_Di = out.boost_Di.Data;

    h61 = figure(61);
    MaximizeFigureWindow();
    for k = 1:1:size(boost_Di, 2)
        subplot(2,3,k);
        hold on
        plot(xpoints,boost_Di(:, k), '-b','LineWidth',LineWidth)
        hold off
        xlim(xlimVal)
        ylim([0 1])

        ylabel('', 'FontSize', fontSizeLabel, 'FontWeight', 'bold');
        xlabel(seconds, 'FontSize', fontSizeLabel, 'FontWeight', 'bold');

        ax = gca; 
        ax.FontWeight = 'bold';
        ax.FontSize = fontSizeAx; 
        grid on
        ax.GridColor = [0 0 0];    % black grid
        ax.GridAlpha = axGridAlpha;       % darker (0–1)
        ax.LineWidth = axLineWidth ;        % axis box thickness
        title(sprintf('Boost Conv %d ', k), 'FontSize', fontSizeTitle, 'FontWeight', 'bold');
    end
    sgtitle('Boost Converter Duty cycles', 'FontSize', fontSizeBigTitle, 'FontWeight', 'bold');


    saveas(h61, fullfile(folderPath, 'boostD_grid6.png'));


    h62 = figure(62);
    MaximizeFigureWindow();
    hold on
    % for k = 1:1:size(boost_Di, 2)
    %     plot(xpoints,boost_Di(:, k),'LineWidth',LineWidth)
    %     xlim([0 xlimVal])
    %     ylim([0 1])
    % 
    % end

    plot(xpoints, boost_Di(:, 1),'-','Color', '#000000','LineWidth',LineWidth);
    plot(xpoints, boost_Di(:, 2),'-','Color', '#FF0000','LineWidth',LineWidth);
    plot(xpoints, boost_Di(:, 3),'-','Color', '#7e2f8e','LineWidth',LineWidth);
    plot(xpoints, boost_Di(:, 4),'-','Color', ' #008000','LineWidth',LineWidth);
    plot(xpoints, boost_Di(:, 5),'-','Color', ' #009865','LineWidth',LineWidth);
    plot(xpoints, boost_Di(:, 6),'-','Color', ' #0000FF','LineWidth',LineWidth);
        xlim(xlimVal)
        ylim([0 1])

    legend_entries = {...
        "Duty cycle 1", ...
        "Duty cycle 2", ...
        "Duty cycle 3", ...
        "Duty cycle 4", ...
        "Duty cycle 5", ...
        "Duty cycle 6"};

    % Create legend with box and background color
    hLegend = legend(legend_entries, 'Location', 'northeast', 'FontSize', fontSizeLegend, 'EdgeColor', 'k', 'TextColor', 'black');

        ylabel('', 'FontSize', fontSizeLabel, 'FontWeight', 'bold');
        xlabel(seconds, 'FontSize', fontSizeLabel, 'FontWeight', 'bold');

        ax = gca; 
        ax.FontWeight = 'bold';
        ax.FontSize = fontSizeAx; 
        grid on
        ax.GridColor = [0 0 0];    % black grid
        ax.GridAlpha = axGridAlpha;       % darker (0–1)
        ax.LineWidth = axLineWidth ;        % axis box thickness
    sgtitle('Boost Converter Duty cycles', 'FontSize', fontSizeBigTitle, 'FontWeight', 'bold');


    saveas(h62, fullfile(folderPath, 'boostD_grid1.png'));

end


%% Plot biBoost_D
if ismember('biBoost_Di', who(out))
    biBoost_Di = out.biBoost_Di.Data;

    h71 = figure(71);
    MaximizeFigureWindow();
    for k = 1:1:size(biBoost_Di, 2)
        subplot(2,3,k);
        hold on
        plot(xpoints,biBoost_Di(:, k), '-b','LineWidth',LineWidth)
        hold off
        xlim(xlimVal)
        ylim([0 1])

        ylabel('', 'FontSize', fontSizeLabel, 'FontWeight', 'bold');
        xlabel(seconds, 'FontSize', fontSizeLabel, 'FontWeight', 'bold');

        ax = gca; 
        ax.FontWeight = 'bold';
        ax.FontSize = fontSizeAx; 
        grid on
        ax.GridColor = [0 0 0];    % black grid
        ax.GridAlpha = axGridAlpha;       % darker (0–1)
        ax.LineWidth = axLineWidth ;        % axis box thickness
        title(sprintf('bi-Boost Conv %d ', k), 'FontSize', fontSizeTitle, 'FontWeight', 'bold');
    end
    sgtitle('Bi-directional Boost Converter Duty cycles', 'FontSize', fontSizeBigTitle, 'FontWeight', 'bold');


    saveas(h71, fullfile(folderPath, 'biBoostD_grid6.png'));


    h72 = figure(72);
    MaximizeFigureWindow();
    hold on
    % for k = 1:1:size(biBoost_Di, 2)
    %     plot(xpoints,biBoost_Di(:, k),'LineWidth',LineWidth)
    %     xlim([0 xlimVal])
    %     ylim([0 1])
    % 
    % end

    plot(xpoints, biBoost_Di(:, 1),'-','Color', '#000000','LineWidth',LineWidth);
    plot(xpoints, biBoost_Di(:, 2),'-','Color', '#FF0000','LineWidth',LineWidth);
    plot(xpoints, biBoost_Di(:, 3),'-','Color', '#7e2f8e','LineWidth',LineWidth);
    plot(xpoints, biBoost_Di(:, 4),'-','Color', ' #008000','LineWidth',LineWidth);
    plot(xpoints, biBoost_Di(:, 5),'-','Color', ' #009865','LineWidth',LineWidth);
    plot(xpoints, biBoost_Di(:, 6),'-','Color', ' #0000FF','LineWidth',LineWidth);
        xlim(xlimVal)
        ylim([0 1])

    legend_entries = {...
        "Duty cycle 1", ...
        "Duty cycle 2", ...
        "Duty cycle 3", ...
        "Duty cycle 4", ...
        "Duty cycle 5", ...
        "Duty cycle 6"};

    % Create legend with box and background color
    hLegend = legend(legend_entries, 'Location', 'northeast', 'FontSize', fontSizeLegend, 'EdgeColor', 'k', 'TextColor', 'black');

        ylabel('', 'FontSize', fontSizeLabel, 'FontWeight', 'bold');
        xlabel('second', 'FontSize', fontSizeLabel, 'FontWeight', 'bold');

        ax = gca; 
        ax.FontWeight = 'bold';
        ax.FontSize = fontSizeAx; 
        grid on
        ax.GridColor = [0 0 0];    % black grid
        ax.GridAlpha = axGridAlpha;       % darker (0–1)
        ax.LineWidth = axLineWidth ;        % axis box thickness
    sgtitle('Bi-directional Boost Converter Duty cycles', 'FontSize', fontSizeBigTitle, 'FontWeight', 'bold');


    saveas(h72, fullfile(folderPath, 'biBoostD_grid1.png'));

end


% % Save the plot to the new folder
% saveas(fig, fullfile(folderPath, 'myPlot.png'));