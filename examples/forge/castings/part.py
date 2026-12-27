"""A part of a body, and the few ways in which one is made: turned on a lathe, bent, cut out of a block, and riveted."""

import math

import bmesh
import bpy
from mathutils import Matrix, Vector

IRON, PLATE, COPPER, BRASS, GLOW, WOOD, FACE, BLUED, CLOTH, LEATHER, ARC = range(11)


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
                bmesh.ops.bevel(
                    piece, geom=edges, offset=bevel, segments=2, affect='EDGES', profile=0.5, clamp_overlap=True
                )
            for face in piece.faces:
                face.material_index = material
                face.smooth = True
            mesh = bpy.data.meshes.new('piece')
            piece.to_mesh(mesh)
            piece.free()
            bm.from_mesh(mesh)
            bpy.data.meshes.remove(mesh)
        return self

    def turned(
        self, outline, material, foot, way=(0, 0, 1), sides=10, bevel=0.35, squash=1.0, hidden='', only_fine=False
    ):
        """What a lathe makes: (radius, distance along `way`) from one end to the other. The coarse one has no lid
        where `hidden` says that nobody sees one: at the 'foot', the 'top' or both.
        """
        frame = (
            Matrix.Translation(Vector(foot)) @ Vector((0, 0, 1)).rotation_difference(Vector(way)).to_matrix().to_4x4()
        )

        def build(bm, is_fine):
            count = sides * 4 if is_fine else sides
            rings = []
            for radius, along in outline:
                ring = []
                for i in range(count):
                    turn = (i + 0.5) * math.tau / count
                    # A coarse ring is a little wider, so that it holds as much as a round one.
                    wide = radius / math.cos(math.pi / count) if not is_fine else radius
                    ring.append(
                        bm.verts.new(frame @ Vector((wide * math.cos(turn) * squash, wide * math.sin(turn), along)))
                    )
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
                    corners.append(
                        bm.verts.new(lean @ Vector((x * half.x * wide[0], y * half.y * wide[1], z * half.z)))
                    )
            for face in ((0, 1, 2, 3), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)):
                bm.faces.new([corners[i] for i in face])

        return self.add(build, material, bevel)

    def limb(self, foot, top, radius, end, material, sides=7):
        """A rod from one place to another, open at both ends, as something always covers those."""
        foot, way = Vector(foot), Vector(top) - Vector(foot)
        return self.turned(
            [(radius, 0), (end, way.length)], material, foot, way=way, sides=sides, bevel=0.1, hidden='foot'
        )

    def rivets(self, places, way=None, radius=0.55, material=PLATE):
        """Heads of rivets. Only the skin has them. `way` is where they point, or else away from the part's middle."""
        for place in places:
            place = Vector(place)
            out = Vector(way) if way else Vector((place.x, place.y, 0)).normalized()

            def build(bm, _, place=place, out=out):
                bmesh.ops.create_uvsphere(bm, u_segments=10, v_segments=6, radius=radius)
                turn = Vector((0, 0, 1)).rotation_difference(out).to_matrix().to_4x4()
                bmesh.ops.transform(
                    bm, matrix=Matrix.Translation(place) @ turn @ Matrix.Diagonal((1, 1, 0.7, 1)), verts=bm.verts
                )

            self.add(build, material, only_fine=True)
        return self


def around(radius, z, count, start=0.0, middle=(0.0, 0.0)):
    """So many places on a circle at that height. `start` is how much of a turn the first one is along."""
    turns = [(start + i / count) * math.tau for i in range(count)]
    return [(middle[0] + radius * math.cos(t), middle[1] + radius * math.sin(t), z) for t in turns]


def bar(foot, top, radius):
    """Builds a rod from one place to another, for `Part.add`."""
    foot, top = Vector(foot), Vector(top)

    def build(bm, _):
        turn = Vector((0, 0, 1)).rotation_difference(top - foot).to_matrix().to_4x4()
        bmesh.ops.create_cone(
            bm, cap_ends=True, segments=10, radius1=radius, radius2=radius, depth=(top - foot).length
        )
        bmesh.ops.transform(bm, matrix=Matrix.Translation((foot + top) / 2) @ turn, verts=bm.verts)

    return build
