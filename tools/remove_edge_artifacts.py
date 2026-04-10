#!/usr/bin/env python3
"""
去除图片边缘的抗锯齿杂色像素
原理：检测与透明像素相邻的低饱和度像素

用法: python remove_edge_artifacts.py <输入图片> [输出图片] [--saturation 饱和度阈值]
"""

import sys
import argparse
from PIL import Image


def remove_edge_artifacts(input_path, output_path=None, saturation_threshold=0.3):
    """
    去除边缘抗锯齿杂色

    Args:
        input_path: 输入图片路径
        output_path: 输出图片路径
        saturation_threshold: 饱和度阈值，低于此值的边缘像素会被去除（0-1）
    """
    img = Image.open(input_path)
    if img.mode != 'RGBA':
        img = img.convert('RGBA')

    width, height = img.size
    datas = list(img.getdata())

    # 转换为二维数组方便邻居查找
    pixels = [datas[i:i+width] for i in range(0, len(datas), width)]

    # 标记需要处理的像素
    to_transparent = set()

    for y in range(height):
        for x in range(width):
            r, g, b, a = pixels[y][x]

            # 跳过已经是透明的像素
            if a == 0:
                continue

            # 计算饱和度
            max_c = max(r, g, b)
            min_c = min(r, g, b)
            if max_c > 0:
                saturation = (max_c - min_c) / max_c
            else:
                saturation = 0

            # 检查是否与透明像素相邻
            has_transparent_neighbor = False
            for dy in [-1, 0, 1]:
                for dx in [-1, 0, 1]:
                    if dx == 0 and dy == 0:
                        continue
                    ny, nx = y + dy, x + dx
                    if 0 <= ny < height and 0 <= nx < width:
                        nr, ng, nb, na = pixels[ny][nx]
                        if na == 0:
                            has_transparent_neighbor = True
                            break
                if has_transparent_neighbor:
                    break

            # 如果是低饱和度且与透明像素相邻，则去除
            if has_transparent_neighbor and saturation <= saturation_threshold:
                to_transparent.add((x, y))

    print(f"发现 {len(to_transparent)} 个边缘杂色像素")

    # 应用透明
    for x, y in to_transparent:
        pixels[y][x] = (0, 0, 0, 0)

    # 扁平化为新数据
    new_data = [pixel for row in pixels for pixel in row]
    img.putdata(new_data)

    # 确定输出路径
    if output_path is None:
        name, ext = input_path.rsplit('.', 1)
        output_path = f"{name}_clean.png"

    img.save(output_path, 'PNG')
    print(f"已保存: {output_path}")

    return output_path


def main():
    parser = argparse.ArgumentParser(
        description='去除图片边缘的抗锯齿杂色像素',
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog='''
示例:
  python remove_edge_artifacts.py image.png
  python remove_edge_artifacts.py image.png output.png
  python remove_edge_artifacts.py image.png output.png --saturation 0.2

顽固像素 (151, 164, 153) 的饱和度约为 0.08，所以默认阈值 0.3 应该可以捕获
        '''
    )

    parser.add_argument('input', help='输入图片路径')
    parser.add_argument('output', nargs='?', help='输出图片路径（可选）')
    parser.add_argument(
        '--saturation', '-s',
        type=float,
        default=0.3,
        help='饱和度阈值（0-1），默认0.3。顽固像素 (151,164,153) 饱和度约0.08'
    )

    args = parser.parse_args()

    try:
        remove_edge_artifacts(args.input, args.output, args.saturation)
    except Exception as e:
        print(f"错误: {e}", file=sys.stderr)
        sys.exit(1)


if __name__ == '__main__':
    main()
