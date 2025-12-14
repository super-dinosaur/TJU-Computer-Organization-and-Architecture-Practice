#!/bin/bash

# 自动化测试脚本 - Cache Simulator
echo "===== Cache Simulator 自动化测试 ====="
echo

# 确保可执行文件存在
if [ ! -f "sim_cache" ]; then
    echo "正在编译..."
    make clean && make
    if [ $? -ne 0 ]; then
        echo "编译失败！"
        exit 1
    fi
fi

echo "开始运行测试..."
echo

# 测试配置数组 (blocksize, size, assoc, replacement, write_policy, trace_file)
tests=(
    "16 16384 1 0 0 ../traces/gcc_trace.txt ValidationRun1.txt"
    "128 2048 8 0 1 ../traces/go_trace.txt ValidationRun2.txt"
    "32 4096 4 0 1 ../traces/perl_trace.txt ValidationRun3.txt"
    "64 8192 2 1 0 ../traces/gcc_trace.txt ValidationRun4.txt"
    "32 1024 4 1 1 ../traces/go_trace.txt ValidationRun5.txt"
)

# 创建输出目录
mkdir -p ../debug

passed_tests=0
total_tests=5

for i in ${!tests[@]}; do
    test_num=$((i + 1))
    echo "运行测试 $test_num/5..."

    # 解析测试参数
    params=(${tests[i]})
    blocksize=${params[0]}
    size=${params[1]}
    assoc=${params[2]}
    replacement=${params[3]}
    write_policy=${params[4]}
    trace_file=${params[5]}
    validation_file=${params[6]}

    output_file="../debug/my_trace$test_num.txt"

    # 运行测试
    ./sim_cache $blocksize $size $assoc $replacement $write_policy $trace_file > $output_file

    # 比较结果
    echo "比较结果与 $validation_file..."
    if diff -iw $output_file ../validation/$validation_file > /dev/null; then
        echo "✅ 测试 $test_num 通过"
        ((passed_tests++))
    else
        echo "❌ 测试 $test_num 失败"
        echo "差异："
        diff -iw $output_file ../validation/$validation_file | head -10
        echo
    fi
done

echo
echo "===== 测试总结 ====="
echo "通过: $passed_tests/$total_tests"
if [ $passed_tests -eq $total_tests ]; then
    echo "🎉 所有测试通过！"
    exit 0
else
    echo "⚠️  有 $((total_tests - passed_tests)) 个测试失败"
    exit 1
fi