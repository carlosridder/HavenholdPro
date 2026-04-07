#!/usr/bin/env python3
"""Generate isometric game assets using PIL"""

import os
from PIL import Image, ImageDraw
import math
import random

def ensure_dirs():
    os.makedirs("assets/img/tiles", exist_ok=True)
    os.makedirs("assets/img/buildings", exist_ok=True)
    os.makedirs("assets/img/ui", exist_ok=True)

def generate_grass_tile():
    img = Image.new('RGBA', (128, 128), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    base_color = (102, 179, 77)  # Green

    for x in range(128):
        for y in range(128):
            noise = random.uniform(-15, 15)
            r = max(0, min(255, int(base_color[0] + noise)))
            g = max(0, min(255, int(base_color[1] + noise)))
            b = max(0, min(255, int(base_color[2] + noise)))
            img.putpixel((x, y), (r, g, b, 255))

    # Add grass details
    for _ in range(50):
        px = random.randint(0, 127)
        py = random.randint(0, 127)
        detail_color = (77, 153, 51)
        if px < 127:
            img.putpixel((px + 1, py), detail_color + (255,))
        if py < 127:
            img.putpixel((px, py + 1), detail_color + (255,))

    img.save("assets/img/tiles/grass.png")
    print("Generated: grass.png")

def generate_forest_tile():
    img = Image.new('RGBA', (128, 128), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    base_color = (64, 128, 51)

    for x in range(128):
        for y in range(128):
            noise = random.uniform(-10, 10)
            r = max(0, min(255, int(base_color[0] + noise)))
            g = max(0, min(255, int(base_color[1] + noise)))
            b = max(0, min(255, int(base_color[2] + noise)))
            img.putpixel((x, y), (r, g, b, 255))

    # Draw trees
    tree_positions = [(32, 40), (80, 35), (55, 70), (95, 85), (25, 90)]
    for pos in tree_positions:
        # Trunk
        trunk_color = (102, 64, 38)
        for tx in range(4):
            for ty in range(8):
                px = int(pos[0]) + tx
                py = int(pos[1]) + ty + 20
                if 0 <= px < 128 and 0 <= py < 128:
                    img.putpixel((px, py), trunk_color + (255,))

        # Tree top (circle)
        leaf_color = (38, 115, 26)
        cx, cy = int(pos[0] + 2), int(pos[1] + 15)
        for dx in range(-12, 13):
            for dy in range(-12, 13):
                if dx * dx + dy * dy < 100:
                    px, py = cx + dx, cy + dy
                    if 0 <= px < 128 and 0 <= py < 128:
                        variation = random.uniform(-15, 15)
                        r = max(0, min(255, int(leaf_color[0] + variation)))
                        g = max(0, min(255, int(leaf_color[1] + variation)))
                        b = max(0, min(255, int(leaf_color[2] + variation)))
                        img.putpixel((px, py), (r, g, b, 255))

    img.save("assets/img/tiles/forest.png")
    print("Generated: forest.png")

def generate_mountain_tile():
    img = Image.new('RGBA', (128, 128), (153, 179, 204))
    draw = ImageDraw.Draw(img)

    mountain_color = (128, 115, 102)
    snow_color = (242, 242, 255)

    for x in range(128):
        if x < 64:
            height = int(80 - abs(x - 32) * 1.5)
        else:
            height = int(70 - abs(x - 96) * 1.2)

        if height > 0:
            for y in range(128 - height, 128):
                py = 127 - y
                if py > height - 20:
                    c = snow_color
                else:
                    noise = random.uniform(-15, 15)
                    c = tuple(max(0, min(255, int(mountain_color[i] + noise))) for i in range(3))
                img.putpixel((x, y), c + (255,))

    img.save("assets/img/tiles/mountain.png")
    print("Generated: mountain.png")

def generate_water_tile():
    img = Image.new('RGBA', (128, 128), (0, 0, 0, 0))
    base_color = (51, 128, 204)

    for x in range(128):
        for y in range(128):
            wave = math.sin(x * 0.1 + y * 0.05) * 25
            noise = random.uniform(-8, 8)
            r = max(0, min(255, int(base_color[0] + wave * 0.5 + noise)))
            g = max(0, min(255, int(base_color[1] + wave * 0.5 + noise)))
            b = max(0, min(255, int(base_color[2] + noise)))
            img.putpixel((x, y), (r, g, b, 255))

    img.save("assets/img/tiles/water.png")
    print("Generated: water.png")

def generate_empty_lot_tile():
    img = Image.new('RGBA', (128, 128), (0, 0, 0, 0))
    base_color = (191, 179, 153)

    for x in range(128):
        for y in range(128):
            noise = random.uniform(-15, 15)
            r = max(0, min(255, int(base_color[0] + noise)))
            g = max(0, min(255, int(base_color[1] + noise)))
            b = max(0, min(255, int(base_color[2] + noise)))
            img.putpixel((x, y), (r, g, b, 255))

    # Add pebbles
    for _ in range(20):
        px = random.randint(0, 127)
        py = random.randint(0, 127)
        pebble_color = (140, 128, 115)
        img.putpixel((px, py), pebble_color + (255,))

    img.save("assets/img/tiles/empty_lot.png")
    print("Generated: empty_lot.png")

def generate_house_texture():
    img = Image.new('RGBA', (128, 128), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    wall_color = (217, 191, 153)
    roof_color = (179, 89, 64)
    door_color = (102, 64, 38)
    window_color = (179, 204, 230)

    # Walls
    draw.rectangle([30, 50, 97, 89], fill=wall_color)

    # Roof (triangle)
    draw.polygon([(20, 50), (64, 20), (107, 50)], fill=roof_color)

    # Door
    draw.rectangle([55, 65, 72, 89], fill=door_color)

    # Windows
    draw.rectangle([38, 58, 47, 67], fill=window_color)
    draw.rectangle([80, 58, 89, 67], fill=window_color)

    img.save("assets/img/buildings/house.png")
    print("Generated: house.png")

def generate_farm_texture():
    img = Image.new('RGBA', (128, 128), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    soil_color = (128, 89, 51)
    plant_color = (102, 179, 51)

    for row in range(3):
        for col in range(3):
            base_x = 20 + col * 35
            base_y = 40 + row * 25

            # Soil plot
            draw.rectangle([base_x, base_y, base_x + 29, base_y + 19], fill=soil_color)

            # Plants
            for i in range(4):
                px = base_x + 5 + i * 7
                py = base_y + 5
                draw.ellipse([px-2, py-4, px+2, py+4], fill=plant_color)

    img.save("assets/img/buildings/farm.png")
    print("Generated: farm.png")

def generate_lumber_camp_texture():
    img = Image.new('RGBA', (128, 128), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    wood_color = (128, 89, 51)
    roof_color = (102, 77, 51)

    # Main structure
    draw.rectangle([35, 45, 92, 84], fill=wood_color)

    # Roof
    draw.rectangle([30, 35, 97, 44], fill=roof_color)

    # Logs stacked
    for i in range(5):
        lx = 20 + i * 8
        draw.rectangle([lx, 75, lx + 5, 84], fill=wood_color)

    img.save("assets/img/buildings/lumber_camp.png")
    print("Generated: lumber_camp.png")

def generate_mine_texture():
    img = Image.new('RGBA', (128, 128), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    stone_color = (128, 128, 140)
    dark_color = (77, 77, 89)
    wood_color = (102, 64, 38)

    # Mine entrance
    draw.rectangle([30, 40, 97, 89], fill=stone_color)

    # Dark entrance
    draw.rectangle([45, 55, 82, 89], fill=dark_color)

    # Wooden supports
    draw.rectangle([40, 40, 42, 89], fill=wood_color)
    draw.rectangle([86, 40, 88, 89], fill=wood_color)

    img.save("assets/img/buildings/mine.png")
    print("Generated: mine.png")

def generate_fishing_hut_texture():
    img = Image.new('RGBA', (128, 128), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    wood_color = (153, 115, 77)
    roof_color = (128, 102, 77)
    water_color = (77, 153, 230)

    # Water area
    for x in range(128):
        for y in range(80, 128):
            wave = math.sin(x * 0.1) * 10
            r = max(0, min(255, int(77 + wave)))
            g = max(0, min(255, int(153 + wave)))
            b = 230
            img.putpixel((x, y), (r, g, b, 255))

    # Hut on stilts
    draw.rectangle([40, 35, 87, 69], fill=wood_color)

    # Roof
    draw.rectangle([35, 25, 92, 34], fill=roof_color)

    # Stilts
    draw.rectangle([45, 70, 47, 84], fill=wood_color)
    draw.rectangle([81, 70, 83, 84], fill=wood_color)

    img.save("assets/img/buildings/fishing_hut.png")
    print("Generated: fishing_hut.png")

def generate_inn_texture():
    img = Image.new('RGBA', (128, 128), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    wall_color = (204, 179, 140)
    roof_color = (153, 77, 51)
    door_color = (89, 51, 26)
    sign_color = (230, 204, 128)

    # Main building
    draw.rectangle([20, 45, 107, 94], fill=wall_color)

    # Roof
    draw.rectangle([15, 30, 112, 44], fill=roof_color)

    # Door
    draw.rectangle([55, 65, 72, 94], fill=door_color)

    # Sign
    draw.rectangle([75, 50, 99, 64], fill=sign_color)

    img.save("assets/img/buildings/inn.png")
    print("Generated: inn.png")

def generate_resource_icon(name, color):
    img = Image.new('RGBA', (32, 32), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    center = (16, 16)

    # Background circle
    for x in range(32):
        for y in range(32):
            dist = math.sqrt((x - center[0])**2 + (y - center[1])**2)
            if dist < 14:
                img.putpixel((x, y), color + (255,))
            elif dist < 16:
                img.putpixel((x, y), (51, 51, 51, 255))

    img.save(f"assets/img/ui/{name}.png")
    print(f"Generated: {name}.png")

def generate_ui_icons():
    generate_resource_icon("wood", (153, 102, 51))
    generate_resource_icon("stone", (140, 140, 153))
    generate_resource_icon("food", (230, 179, 77))
    generate_resource_icon("tech", (77, 153, 230))
    generate_resource_icon("population", (230, 128, 128))

def main():
    ensure_dirs()
    print("Generating tile textures...")
    generate_grass_tile()
    generate_forest_tile()
    generate_mountain_tile()
    generate_water_tile()
    generate_empty_lot_tile()

    print("\nGenerating building textures...")
    generate_house_texture()
    generate_farm_texture()
    generate_lumber_camp_texture()
    generate_mine_texture()
    generate_fishing_hut_texture()
    generate_inn_texture()

    print("\nGenerating UI icons...")
    generate_ui_icons()

    print("\nAll assets generated!")

if __name__ == "__main__":
    main()
