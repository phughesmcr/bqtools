"""Casts the bodies that forge paints: their shapes, and what light and wear do to them.

    blender --background --factory-startup --python examples/forge/castings/cast.py -- FOLDER [NAME]

Building horde doesn't need this: what it writes is kept beside it. Run it after a change here. Each body becomes two files:

- NAME.obj has a coarse shape for each part that moves by itself. The point `p` of a part is what it turns about.
- NAME.png is a map of its skin, baked from a fine shape with round edges and rivets. Red is how open a spot is to light,
  green how much of an edge it is, and blue which material it's of, in steps of 32.

Places are as Quake has them: x is ahead, y to the left and z up, in units. Only left limbs are here, as forge mirrors them.
"""
import math
import os
import sys

import bmesh
import bpy
import numpy
from mathutils import Matrix, Vector

IRON, PLATE, COPPER, BRASS, GLOW, WOOD, FACE, BLUED = range(8)
# How many texels wide and high a skin is. The gun is always near, so it has twice as many.
SIZES = {'stoker': 512, 'scattergun': 1024}


class Part:
    """A part of a body, cast twice: coarse for the game, and fine for its skin."""

    def __init__(self, name, pivot):
        self.name, self.pivot = name, Vector(pivot)
        self.coarse, self.fine = bmesh.new(), bmesh.new()

    def add(self, build, material, bevel=0.0, only_fine=False):
        """`build(bm, is_fine)` makes a closed shape. The fine one gets round edges."""
        for bm, is_fine in ((self.coarse, False), (self.fine, True)):
            if only_fine and not is_fine:
                continue
            piece = bmesh.new()
            build(piece, is_fine)
            bmesh.ops.recalc_face_normals(piece, faces=piece.faces)
            if is_fine and bevel:
                edges = [e for e in piece.edges if len(e.link_faces) == 2 and e.calc_face_angle() > 0.5]
                bmesh.ops.bevel(piece, geom=edges, offset=bevel, segments=2, affect='EDGES', profile=0.5, clamp_overlap=True)
            for face in piece.faces:
                face.material_index = material
                face.smooth = True
            mesh = bpy.data.meshes.new('piece')
            piece.to_mesh(mesh)
            piece.free()
            bm.from_mesh(mesh)
            bpy.data.meshes.remove(mesh)
        return self

    def turned(self, outline, material, foot, way=(0, 0, 1), sides=10, bevel=0.35, squash=1.0, hidden='',
               only_fine=False):
        """What a lathe makes: (radius, distance along `way`) from one end to the other. The coarse one has no lid where
        `hidden` says that nobody sees one: at the 'foot', the 'top' or both."""
        frame = Matrix.Translation(Vector(foot)) @ Vector((0, 0, 1)).rotation_difference(Vector(way)).to_matrix().to_4x4()

        def build(bm, is_fine):
            count = sides * 4 if is_fine else sides
            rings = []
            for radius, along in outline:
                ring = []
                for i in range(count):
                    turn = (i + 0.5) * math.tau / count
                    # A coarse ring is a little wider, so that it holds as much as a round one.
                    wide = radius / math.cos(math.pi / count) if not is_fine else radius
                    ring.append(bm.verts.new(frame @ Vector((wide * math.cos(turn) * squash, wide * math.sin(turn), along))))
                rings.append(ring)
            for low, high in zip(rings, rings[1:]):
                for i in range(count):
                    bm.faces.new((low[i], low[(i + 1) % count], high[(i + 1) % count], high[i]))
            for end, ring in (('foot', rings[0]), ('top', rings[-1])):
                if is_fine or end not in hidden:
                    bm.faces.new(ring)
        return self.add(build, material, bevel, only_fine)

    def block(self, low, high, material, taper=(1.0, 1.0), bevel=0.35, turn=0.0):
        """A box whose top is so much narrower along x and y. It leans by `turn` about y."""
        low, high = Vector(low), Vector(high)
        middle, half = (low + high) / 2, (high - low) / 2
        lean = Matrix.Translation(middle) @ Matrix.Rotation(turn, 4, 'Y')

        def build(bm, is_fine):
            corners = []
            for z in (-1, 1):
                wide = (1.0, 1.0) if z < 0 else taper
                for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
                    corners.append(bm.verts.new(lean @ Vector((x * half.x * wide[0], y * half.y * wide[1], z * half.z))))
            for face in ((0, 1, 2, 3), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)):
                bm.faces.new([corners[i] for i in face])
        return self.add(build, material, bevel)

    def rivets(self, places, way=None, radius=0.55, material=PLATE):
        """Heads of rivets. Only the skin has them. `way` is where they point: away from the part's upright middle, if none."""
        for place in places:
            place = Vector(place)
            out = Vector(way) if way else Vector((place.x, place.y, 0)).normalized()

            def build(bm, _, place=place, out=out):
                bmesh.ops.create_uvsphere(bm, u_segments=10, v_segments=6, radius=radius)
                turn = Vector((0, 0, 1)).rotation_difference(out).to_matrix().to_4x4()
                bmesh.ops.transform(bm, matrix=Matrix.Translation(place) @ turn @ Matrix.Diagonal((1, 1, 0.7, 1)), verts=bm.verts)
            self.add(build, material, only_fine=True)
        return self


