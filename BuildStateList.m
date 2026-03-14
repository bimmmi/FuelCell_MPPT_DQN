function [state_list] = BuildStateList

V_fc_max = 1.8;
I_fc_max = 300;
V_fc = 0:V_fc_max/90:V_fc_max;
I_fc = 0:I_fc_max/90:I_fc_max;

state_list_index = 1;
% Create a matrix of states:
for i=1:length(V_fc)
    for j=1:length(I_fc)
         state_list(state_list_index,1) = V_fc(i);
         state_list(state_list_index,2) = I_fc(j);
         state_list_index = state_list_index + 1;
        end
    end
end