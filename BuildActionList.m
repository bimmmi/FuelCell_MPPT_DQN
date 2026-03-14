function [action_list] = BuildActionList(flag)
%action is the change of the DC/DC converter duty cycle D
switch flag
    case 'Qtable'
        action_list = [-0.6;0.6;-0.01;0.01;-0.0002;0.0002;0];
    case 'DeepQ'
        action_list = [-0.2;0.2;-0.01;0.01;-0.001;0.001;0];
    otherwise
        action_list = [0;0;0;0;0;0;0];
end