def around(radius, z, count, start=0.0, middle=(0.0, 0.0)):
    turns = [(start + i / count) * math.tau for i in range(count)]
    return [(middle[0] + radius * math.cos(t), middle[1] + radius * math.sin(t), z) for t in turns]


def stoker():
    """The one that feeds the furnace: a boiler on legs, with a bell for a head and a shovel. As high as a man."""
    trunk = Part('trunk', (0, 0, 2))
    trunk.turned([(6, -2), (8.5, 0), (8.5, 3)], IRON, (0, 0, 0), sides=12)
    trunk.turned([(9.5, 3), (12, 9), (12.6, 16), (11.6, 23), (8, 28), (5, 29)], PLATE, (0, 0, 0), sides=12, hidden='foot')
    # Two hoops hold the boiler together. Only the skin has them.
    for z, radius in ((7.6, 11.3), (19.8, 11.9)):
        trunk.turned([(radius, 0), (radius + 0.6, 0.3), (radius + 0.6, 2.1), (radius, 2.4)], IRON, (0, 0, z), sides=12, bevel=0.2, only_fine=True)
        trunk.rivets(around(radius + 0.6, z + 1.2, 16, 1 / 32))
    # The door of its fire, and the bars that the glow comes through.
    trunk.block((9.5, -6, 8.4), (14.4, 6, 20.6), IRON, taper=(1.0, 0.72), bevel=0.5)
    trunk.block((14.0, -4.4, 10.2), (14.7, 4.4, 18.4), GLOW, taper=(1.0, 0.76), bevel=0.0)
    for y in (-3.0, -1.0, 1.0, 3.0):
        trunk.add(bar((14.6, y, 10.0), (14.6, y * 0.8, 18.8), 0.42), IRON, only_fine=True)
    trunk.rivets([(14.4, y, z) for y, z in ((-5.2, 9.2), (5.2, 9.2), (-3.9, 19.7), (3.9, 19.7))], way=(1, 0, 0), radius=0.5)
    # A flue on its back, bent by a blow.
    trunk.turned([(2.4, 0), (2.4, 13)], COPPER, (-9.5, 4.5, 17), way=(-0.16, 0.05, 1), sides=7, bevel=0.2, hidden='foot top')
    trunk.turned([(3.1, 0), (3.1, 2.2)], COPPER, (-11.5, 5.1, 29.0), way=(-0.16, 0.05, 1), sides=7, bevel=0.2)
    # A gauge, which hands have kept bright.
    trunk.turned([(2.3, 0), (2.3, 1.4)], BRASS, (7.6, 7.6, 18.0), way=(0.7, 0.7, 0.1), sides=8, bevel=0.3, hidden='foot')

    head = Part('head', (1, 0, 28))
    head.turned([(4.4, 0), (4.6, 3)], IRON, (1, 0, 26.5), sides=8, hidden='foot top')
    head.turned([(8.8, 0), (8.6, 1.6), (6.7, 3.4), (5.9, 8.4), (4.2, 11.4), (1.4, 12.6)], PLATE, (1.5, 0, 28.5), way=(0.16, 0, 1), sides=12, hidden='top')
    head.turned([(1.5, 0), (1.9, 1.2), (0.7, 2.6)], BRASS, (3.4, 0, 40.8), way=(0.16, 0, 1), sides=6, bevel=0.2, hidden='foot')
    head.block((6.9, -4.0, 33.4), (9.2, 4.0, 35.2), GLOW, bevel=0.0, turn=0.1)
    head.block((6.4, -4.8, 35.2), (10.4, 4.8, 36.6), IRON, taper=(0.8, 0.9), bevel=0.3, turn=0.1)
    head.rivets([(1.5 + x, y, 29.3) for x, y, _ in around(8.7, 0, 14)])

    upper = Part('upper', (0, 15.5, 23))
    upper.turned([(2.6, -4.8), (5.0, -2.6), (5.6, 0.4), (4.4, 3.2), (1.6, 4.8)], PLATE, (0, 15.5, 23.0), way=(0, 0.35, 1), sides=9)
    upper.turned([(2.5, 0), (2.8, 10)], IRON, (0, 16.4, 10.5), sides=7, hidden='foot top')

    lower = Part('lower', (0, 16.4, 11))
    lower.turned([(2.4, -3.2), (3.2, -2.4), (3.2, 2.4), (2.4, 3.2)], BRASS, (0, 16.4, 11), way=(0, 1, 0), sides=8)
    lower.turned([(2.6, 0), (4.1, 1.6), (3.9, 8.4), (2.9, 10.4)], PLATE, (0, 16.4, -0.4), sides=8, hidden='top')
    lower.rivets([(x, y, 2.4) for x, y, _ in around(4.1, 0, 8, 0, (0, 16.4))], radius=0.45)
    # Two fingers and a thumb, bent around whatever it holds.
    lower.block((1.0, 13.8, -5.0), (3.6, 19.0, 0.4), IRON, taper=(1.2, 0.9))
    lower.block((-3.2, 14.6, -4.4), (-1.2, 18.2, 0.4), IRON, taper=(1.3, 1.0))

    shovel = Part('shovel', (0, 16.4, -2.4))
    shovel.turned([(0.95, -17), (0.95, 21)], WOOD, (0, 16.4, -2.4), way=(1, 0, 0), sides=6, bevel=0.0)
    shovel.turned([(1.5, 0), (1.9, 6)], IRON, (16, 16.4, -2.4), way=(1, 0, 0), sides=6, bevel=0.2, hidden='top')
    shovel.block((20, 11.0, -4.0), (34, 21.8, -2.6), IRON, taper=(0.98, 0.94), bevel=0.3)
    shovel.block((20, 10.6, -3.0), (32, 11.6, 0.2), IRON, bevel=0.3)
    shovel.block((20, 21.2, -3.0), (32, 22.2, 0.2), IRON, bevel=0.3)
    shovel.block((19.4, 11.0, -3.6), (20.6, 21.8, 0.6), IRON, bevel=0.3)

    thigh = Part('thigh', (0, 6.5, -1))
    thigh.turned([(2.6, -3.4), (3.7, -2.4), (3.7, 2.4), (2.6, 3.4)], BRASS, (0, 6.5, -1), way=(0, 1, 0), sides=8)
    thigh.turned([(2.8, 0), (3.7, 2.0), (3.6, 8.5)], PLATE, (0, 6.5, -11.0), sides=8, hidden='foot top')

    shin = Part('shin', (0, 6.5, -11.5))
    shin.turned([(2.2, -3.0), (3.0, -2.2), (3.0, 2.2), (2.2, 3.0)], IRON, (0, 6.5, -11.5), way=(0, 1, 0), sides=8)
    shin.turned([(4.6, 0), (3.9, 3.4), (2.7, 8.4)], PLATE, (0, 6.5, -21.4), sides=8, hidden='top')

    foot = Part('foot', (0, 6.5, -20.4))
    foot.block((-5.4, 2.4, -24.0), (8.6, 10.6, -20.0), IRON, taper=(0.72, 0.84), bevel=0.5)
    foot.rivets([(6.0, 4.0, -20.9), (6.0, 9.0, -20.9)], way=(0.4, 0, 1), radius=0.5)
    return [trunk, head, upper, lower, shovel, thigh, shin, foot]


