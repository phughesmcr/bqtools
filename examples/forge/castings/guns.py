"""What the player holds, as the player sees it, and what comes out of it. Their muzzles are ahead, and the hand is at
about x = 14.
"""

import math

from mathutils import Vector

from part import ARC, BLUED, BRASS, COPPER, FACE, GLOW, IRON, LEATHER, PLATE, WOOD, Part, bar


def scattergun():
    """What the player begins with: a gun put together from what lies about in a foundry. Most of it is where the player
    sees it, from behind and above: a small boiler with its fire door, a dial on the left and a lever on the right.
    """
    body = Part('body', (14, 0, -14))
    body.turned(
        [(2.2, 0), (3.0, 0.7), (3.0, 8.6), (2.2, 9.8)], BLUED, (15, 0, -11.4), way=(1, 0, 0), sides=14, bevel=0.2
    )
    for x in (16.4, 22.0):
        body.turned(
            [(3.0, 0), (3.3, 0.15), (3.3, 1.0), (3.0, 1.15)],
            IRON,
            (x, 0, -11.4),
            way=(1, 0, 0),
            sides=14,
            bevel=0.1,
            only_fine=True,
        )
        body.rivets(
            [(x + 0.57, 3.3 * math.sin(t), -11.4 + 3.3 * math.cos(t)) for t in (-1.2, -0.72, -0.24, 0.24, 0.72, 1.2)],
            way=(0, 0, 1),
            radius=0.26,
        )
    # The door of the fire leans back towards the player. Its bars are only on the skin.
    back = Vector((-0.62, 0, 0.78)).normalized()
    door = Vector((15.4, 0.3, -8.2))
    body.turned(
        [(1.75, -2.2), (1.75, 0.35), (1.55, 0.6), (1.25, 0.6), (1.25, 0.3)],
        BRASS,
        door,
        way=back,
        sides=22,
        bevel=0.1,
        hidden='foot top',
    )
    body.turned(
        [(2.15, -2.0), (2.15, 0.1), (1.7, 0.25)], BLUED, door, way=back, sides=22, bevel=0.1, hidden='foot top'
    )
    body.turned([(1.27, 0.1), (1.27, 0.32)], GLOW, door, way=back, sides=14, bevel=0.0, hidden='foot')
    across = Vector((0, 1, 0)).cross(back)
    for off in (-0.6, 0.0, 0.6):
        middle = door + back * 0.5 + Vector((0, off, 0))
        body.add(bar(middle - across * 1.3, middle + across * 1.3, 0.13), IRON, only_fine=True)
    # A dial on a short pipe, turned to whoever holds the gun.
    look = Vector((-0.72, 0.1, 0.68)).normalized()
    dial = Vector((19.6, 3.2, -8.0))
    body.turned(
        [(0.5, 0), (0.5, 1.6)], COPPER, (20.4, 2.3, -9.9), way=(0, 0.45, 1), sides=6, bevel=0.0, hidden='foot top'
    )
    body.turned(
        [(1.0, -0.7), (1.5, -0.2), (1.5, 0.35), (1.25, 0.35), (1.25, 0.15)],
        BRASS,
        dial,
        way=look,
        sides=20,
        bevel=0.08,
        hidden='top',
    )
    body.turned([(1.26, 0.0), (1.26, 0.17)], FACE, dial, way=look, sides=12, bevel=0.0, hidden='foot')
    needle = Vector((0.3, 0.8, 0.35))
    needle = (needle - look * needle.dot(look)).normalized()
    body.add(bar(dial + look * 0.2 - needle * 0.3, dial + look * 0.2 + needle * 1.0, 0.1), IRON, only_fine=True)
    # The lever that lets the steam go, worn bright by a hand.
    body.turned([(0.9, 0), (0.9, 1.4)], IRON, (19.4, -3.2, -11.2), way=(0, -1, 0), sides=8, bevel=0.15, hidden='foot')
    body.turned(
        [(0.42, 0), (0.34, 5.0)],
        IRON,
        (19.4, -4.1, -11.2),
        way=(-0.45, -0.22, 1),
        sides=6,
        bevel=0.0,
        hidden='foot top',
    )
    body.turned(
        [(0.4, 0), (0.85, 0.5), (0.85, 1.1), (0.4, 1.6)],
        BRASS,
        (17.3, -5.1, -6.6),
        way=(-0.45, -0.22, 1),
        sides=14,
        bevel=0.15,
    )
    # The barrel is a pipe with a thick lip, and three fins to cool it.
    body.turned(
        [(1.7, 0), (1.55, 15.5)], IRON, (24.4, 0, -10.6), way=(1, 0, 0), sides=12, bevel=0.1, hidden='foot top'
    )
    for i in range(3):
        body.turned(
            [(2.5 - i * 0.12, 0), (2.5 - i * 0.12, 0.6)],
            BLUED,
            (25.4 + i * 1.7, 0, -10.6),
            way=(1, 0, 0),
            sides=12,
            bevel=0.12,
        )
    body.turned(
        [(1.7, 0), (2.4, 0.7), (2.5, 2.2), (2.1, 2.8), (1.45, 2.8), (1.4, 1.2)],
        BRASS,
        (39.4, 0, -10.6),
        way=(1, 0, 0),
        sides=12,
        bevel=0.15,
    )
    body.block((40.2, -0.3, -8.3), (41.2, 0.3, -7.2), IRON, bevel=0.1)
    # A copper line brings the gas along the left of the barrel. Straps hold it, and the tube for the shells below.
    body.turned(
        [(0.55, 0), (0.55, 14)], COPPER, (23.6, 2.3, -9.9), way=(1, -0.03, 0.02), sides=6, bevel=0.0, hidden='foot'
    )
    body.turned([(1.25, 0), (1.25, 13)], IRON, (24, 0, -13.6), way=(1, 0, 0), sides=8, bevel=0.1, hidden='foot')
    for x in (32.0, 36.6):
        body.block((x, -1.9, -14.6), (x + 0.9, 2.9, -8.7), IRON, taper=(1.0, 0.8), bevel=0.15)

    slide = Part('slide', (28, 0, -13.6))
    slide.turned(
        [(1.8, 0), (2.4, 0.7), (2.4, 5.4), (1.8, 6.0)], WOOD, (25.6, 0, -13.8), way=(1, 0, 0), sides=8, bevel=0.2
    )
    return [body, slide]


