%% Initialzation

clear
clc
Tsam = 1e-4;
Tend = 100;
%% fuel cell

fc.R = 83144.7; 
fc.F = 96484600;
fc.T = 353;

fc.m = [0.944, -0.00354, -7.8*10^-8, 1.96*10^-4];
fc.N = 1;
fc.A = 150;
fc.n = 2;
fc.iL = 2; 
fc.lambda = 14;
fc.tm = 175*10^-4;

fc.initial_I = 12.6;
fc.initial_V = 1.3;
%% Batery

% Panasonic cell: ncr18650ga datasheet specs for Panasonic Sanyo 18650 battery
bat.Bat_cell.U_rated = 3.6 ;                % [V] Rated Voltage
bat.Bat_cell.Capacity = 3.3;                % [Ah] Rated Capacity 
bat.Bat_cell.InternalRes = 30e-3;            % [Ohm] Internal Resistance
bat.n_seri = 3;            % Number of cells in series
bat.n_par = 10;               % Number of parallel branches

% Open Circuit Voltage (OCV) versus State of Charge (SoD)
bat.Ah = [0,0.0126050420168066,0.0518207282913164,0.116246498599440,...
    0.194677871148459,0.278711484593837,0.357142857142857,0.424369747899160,...
    0.508403361344538,0.586834733893557,0.659663865546219,0.726890756302521,...
    0.794117647058823,0.861344537815126,0.922969187675070,0.995798319327731,...
    1.07422969187675,1.16386554621849,1.25350140056022,1.33193277310924,...
    1.39915966386555,1.49439775910364,1.56722689075630,1.65126050420168,...
    1.71288515406162,1.79131652661064,1.86974789915966,1.94817927170868,...
    2.03221288515406,2.11064425770308,2.20588235294118,2.30112044817927,...
    2.42436974789916,2.51960784313726,2.63165266106443,2.74369747899160,...
    2.83893557422969,2.93417366946779,3.02380952380952,3.09663865546219,...
    3.15266106442577,3.19747899159664,3.23109243697479,3.26470588235294,...
    3.29831932773109];
 
bat.OCV = [3.98235294117647,3.95058823529412,3.91529411764706,3.89411764705882,...
    3.88352941176471,3.87647058823529,3.86235294117647,3.85176470588235,...
    3.83411764705882,3.81294117647059,3.78823529411765,3.76705882352941,...
    3.74588235294118,3.72470588235294,3.70705882352941,3.68588235294118,...
    3.66470588235294,3.64352941176471,3.61882352941176,3.59411764705882,...
    3.57294117647059,3.54470588235294,3.52352941176471,3.49529411764706,...
    3.47764705882353,3.45647058823529,3.43176470588235,3.41411764705882,...
    3.39294117647059,3.37529411764706,3.35058823529412,3.32588235294118,...
    3.29411764705882,3.26588235294118,3.23058823529412,3.19176470588235,...
    3.14941176470588,3.09647058823529,3.02235294117647,2.93764705882353,...
    2.85294117647059,2.76470588235294,2.68352941176471,2.60235294117647,...
    2.50000000000000];

% Fsoc = [1-Ah/Bat_cell.Capacity; OCV];
bat.SoC = flip(1-bat.Ah/bat.Bat_cell.Capacity);
bat.OCV = flip(bat.OCV);
bat.initial_I = 0;

%% boost converter
boost.R = 20;
boost.L = 6.9e-5;
boost.C = 150e-6;

boost.initial_I = 12.6;
boost.initial_V = 55;
%% bi-boost converter
bi_boost.L = 6.9e-2 ;
bi_boost.rL = 2.5;

%% bi-boost control

bi_boost.controller.KP1=0.25*2; 
bi_boost.controller.KI1=10;

bi_boost.controller.KP2=0.25*4; 
bi_boost.controller.KI2=10;
%% grid load
grid.R = 25;
grid.r = [1 1.2 1.4 1.6 1.8 2];

%% grid droop control
grid.controller.uref = 50;
grid.Epxilon = 0.2222;

grid.controller.K = 15;
grid.controller.KP1=0.9; 
grid.controller.KI1=2.1;
grid.controller.KP2=0.12;
grid.controller.KI2= 0;
%% Control model
model.isDetach4 = 50;
    %state list
model.QsamplingTime = 0.05;
model.state_list = BuildStateList;
    %action list
model.action_list_DeepQ = BuildActionList('DeepQ');

    %reward parameters
model.w_p = 1;
model.w_n = 4;

%% Deep Q

    %Neural setup

    % Initialize the Neural Network
DeepQ.alpha_neural = 0.05;  % Learning rate
DeepQ.gamma_neural = 0.9;      % discount factor
DeepQ.epochs = 50;  % Number of training epochs
DeepQ.loss_max = 0.001;
DeepQ.epsilon_greedy = 1e-3;
DeepQ.initialDuty = 0.98;

DeepQ.PWindowSize = 5;
DeepQ.isDoneVal = 20;
                                        

    % Define weights and biases
    w1 = ones(10,size(model.state_list,1));  % Random initialization for the first layer weight
    b1 = zeros(10,1);                    % Random initialization for the first layer bias
    w2 = ones(size(model.action_list_DeepQ,1),10);    % Fixed weight for second layer (as in Python)
    b2 = zeros(size(model.action_list_DeepQ,1),1);        % Fixed bias for second layer (as in Python)
    

% Create network storage
DeepQ.BatchSize = 30;
% smooth Update
DeepQ.Smoothing_factor = 0.5;

%% Save results

% w1 = out.Network1_w1;
% b1= out.Network1_b1;
% w2= out.Network1_w2;
% b2= out.Network1_b2;

% nameSaveFile = "saveResults\DQN_Params_v2.mat";
% save(nameSaveFile, '-v7.3')