def scattergun():
    """What the player begins with: a gun put together from what lies about in a foundry. Most of it is where the player sees
    it, from behind and above: a small boiler with its fire door, a dial on the left of it and a lever on the right."""
    body = Part('body', (14, 0, -14))
    body.turned([(2.2, 0), (3.0, 0.7), (3.0, 8.6), (2.2, 9.8)], BLUED, (15, 0, -11.4), way=(1, 0, 0), sides=14, bevel=0.2)
    for x in (16.4, 22.0):
        body.turned([(3.0, 0), (3.3, 0.15), (3.3, 1.0), (3.0, 1.15)], IRON, (x, 0, -11.4), way=(1, 0, 0), sides=14, bevel=0.1, only_fine=True)
        body.rivets([(x + 0.57, 3.3 * math.sin(t), -11.4 + 3.3 * math.cos(t)) for t in (-1.2, -0.72, -0.24, 0.24, 0.72, 1.2)],
                    way=(0, 0, 1), radius=0.26)
    # The door of the fire leans back towards the player. Its bars are only on the skin.
    back = Vector((-0.62, 0, 0.78)).normalized()
    door = Vector((15.4, 0.3, -8.2))
    body.turned([(1.75, -2.2), (1.75, 0.35), (1.55, 0.6), (1.25, 0.6), (1.25, 0.3)], BRASS, door, way=back, sides=14, bevel=0.1, hidden='foot top')
    body.turned([(2.15, -2.0), (2.15, 0.1), (1.7, 0.25)], BLUED, door, way=back, sides=14, bevel=0.1, hidden='foot top')
    body.turned([(1.27, 0.1), (1.27, 0.32)], GLOW, door, way=back, sides=14, bevel=0.0, hidden='foot')
    across = Vector((0, 1, 0)).cross(back)
    for off in (-0.6, 0.0, 0.6):
        middle = door + back * 0.5 + Vector((0, off, 0))
        body.add(bar(middle - across * 1.3, middle + across * 1.3, 0.13), IRON, only_fine=True)
    # A dial on a short pipe, turned to whoever holds the gun.
    look = Vector((-0.72, 0.1, 0.68)).normalized()
    dial = Vector((19.6, 3.2, -8.0))
    body.turned([(0.5, 0), (0.5, 1.6)], COPPER, (20.4, 2.3, -9.9), way=(0, 0.45, 1), sides=6, bevel=0.0, hidden='foot top')
    body.turned([(1.0, -0.7), (1.5, -0.2), (1.5, 0.35), (1.25, 0.35), (1.25, 0.15)], BRASS, dial, way=look, sides=12, bevel=0.08, hidden='top')
    body.turned([(1.26, 0.0), (1.26, 0.17)], FACE, dial, way=look, sides=12, bevel=0.0, hidden='foot')
    needle = Vector((0.3, 0.8, 0.35))
    needle = (needle - look * needle.dot(look)).normalized()
    body.add(bar(dial + look * 0.2 - needle * 0.3, dial + look * 0.2 + needle * 1.0, 0.1), IRON, only_fine=True)
    # The lever that lets the steam go, worn bright by a hand.
    body.turned([(0.9, 0), (0.9, 1.4)], IRON, (19.4, -3.2, -11.2), way=(0, -1, 0), sides=8, bevel=0.15, hidden='foot')
    body.turned([(0.42, 0), (0.34, 5.0)], IRON, (19.4, -4.1, -11.2), way=(-0.45, -0.22, 1), sides=6, bevel=0.0, hidden='foot top')
    body.turned([(0.4, 0), (0.85, 0.5), (0.85, 1.1), (0.4, 1.6)], BRASS, (17.3, -5.1, -6.6), way=(-0.45, -0.22, 1), sides=8, bevel=0.15)
    # The barrel is a pipe with a thick lip, and three fins to cool it.
    body.turned([(1.7, 0), (1.55, 15.5)], IRON, (24.4, 0, -10.6), way=(1, 0, 0), sides=12, bevel=0.1, hidden='foot top')
    for i in range(3):
        body.turned([(2.5 - i * 0.12, 0), (2.5 - i * 0.12, 0.6)], BLUED, (25.4 + i * 1.7, 0, -10.6), way=(1, 0, 0), sides=12, bevel=0.12)
    body.turned([(1.7, 0), (2.4, 0.7), (2.5, 2.2), (2.1, 2.8), (1.45, 2.8), (1.4, 1.2)], BRASS, (39.4, 0, -10.6), way=(1, 0, 0), sides=12, bevel=0.15)
    body.block((40.2, -0.3, -8.3), (41.2, 0.3, -7.2), IRON, bevel=0.1)
    # A copper line brings the gas along the left of the barrel. Straps hold it, and the tube for the shells below.
    body.turned([(0.55, 0), (0.55, 14)], COPPER, (23.6, 2.3, -9.9), way=(1, -0.03, 0.02), sides=6, bevel=0.0, hidden='foot')
    body.turned([(1.25, 0), (1.25, 13)], IRON, (24, 0, -13.6), way=(1, 0, 0), sides=8, bevel=0.1, hidden='foot')
    for x in (32.0, 36.6):
        body.block((x, -1.9, -14.6), (x + 0.9, 2.9, -8.7), IRON, taper=(1.0, 0.8), bevel=0.15)

    slide = Part('slide', (28, 0, -13.6))
    slide.turned([(1.8, 0), (2.4, 0.7), (2.4, 5.4), (1.8, 6.0)], WOOD, (25.6, 0, -13.8), way=(1, 0, 0), sides=8, bevel=0.2)
    return [body, slide]