def axe():
    """A slag axe: a wedge of iron on a haft that hands have made smooth. Its edge is ahead."""
    axe = Part('axe', (26, -10, -30))
    axe.turned(
        [(0.75, 0), (0.95, 8), (0.7, 20), (0.85, 27)], WOOD, (25, -10, -34), way=(0.06, 0, 1), sides=8, bevel=0.0
    )
    for z in (-22, -20.6, -19.2):
        axe.turned(
            [(0.95, 0), (1.1, 0.2), (1.1, 1.0), (0.95, 1.2)],
            LEATHER,
            (25.8, -10, z),
            way=(0.06, 0, 1),
            sides=8,
            bevel=0.05,
        )
    axe.block((24.2, -11.3, -12.4), (29.4, -8.7, -7.4), IRON, taper=(0.95, 0.9), bevel=0.3)
    axe.block((29.0, -10.9, -13.2), (32.4, -9.1, -7.0), PLATE, taper=(1.0, 0.95), bevel=0.2)
    axe.block((32.0, -10.4, -15.0), (35.4, -9.6, -6.2), BLUED, taper=(0.9, 0.9), bevel=0.25)
    axe.block((20.4, -10.8, -11.2), (24.6, -9.2, -8.6), IRON, taper=(1.0, 0.9), bevel=0.3)
    axe.turned([(1.0, 0), (1.2, 0.3), (0.5, 0.9)], BRASS, (26.6, -10, -7.4), sides=8, bevel=0.1)
    axe.rivets([(26.8, -8.7, -10), (28.4, -8.7, -10)], way=(0, 1, 0), radius=0.35, material=BRASS)
    return [axe]


