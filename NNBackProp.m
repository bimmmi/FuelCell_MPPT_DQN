classdef NNBackProp < matlab.System

    % ========= Tunable parameters =========
    properties
        state_list
        action_list
        alpha_neural 
        gamma_neural 
        epsilon_greedy
        epochs =1
        loss_max 
    end

    % ========= Internal objects =========
    properties (Access = private)
        p
        w1
        b1
        n1
        a1
        s1
        w2
        b2
        n2
        a2
        s2
    end

    % ========= Simulink lifecycle =========
    methods (Access = protected)

        function setupImpl(obj)
            obj.p = zeros(size(obj.state_list, 1), 1);
            % ---- Initialize weights and biases ----
            obj.w1 = ones(10, size(obj.state_list,1));
            obj.b1 = zeros(10,1);
            obj.w2 = ones(size(obj.action_list,1), 10);
            obj.b2 = zeros(size(obj.action_list,1), 1);

            obj.n1 = obj.w1 * obj.p + obj.b1;
            obj.a1 = obj.tansig(obj.n1);
            obj.n2 = obj.w2 * obj.a1 + obj.b2;
            obj.a2 = obj.purelin(obj.n2);
        end

        function [w1_k1, b1_k1, w2_k1, b2_k1, loss] = stepImpl(obj, trainingEnable_flag, training_sample, TargetNetwork_output,...
                                                                w1_k0, b1_k0, w2_k0, b2_k0)
            obj.w1 = w1_k0;
            obj.b1 = b1_k0;
            obj.w2 = w2_k0;
            obj.b2 = b2_k0;
            loss = 1;


            if trainingEnable_flag == 1
                input_QNetWork = zeros(size(obj.p, 1), size(training_sample, 2));
                target_QNetWork = zeros(size(obj.a2, 1), size(training_sample, 2));
                for samples_index = 1:size(training_sample, 2)

                    input_QNetWork(:, samples_index) = obj.NetWorkInputGen(training_sample(1, samples_index));
    
                    [maxQValue, ~] = max(TargetNetwork_output(:, samples_index));
                    training_target = zeros(size(obj.a2));
                    training_target(training_sample(2, samples_index)) = (training_sample(3, samples_index) + obj.gamma_neural*maxQValue);
                    
                    target_QNetWork(:, samples_index) = training_target;
                end
                [obj.w1, obj.b1, obj.w2, obj.b2, loss] = obj.passBackProp(input_QNetWork, target_QNetWork, w1_k0, b1_k0, w2_k0, b2_k0);
            end

            w1_k1 = obj.w1;
            b1_k1 = obj.b1;
            w2_k1 = obj.w2;
            b2_k1 = obj.b2;
            
        end

        function resetImpl(obj)
        end


        function [w1_k1, b1_k1, w2_k1, b2_k1, loss] = passBackProp(obj, netWork_input, netWork_target, w1_k0, b1_k0, w2_k0, b2_k0)
            obj.w1 = w1_k0;
            obj.b1 = b1_k0;
            obj.w2 = w2_k0;
            obj.b2 = b2_k0;
            
            loss =0;
            for epoch = 1:obj.epochs
                loss =0;
                for i = 1:size(netWork_input, 2)
                    % Forward pass
                    network_output = obj.passForward(netWork_input(:, i));

                    % Compute error (loss)
                    target_action_idx = find(netWork_target(:, i) ~= 0);   
                    %only cal error for the action
                    error2 = zeros(7, 1);
                    error2(target_action_idx) = (netWork_target(target_action_idx, i) - network_output(target_action_idx));
                    error_total = error2;


                    devFunc2 = obj.purelin_derivative(obj.n2);
                    obj.s2 = -2*eye(size(obj.n2,1)).*devFunc2*error2;
                    error1 = obj.w2' * obj.s2;
                    
                    w2Update = obj.alpha_neural * obj.s2 * obj.a1';
                    b2Update = obj.alpha_neural * obj.s2;
                    obj.w2 = obj.w2 - w2Update;
                    obj.b2 = obj.b2 - b2Update;


                    devFunc1 = obj.tansig_derivative(obj.n1);
                    obj.s1 = eye(size(obj.n1,1)).*devFunc1 * error1;
                    
                    w1Update = obj.alpha_neural * obj.s1 * obj.p';
                    b1Update = obj.alpha_neural * obj.s1;
                    obj.w1 = obj.w1 - w1Update;
                    obj.b1 = obj.b1 - b1Update;


                    loss = loss + error_total' * error_total;
                end                    
                loss = loss/size(netWork_input,2);
                if loss < obj.loss_max
                    break;
                end
            end

            w1_k1 = obj.w1;
            b1_k1 = obj.b1;
            w2_k1 = obj.w2;
            b2_k1 = obj.b2;
        end

        function NetworkInput = NetWorkInputGen(obj, inputIndex)
                NetworkInput = zeros(size(obj.p));
                NetworkInput(inputIndex) = 1;
        end

        function NetworkOutput = passForward(obj, NetworkInput)
            obj.p = NetworkInput;
            obj.n1 = obj.w1 * obj.p + obj.b1;
            obj.a1 = obj.tansig(obj.n1);
            obj.n2 = obj.w2 * obj.a1 + obj.b2;
            obj.a2 = obj.purelin(obj.n2);
            NetworkOutput = obj.a2;
        end

        function y = tansig(obj, x)
            %TANSIG Compute the tan-sigmoid function
            y = (exp(x) - exp(-x)) ./ (exp(x) + exp(-x));
        end

        function y = purelin(obj, x)
            %PURELIN Compute the pure-linear function
            y = x;
        end

        function dy = tansig_derivative(obj, x)
            %TANSIG_DERIVATIVE Derivative of the tan-sigmoid function
            y = obj.tansig(x);
            dy =  (1 - y .*y);
        end

        function dy = purelin_derivative(obj, x)
            %PURELIN_DERIVATIVE Derivative of the pure-linear function
            dy = ones(size(x));
        end

    end
end