def bar(foot, top, radius):
    foot, top = Vector(foot), Vector(top)

    def build(bm, _):
        turn = Vector((0, 0, 1)).rotation_difference(top - foot).to_matrix().to_4x4()
        bmesh.ops.create_cone(bm, cap_ends=True, segments=10, radius1=radius, radius2=radius, depth=(top - foot).length)
        bmesh.ops.transform(bm, matrix=Matrix.Translation((foot + top) / 2) @ turn, verts=bm.verts)
    return build


def to_object(name, bm, material):
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    body = bpy.data.objects.new(name, mesh)
    # Each face keeps its number for the material, which the shader reads.
    numbers = mesh.attributes.new('stuff', 'FLOAT', 'FACE')
    numbers.data.foreach_set('value', [float(p.material_index) for p in mesh.polygons])
    for polygon in mesh.polygons:
        polygon.material_index = 0
    mesh.materials.append(material)
    bpy.context.scene.collection.objects.link(body)
    return body


def shader(only_stuff):
    """Shines with what the skin has to know: blue as the text at the top says, or red and green."""
    material = bpy.data.materials.new('skin')
    material.use_nodes = True
    nodes, links = material.node_tree.nodes, material.node_tree.links
    nodes.clear()

    def shade(distance, inside):
        node = nodes.new('ShaderNodeAmbientOcclusion')
        node.samples, node.inside, node.only_local = 32, inside, True
        node.inputs['Distance'].default_value = distance
        return node.outputs['AO']
    stuff = nodes.new('ShaderNodeAttribute')
    stuff.attribute_name = 'stuff'
    share = nodes.new('ShaderNodeMath')
    share.operation = 'MULTIPLY'
    share.inputs[1].default_value = 32 / 255
    links.new(stuff.outputs['Fac'], share.inputs[0])
    edge = nodes.new('ShaderNodeMath')
    edge.operation = 'SUBTRACT'
    edge.inputs[0].default_value = 1.0
    # From within, it's an edge that has little room around it.
    links.new(shade(1.0, True), edge.inputs[1])
    mixed = nodes.new('ShaderNodeCombineColor')
    if only_stuff:
        links.new(share.outputs[0], mixed.inputs[2])
    else:
        links.new(shade(9.0, False), mixed.inputs[0])
        links.new(edge.outputs[0], mixed.inputs[1])
    shine, out = nodes.new('ShaderNodeEmission'), nodes.new('ShaderNodeOutputMaterial')
    links.new(mixed.outputs[0], shine.inputs['Color'])
    links.new(shine.outputs[0], out.inputs['Surface'])
    return material


