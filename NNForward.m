classdef NNForward < matlab.System

    % ========= Tunable parameters =========
    properties
        state_list
        action_list
        Smoothing_factor = 1
    end

    % ========= Internal objects =========
    properties (Access = private)
        p
        w1
        b1
        n1
        a1
        w2
        b2
        n2
        a2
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

        function network_outputs = stepImpl(obj, state_index, w1, b1, w2, b2)
            network_outputs = zeros(size(obj.a2, 1), length(state_index));

            % Forward pass only (inference)
            obj.w1 = obj.Smoothing_factor*w1 + (1-obj.Smoothing_factor) *obj.w1;
            obj.b1 = obj.Smoothing_factor*b1 + (1-obj.Smoothing_factor) *obj.b1;
            obj.w2 = obj.Smoothing_factor*w2 + (1-obj.Smoothing_factor) *obj.w2;
            obj.b2 = obj.Smoothing_factor*b2 + (1-obj.Smoothing_factor) *obj.b2;
    
            for cnt_input = 1:length(state_index)
                % Network_input = zeros(size(obj.p));
                % Network_input(state_index(cnt_input)) = 1;
                Network_input = obj.NetWorkInputGen(state_index(cnt_input));
                network_output = obj.passForward(Network_input);

                network_outputs(:, cnt_input) = network_output;    
            end
        end

        function resetImpl(obj)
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
    end
end
