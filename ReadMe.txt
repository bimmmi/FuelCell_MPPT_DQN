	ĐIỀU KHIỂN PHÂN CHIA CÂN BẰNG CÔNG SUẤT VÀ ỔN ĐỊNH ĐIỆN ÁP 
		CHO HỆ THỐNG PHÁT ĐIỆN PIN NHIÊN LIỆU FUEL CELL
   Dưới đây là hướng dẫn chạy mô phỏng, bao gồm:

- Chạy mô phỏng
	+ mở chạy file "DeepQ_consensus_params.m"
		=> Khởi tạo các thông số cho mô phỏng.
	+ Mở chạy file "DeepQ_consensus_model.slx"
		=> Chạy mô phỏng.

- Lưu kết quả:
	+ Kết quả mô phỏng sẽ được lưu vào biến "out" trong Workspace.
	+ Để lưu kết quả, hãy đảm bảo biến "out" được lưu trong Workspace sau khi mô phỏng,
		sau đó chạy câu lệnh sau để lưu kết quả:
		>> nameSaveFile = "saveResults\Simulation_results_v1.mat";
		>> save(nameSaveFile, '-v7.3') 
	=> Kết quả sẽ được lưu trong đường dẫn "saveResults\Simulation_results_v1.mat".

- Hiển thị kết quả:
	+ Kết quả có thể được xem trực tiếp ở khối "scope" trong mô phỏng 
		hoặc
	+ Chạy file display để hiển thị kết quả đã lưu:
		* Đổi tên biến "fileName" thành tên file kết quả tương ứng:	
			>>fileName = 'Simulation_results_v1.mat'; 
		* Chạy file "displayFigConsensus" để hiển thị kết quả cho file mô phỏng
			"DeepQ_consensus_model.slx"