def unwrap(bodies, size):
    bpy.ops.object.select_all(action='DESELECT')
    for body in bodies:
        body.select_set(True)
    bpy.context.view_layer.objects.active = bodies[0]
    bpy.ops.object.mode_set(mode='EDIT')
    bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.uv.smart_project(angle_limit=math.radians(55), island_margin=0.0, scale_to_bounds=False)
    bpy.ops.uv.select_all(action='SELECT')
    bpy.ops.uv.average_islands_scale()
    bpy.ops.uv.pack_islands(margin=4 / size, margin_method='FRACTION', rotate=True)
    bpy.ops.object.mode_set(mode='OBJECT')


def bake(name, parts, folder):
    size = SIZES[name]
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.render.engine, scene.cycles.device = 'CYCLES', 'CPU'
    scene.cycles.use_denoising, scene.cycles.seed = False, 1
    target = bpy.data.materials.new('target')
    target.use_nodes = True
    node = target.node_tree.nodes.new('ShaderNodeTexImage')
    target.node_tree.nodes.active = node
    coarse = [to_object(part.name, part.coarse, target) for part in parts]
    unwrap(coarse, size)
    fine = [to_object(part.name + '_fine', part.fine, target) for part in parts]
    # One sample for the materials, as there's nothing between two of them.
    light = baked(node, coarse, fine, shader(False), 64, size)
    stuff = baked(node, coarse, fine, shader(True), 1, size)
    # Eight steps of light are enough, as the ramps have no more, and make the file small.
    pixels = numpy.round(numpy.clip(light, 0, 1) * 7) / 7
    pixels[:, 2] = numpy.round(stuff[:, 2] * 255 / 32) * 32 / 255
    pixels[:, 3] = 1
    flat = bpy.data.images.new(name + '_flat', size, size, alpha=False)
    flat.colorspace_settings.name = 'Non-Color'
    flat.pixels.foreach_set(pixels.ravel())
    flat.filepath_raw, flat.file_format = os.path.join(folder, name + '.png'), 'PNG'
    scene.render.image_settings.compression = 100
    flat.save()
    write_obj(os.path.join(folder, name + '.obj'), name, parts, coarse, size)


