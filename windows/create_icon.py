from PIL import Image, ImageDraw

# Original Hojom Tank mark: compact, high-contrast tank silhouette.
S = 256
im = Image.new("RGBA", (S, S), (13, 23, 18, 255))
d = ImageDraw.Draw(im)
d.rounded_rectangle((8, 8, 248, 248), radius=48, fill=(25, 42, 30), outline=(196, 157, 65), width=7)
# Ground / shadow
d.ellipse((35, 173, 222, 224), fill=(8, 13, 10, 180))
# Tracks
d.rounded_rectangle((42, 58, 82, 205), radius=17, fill=(23, 29, 24), outline=(133, 140, 113), width=5)
d.rounded_rectangle((174, 58, 214, 205), radius=17, fill=(23, 29, 24), outline=(133, 140, 113), width=5)
for y in range(76, 194, 20):
    d.line((48, y, 76, y), fill=(104, 112, 91), width=5)
    d.line((180, y, 208, y), fill=(104, 112, 91), width=5)
# Armored hull
d.rounded_rectangle((68, 72, 188, 190), radius=25, fill=(74, 117, 57), outline=(179, 195, 137), width=6)
d.rounded_rectangle((84, 88, 172, 175), radius=19, fill=(99, 151, 72), outline=(43, 68, 37), width=4)
# Turret and forward barrel
d.rounded_rectangle((115, 25, 141, 117), radius=9, fill=(31, 43, 31), outline=(173, 184, 139), width=4)
d.ellipse((91, 88, 165, 159), fill=(122, 163, 86), outline=(31, 47, 30), width=7)
d.ellipse((111, 108, 145, 142), fill=(61, 91, 48), outline=(190, 199, 145), width=4)
# Headlights
d.ellipse((78, 160, 91, 173), fill=(255, 208, 103))
d.ellipse((165, 160, 178, 173), fill=(255, 208, 103))
im.save("windows/icon.ico", sizes=[(16,16),(24,24),(32,32),(48,48),(64,64),(128,128),(256,256)])
