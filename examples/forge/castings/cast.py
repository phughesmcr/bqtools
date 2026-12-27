"""Casts the bodies that forge paints: their shapes, and what light and wear do to them.

    blender --background --factory-startup --python examples/forge/castings/cast.py -- FOLDER [NAME]

Building horde doesn't need this: what it writes is kept beside it. Run it after a change here. Each body becomes three
files:

- NAME.obj has a coarse shape for each part that moves by itself. The point `p` of a part is what it turns about.
- NAME.png is a map of its skin, baked from a fine shape with round edges and rivets. Red is how open a spot is to
  light, green how much of an edge it is, and blue which material it's of, in steps of 16.
- NAME_norm.png is which way the fine shape faces, for engines that light a skin by it: red to the right of the skin,
  green up.

Places are as Quake has them: x is ahead, y to the left and z up, in units. Only left limbs are here, as forge mirrors
them. The shapes are in automata.py, guns.py and founder.py.
"""

import math
import os
import sys

import bpy
import numpy

sys.dont_write_bytecode = True
sys.path.append(os.path.dirname(os.path.abspath(__file__)))
import automata  # noqa: E402
import founder  # noqa: E402
import guns  # noqa: E402

# How many texels wide and high a skin is, and those that nobody sees much of.
SIZE = 1024
SIZES = {'axe': 512, 'arcgun': 512, 'armour': 256, 'scuttle': 256, 'grenade': 256, 'rocket': 256, 'rivet': 256}
# How far out the light on a coarse shape starts to look for the fine one, in units. Hoops stand out further on the big
# ones.
REACHES = {'caster': 2.2, 'hammer': 2.2}


def to_object(name, bm, material):
    """Puts a shape into the scene."""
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
    share.inputs[1].default_value = 16 / 255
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
    """Lays the surfaces of all parts side by side on one skin."""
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
    """Makes the three files of a body."""
    size = SIZES.get(name, SIZE)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.name = name
    scene.render.engine, scene.cycles.device = 'CYCLES', 'CPU'
    scene.cycles.use_denoising, scene.cycles.seed = False, 1
    target = bpy.data.materials.new('target')
    target.use_nodes = True
    node = target.node_tree.nodes.new('ShaderNodeTexImage')
    target.node_tree.nodes.active = node
    coarse = [to_object(part.name, part.coarse, target) for part in parts]
    unwrap(coarse, size)
    for body in coarse:
        body.data.set_sharp_from_angle(angle=math.radians(48))
    fine = [to_object(part.name + '_fine', part.fine, target) for part in parts]
    # One sample for the materials, as there's nothing between two of them.
    light = baked(node, coarse, fine, shader(False), 64, size)
    stuff = baked(node, coarse, fine, shader(True), 1, size)
    ways = baked(node, coarse, fine, shader(True), 16, size, 'NORMAL') * 255
    # Eight steps of light are enough, as the ramps have no more, and make the file small.
    pixels = numpy.round(numpy.clip(light, 0, 1) * 7) / 7
    pixels[:, 2] = numpy.round(stuff[:, 2] * 255 / 16) * 16 / 255
    pixels[:, 3] = 1
    save(os.path.join(folder, name + '.png'), pixels, size)
    # What's nearly flat is flat, which makes this file small too.
    ways = numpy.round(ways / 3) * 3
    ways[(numpy.abs(ways[:, :2] - 127.5) < 5).all(axis=1), :3] = (128, 128, 255)
    ways[ways[:, 2] < 128, :3] = (128, 128, 255)
    ways[:, 3] = 255
    save(os.path.join(folder, name + '_norm.png'), ways / 255, size)
    write_obj(os.path.join(folder, name + '.obj'), name, parts, coarse, size)


def save(path, pixels, size):
    image = bpy.data.images.new('flat', size, size, alpha=False)
    image.colorspace_settings.name = 'Non-Color'
    image.pixels.foreach_set(pixels.ravel())
    image.filepath_raw, image.file_format = path, 'PNG'
    bpy.context.scene.render.image_settings.compression = 100
    image.save()


def baked(node, coarse, fine, material, samples, size, kind='EMIT'):
    """What each spot of the coarse shapes' skin sees of the fine ones, as rows of red, green, blue and alpha."""
    reach = REACHES.get(bpy.context.scene.name, 1.0)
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
        bpy.ops.object.bake(
            type=kind,
            use_selected_to_active=True,
            cage_extrusion=reach,
            max_ray_distance=reach * 3,
            margin=4,
            use_clear=i == 0,
        )
    pixels = numpy.empty(size * size * 4, dtype=numpy.float32)
    image.pixels.foreach_get(pixels)
    return pixels.reshape(-1, 4)


def write_obj(path, name, parts, bodies, size):
    """Writes the coarse shapes, each as an `o` with its point `p`. Places on the skin are in texels."""
    lines = [f'# {name}, cast by cast.py. Change it there.']
    places, spots, ways = 0, 0, 0
    for part, body in zip(parts, bodies):
        mesh = body.data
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


BODIES = {body.__name__: body for body in automata.ALL + guns.ALL + founder.ALL}


def main():
    arguments = sys.argv[sys.argv.index('--') + 1 :]
    for name in arguments[1:] or BODIES:
        bake(name, BODIES[name](), arguments[0])


main()