def baked(node, coarse, fine, material, samples, size):
    bpy.context.scene.cycles.samples = samples
    image = bpy.data.images.new('baked', size, size, alpha=False, float_buffer=True)
    image.colorspace_settings.name = 'Non-Color'
    node.image = image
    for i, (low, high) in enumerate(zip(coarse, fine)):
        high.data.materials[0] = material
        # The others are out of the way, so that a part is as clean when it has fallen off.
        for body in coarse + fine:
            body.hide_render = body not in (low, high)
        bpy.ops.object.select_all(action='DESELECT')
        high.select_set(True)
        low.select_set(True)
        bpy.context.view_layer.objects.active = low
        bpy.ops.object.bake(type='EMIT', use_selected_to_active=True, cage_extrusion=1.0, max_ray_distance=4.0, margin=4,
                            use_clear=i == 0)
    pixels = numpy.empty(size * size * 4, dtype=numpy.float32)
    image.pixels.foreach_get(pixels)
    return pixels.reshape(-1, 4)


def write_obj(path, name, parts, bodies, size):
    lines = [f'# {name}, cast by cast.py. Change it there.']
    places, spots, ways = 0, 0, 0
    for part, body in zip(parts, bodies):
        mesh = body.data
        mesh.set_sharp_from_angle(angle=math.radians(48))
        mesh.calc_loop_triangles()
        lines.append(f'o {part.name}')
        lines.append('v ' + ' '.join(f'{x:g}' for x in part.pivot))
        lines.append(f'p {places + 1}')
        places += 1
        lines += [f'v {v.co.x:.2f} {v.co.y:.2f} {v.co.z:.2f}' for v in mesh.vertices]
        uvs, normals, faces = {}, {}, []
        for triangle in mesh.loop_triangles:
            corners = []
            for loop in triangle.loops:
                uv = mesh.uv_layers.active.data[loop].uv
                spot = f'vt {uv.x * size:.0f} {uv.y * size:.0f}'
                way = 'vn {:.2f} {:.2f} {:.2f}'.format(*mesh.corner_normals[loop].vector)
                spot_at = uvs.setdefault(spot, len(uvs) + 1) + spots
                way_at = normals.setdefault(way, len(normals) + 1) + ways
                corners.append(f'{mesh.loops[loop].vertex_index + 1 + places}/{spot_at}/{way_at}')
            faces.append('f ' + ' '.join(corners))
        lines += list(uvs) + list(normals) + faces
        places, spots, ways = places + len(mesh.vertices), spots + len(uvs), ways + len(normals)
    with open(path, 'w') as file:
        file.write('\n'.join(lines) + '\n')


BODIES = {'stoker': stoker, 'scattergun': scattergun}


def main():
    arguments = sys.argv[sys.argv.index('--') + 1:]
    for name in arguments[1:] or BODIES:
        bake(name, BODIES[name](), arguments[0])


main()
