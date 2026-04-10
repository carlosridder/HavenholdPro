#!/usr/bin/env python3
"""
将图片中的纯白像素转换为透明像素
用法: python white_to_transparent.py <输入图片> [输出图片] [--tolerance 阈值]
"""

import sys
import argparse
from PIL import Image


def white_to_transparent(input_path, output_path=None, tolerance=0):
    """
    将图片中的白色像素转换为透明

    Args:
        input_path: 输入图片路径
        output_path: 输出图片路径（默认为输入文件名_add_alpha.png）
        tolerance: 容差值，0-255，越接近白色的像素会被转换（0表示只有纯白 #FFFFFF）
    """
    # 打开图片
    img = Image.open(input_path)

    # 转换为RGBA模式（如果不带透明通道）
    if img.mode != 'RGBA':
        img = img.convert('RGBA')

    # 获取像素数据
    datas = img.getdata()

    # 创建新的像素数据
    new_data = []
    for item in datas:
        r, g, b, a = item
        # 计算最大和最小通道值
        max_c = max(r, g, b)
        min_c = min(r, g, b)
        # 饱和度 = (max - min) / max
        # 如果max很高且饱和度低，说明是浅色/白色/灰色
        if max_c > 0:
            saturation = (max_c - min_c) / max_c
        else:
            saturation = 0

        # 条件：亮度高(接近255)且饱和度低
        # max_c > 255-tolerance: 亮度足够高
        # saturation < tolerance/255: 饱和度足够低
        if max_c >= 255 - tolerance and saturation <= tolerance / 255.0:
            # 设置为完全透明
            new_data.append((255, 255, 255, 0))
        else:
            # 保持原样
            new_data.append(item)

    # 更新图片数据
    img.putdata(new_data)

    # 确定输出路径
    if output_path is None:
        name, ext = input_path.rsplit('.', 1)
        output_path = f"{name}_transparent.png"

    # 保存为PNG（支持透明度）
    img.save(output_path, 'PNG')
    print(f"已保存: {output_path}")

    return output_path


def main():
    parser = argparse.ArgumentParser(
        description='将图片中的白色像素转换为透明像素',
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog='''
示例:
  python white_to_transparent.py image.png
  python white_to_transparent.py image.png output.png
  python white_to_transparent.py image.png output.png --tolerance 10
        '''
    )

    parser.add_argument('input', help='输入图片路径')
    parser.add_argument('output', nargs='?', help='输出图片路径（可选）')
    parser.add_argument(
        '--tolerance', '-t',
        type=int,
        default=0,
        help='颜色容差（0-255），默认0表示仅处理纯白色 #FFFFFF'
    )

    args = parser.parse_args()

    try:
        white_to_transparent(args.input, args.output, args.tolerance)
    except Exception as e:
        print(f"错误: {e}", file=sys.stderr)
        sys.exit(1)


if __name__ == '__main__':
    main()