def riveter():
    """A gun for rivets: four barrels that turn, and a hopper on top that feeds them."""
    body = Part('body', (14, 0, -14))
    body.turned(
        [(2.2, 0), (3.5, 0.8), (3.5, 7.4), (2.8, 8.4)], BLUED, (14, 0, -11.6), way=(1, 0, 0), sides=14, bevel=0.2
    )
    for x in (15.2, 20.0):
        body.turned(
            [(3.5, 0), (3.85, 0.15), (3.85, 1.1), (3.5, 1.25)],
            IRON,
            (x, 0, -11.6),
            way=(1, 0, 0),
            sides=14,
            bevel=0.1,
            only_fine=True,
        )
    # The hopper has no lid, so that one sees the rivets, which are hot.
    for side in (-1, 1):
        body.block((15.6, side * 2.0 - 0.25, -8.6), (21.4, side * 2.0 + 0.25, -5.4), IRON, bevel=0.1)
    for x in (15.6, 21.2):
        body.block((x - 0.25, -2.2, -8.6), (x + 0.25, 2.2, -5.4), IRON, bevel=0.1)
    body.block((15.8, -1.8, -8.6), (21.0, 1.8, -6.2), BLUED, bevel=0.0)
    for i, (x, y) in enumerate(((16.6, -0.9), (17.4, 0.8), (18.6, -0.5), (19.6, 0.9), (20.2, -1.0))):
        body.turned(
            [(0.4, -0.8), (0.4, 0.4), (0.75, 0.5), (0.5, 1.0)],
            GLOW if i % 2 else BRASS,
            (x, y, -6.0),
            way=(0.5 - i * 0.2, 0.3 * (-1) ** i, 1),
            sides=7,
            bevel=0.0,
        )
    # Air comes through a hose on the left, and a dial says how much of it there is.
    body.turned([(0.7, 0), (0.7, 9)], COPPER, (12.6, 3.6, -13.2), way=(1, 0, 0.12), sides=7, bevel=0.0)
    for x in (13.4, 16.4, 19.4):
        body.turned(
            [(0.7, 0), (0.95, 0.1), (0.95, 0.7), (0.7, 0.8)],
            BRASS,
            (x, 3.6, -13.1 + (x - 13.4) * 0.12),
            way=(1, 0, 0.12),
            sides=8,
            bevel=0.05,
            only_fine=True,
        )
    look = Vector((-0.75, -0.1, 0.66)).normalized()
    dial = Vector((14.8, -2.9, -8.4))
    body.turned(
        [(1.0, -0.8), (1.4, -0.2), (1.4, 0.35), (1.15, 0.35), (1.15, 0.15)],
        BRASS,
        dial,
        way=look,
        sides=14,
        bevel=0.08,
        hidden='top',
    )
    body.turned([(1.16, 0.0), (1.16, 0.17)], FACE, dial, way=look, sides=12, bevel=0.0, hidden='foot')
    needle = Vector((0.3, -0.6, 0.35))
    needle = (needle - look * needle.dot(look)).normalized()
    body.add(bar(dial + look * 0.2 - needle * 0.3, dial + look * 0.2 + needle * 0.9, 0.1), IRON, only_fine=True)
    body.block((15.0, -0.9, -18.4), (17.6, 0.9, -14.4), WOOD, taper=(1.1, 1.0), bevel=0.3)

    barrels = Part('barrels', (22, 0, -11.6))
    for i in range(4):
        turn = (i + 0.5) * math.tau / 4
        y, z = 1.6 * math.sin(turn), -11.6 + 1.6 * math.cos(turn)
        barrels.turned(
            [(0.8, 0), (0.75, 17), (0.95, 17.2), (0.95, 18.4), (0.5, 18.4), (0.5, 17.4)],
            IRON,
            (22, y, z),
            way=(1, 0, 0),
            sides=7,
            bevel=0.08,
            hidden='foot',
        )
    for x, material in ((22.4, BRASS), (28.4, BLUED), (36.4, BRASS)):
        barrels.turned(
            [(2.4, 0), (2.8, 0.25), (2.8, 1.0), (2.4, 1.25)],
            material,
            (x, 0, -11.6),
            way=(1, 0, 0),
            sides=14,
            bevel=0.12,
        )
    return [body, barrels]


