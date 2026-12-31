本目录用于 VoxNexus-ASR-zh-28M-v1 的 offline/（FP32 整段离线）导出，是精度最好、优先级最高的模型目录。
把官方仓库的 offline/ 四个文件（encoder.onnx、decoder.onnx、joiner.onnx、tokens.txt）放到本目录后重新构建即可。
说明：当前仓库未放入 FP32 offline/ 权重（已在 ../offline-int8/ 放入动态 INT8 整段离线权重）；如需改用，把官方 offline/ 四个文件放入本目录后重新构建即可，App 会自动优先使用本目录。