def mortar():
    """It throws bombs: a short and wide pipe with a drum of five chambers behind it."""
    body = Part('body', (14, 0, -14))
    body.turned([(1.6, 0), (2.4, 0.6), (2.4, 4.0)], IRON, (13, 0, -11.2), way=(1, 0, 0), sides=12, bevel=0.15)
    body.block((13.0, -1.2, -8.6), (27.0, 1.2, -6.9), IRON, taper=(0.98, 0.7), bevel=0.25)
    body.rivets([(x, 0, -6.95) for x in (14.4, 17.4, 23.4, 25.6)], way=(0, 0, 1), radius=0.35, material=BRASS)
    body.turned(
        [(3.1, 0), (3.1, 1.4), (2.7, 2.0), (2.7, 9.0), (3.4, 9.6), (3.5, 12.0), (3.1, 12.6), (2.3, 12.6), (2.2, 9.0)],
        PLATE,
        (24.6, 0, -11.2),
        way=(1, 0, 0),
        sides=16,
        bevel=0.15,
        hidden='foot',
    )
    for x in (27.6, 30.6):
        body.turned(
            [(2.7, 0), (3.05, 0.15), (3.05, 1.1), (2.7, 1.25)],
            BRASS,
            (x, 0, -11.2),
            way=(1, 0, 0),
            sides=16,
            bevel=0.1,
        )
    # A leaf to aim with, and a strap that keeps a hand from the hot pipe.
    body.block((22.6, -0.9, -7.0), (23.2, 0.9, -4.8), BRASS, taper=(1.0, 0.8), bevel=0.1)
    body.turned(
        [(3.2, 0), (3.3, 2.4)], LEATHER, (32.0, 0, -11.2), way=(1, 0, 0), sides=16, bevel=0.1, hidden='foot top'
    )
    body.block((13.8, -0.9, -18.0), (16.4, 0.9, -13.2), WOOD, taper=(1.1, 1.0), bevel=0.3)

    drum = Part('drum', (17, 0, -11.2))
    drum.turned(
        [(3.0, 0), (4.3, 0.5), (4.3, 6.6), (3.4, 7.2)], BLUED, (17.2, 0, -12.0), way=(1, 0, 0), sides=15, bevel=0.2
    )
    for i in range(5):
        turn = i * math.tau / 5
        out = Vector((0, math.sin(turn), math.cos(turn)))
        # A bomb looks out of the back of each chamber.
        drum.turned(
            [(1.15, 0), (1.15, 0.5), (0.7, 0.9)],
            BRASS,
            Vector((17.6, 0, -12.0)) + out * 2.7,
            way=(-1, 0, 0),
            sides=9,
            bevel=0.08,
            hidden='foot',
        )
        drum.block(
            Vector((18.6, 0, -12.0)) + out * 4.2 - Vector((0, 0.35, 0.35)),
            Vector((23.0, 0, -12.0)) + out * 4.2 + Vector((0, 0.35, 0.35)),
            IRON,
            bevel=0.15,
        )
    return [body, drum]


def arcgun():
    """Two rods of coal with an arc between them, from the lamps that stood in the yard."""
    body = Part('body', (14, 0, -14))
    body.block((13, -3.0, -15.4), (23, 3.0, -9.0), WOOD, taper=(0.98, 0.86), bevel=0.4)
    for x in (13.6, 21.0):
        body.block((x, -3.3, -15.7), (x + 1.2, 3.3, -8.7), BRASS, taper=(1.0, 0.86), bevel=0.2)
    # The coil is wound around a core that sticks out.
    body.turned([(1.0, 0), (1.0, 9)], IRON, (22.6, 0, -11.8), way=(1, 0, 0), sides=10, bevel=0.0, hidden='foot')
    for i in range(6):
        body.turned(
            [(1.6, 0), (2.4, 0.3), (2.4, 0.8), (1.6, 1.1)],
            COPPER,
            (23.2 + i * 1.25, 0, -11.8),
            way=(1, 0, 0),
            sides=12,
            bevel=0.1,
        )
    for side in (-1, 1):
        body.turned(
            [(1.0, 0), (1.0, 2.2), (0.6, 2.4), (0.55, 8.4), (0.2, 9.4)],
            BLUED,
            (30.6, side * 2.6, -11.8),
            way=(1, side * -0.24, 0),
            sides=8,
            bevel=0.05,
        )
        body.turned([(0.8, 0), (0.9, 0.5), (0.5, 1.4)], BRASS, (17.6, side * 1.6, -9.0), sides=8, bevel=0.1)
        body.limb((17.6, side * 1.6, -7.9), (30.8, side * 2.6, -10.8), 0.25, 0.25, COPPER, sides=5)
    body.turned(
        [(0.3, -1.4), (0.9, -0.4), (0.9, 0.4), (0.3, 1.4)], ARC, (39.6, 0, -11.8), way=(0, 1, 0), sides=7, bevel=0.0
    )
    return [body]


def grenade():
    """A bomb of iron with a fuse that burns."""
    bomb = Part('bomb', (0, 0, 0))
    bomb.turned(
        [(1.4, -3.2), (3.2, -2.0), (3.6, 0), (3.2, 2.0), (1.4, 3.2)],
        IRON,
        (0, 0, 0),
        way=(1, 0, 0),
        sides=10,
        bevel=0.2,
    )
    bomb.turned(
        [(3.6, -0.6), (3.9, -0.4), (3.9, 0.4), (3.6, 0.6)], BRASS, (0, 0, 0), way=(1, 0, 0), sides=10, bevel=0.1
    )
    bomb.turned([(0.9, 0), (0.7, 1.4)], GLOW, (-4.4, 0, 0), way=(1, 0, 0), sides=6, bevel=0.0)
    return [bomb]


def rocket():
    """A can on fins, which burns at its end."""
    rocket = Part('rocket', (0, 0, 0))
    rocket.turned(
        [(1.8, -8), (2.2, -7), (2.2, 3), (2.6, 3.4), (2.6, 4.6), (1.6, 7.4), (0.4, 9)],
        PLATE,
        (0, 0, 0),
        way=(1, 0, 0),
        sides=10,
        bevel=0.15,
    )
    rocket.turned(
        [(2.6, 3.5), (2.8, 3.7), (2.8, 4.3), (2.6, 4.5)], BRASS, (0, 0, 0), way=(1, 0, 0), sides=10, bevel=0.05
    )
    rocket.turned([(1.6, 0), (0.6, 1.8)], GLOW, (-7.8, 0, 0), way=(-1, 0, 0), sides=8, bevel=0.0)
    for low, high in (((-9, -4.8, -0.2), (-4.5, 4.8, 0.2)), ((-9, -0.2, -4.8), (-4.5, 0.2, 4.8))):
        rocket.block(low, high, COPPER, bevel=0.05)
    return [rocket]


def rivet():
    """What the riveter shoots. It's still hot at its end."""
    rivet = Part('rivet', (0, 0, 0))
    rivet.turned(
        [(0.2, 7), (0.55, 5.6), (0.55, -4.4), (1.1, -4.6), (0.9, -5.6)],
        IRON,
        (0, 0, 0),
        way=(1, 0, 0),
        sides=6,
        bevel=0.0,
    )
    rivet.turned([(0.62, 0), (0.62, 2.6)], GLOW, (2.4, 0, 0), way=(1, 0, 0), sides=6, bevel=0.0)
    return [rivet]


ALL = (scattergun, axe, riveter, mortar, arcgun, grenade, rocket, rivet)
