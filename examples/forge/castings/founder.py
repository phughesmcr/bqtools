"""The player, who has worked here for long, in an apron of leather and a mask. And what one can pick up."""

from part import BLUED, BRASS, CLOTH, COPPER, FACE, GLOW, IRON, LEATHER, PLATE, WOOD, Part, around


def founder():
    trunk = Part('trunk', (0, 0, 1))
    trunk.turned(
        [(6.2, 0), (6.8, 4), (8.6, 12), (8.4, 17), (4.6, 20.4)],
        CLOTH,
        (0, 0, 0),
        sides=10,
        squash=0.68,
        hidden='foot top',
    )
    # The apron goes from the chest to the knees, with a belt around it.
    trunk.block((3.6, -5.0, 0), (6.6, 5.0, 15.4), LEATHER, taper=(0.9, 0.72), bevel=0.4)
    trunk.turned([(8.6, -8.6), (7.6, -3), (6.7, 1.2)], LEATHER, (0, 0, 0), sides=10, squash=0.78, hidden='foot top')
    trunk.turned([(7.5, 0.5), (7.5, 2.9)], BLUED, (0, 0, 0), sides=10, squash=0.86, bevel=0.15, hidden='foot top')
    trunk.block((6.0, -1.6, 0.4), (7.2, 1.6, 3.2), BRASS, bevel=0.25)
    for y in (-5.4, 5.4):
        trunk.block((-2.4, y - 1.4, -2.6), (2.2, y + 2.0 if y > 0 else y + 1.4, 1.4), LEATHER, bevel=0.4)
    # Straps cross the chest, and hold a bottle of air on the back.
    for side in (-1, 1):
        trunk.limb((5.6, side * 4.2, 13.6), (-0.5, side * 5.0, 19.6), 0.8, 0.8, LEATHER, sides=5)
    trunk.turned([(1.6, -0.6), (3.4, 0.6), (3.4, 11), (1.6, 12.6)], COPPER, (-8.4, 0, 3.4), sides=8, bevel=0.3)
    trunk.turned([(1.2, 0), (1.2, 1.4), (0.6, 2.0)], BRASS, (-8.4, 0, 15.8), sides=5, bevel=0.1, hidden='foot')
    for z in (5.6, 11.4):
        trunk.turned(
            [(3.4, 0), (3.8, 0.2), (3.8, 1.2), (3.4, 1.4)], IRON, (-8.4, 0, z), sides=10, bevel=0.1, only_fine=True
        )
    trunk.turned([(4.8, 0), (5.0, 0.6), (4.0, 2.6)], IRON, (0, 0, 18.6), sides=9, bevel=0.2, hidden='foot top')

    head = Part('head', (0, 0, 20.5))
    head.turned([(3.2, 0), (4.6, 1.6), (4.9, 5.4)], LEATHER, (0.2, 0, 19.8), sides=10, hidden='foot top')
    head.turned(
        [(6.2, 0), (6.3, 0.5), (5.4, 0.9), (5.2, 3.6), (3.6, 6.4), (0.6, 7.7)],
        PLATE,
        (0, 0, 25.6),
        sides=10,
        bevel=0.2,
        hidden='foot top',
    )
    head.block((-5.8, -0.5, 29.0), (4.4, 0.5, 33.8), IRON, taper=(0.6, 0.8), bevel=0.25)
    head.turned(
        [(2.3, 0), (2.4, 1.6), (1.7, 2.2)],
        BRASS,
        (3.6, 0, 21.9),
        way=(1, 0, -0.25),
        sides=7,
        bevel=0.12,
        hidden='foot',
    )
    for side in (-1, 1):
        look = (1, side * 0.32, 0)
        head.turned(
            [(1.7, 0), (1.8, 1.4), (1.3, 1.5)],
            BRASS,
            (3.6, side * 2.0, 24.5),
            way=look,
            sides=8,
            bevel=0.1,
            hidden='foot top',
        )
        head.turned(
            [(1.3, 0), (1.3, 1.3)], FACE, (3.6, side * 2.0, 24.5), way=look, sides=6, bevel=0.0, hidden='foot'
        )
        head.turned(
            [(1.3, 0), (1.3, 1.8)],
            IRON,
            (3.6, side * 2.3, 21.6),
            way=(0.6, side, -0.35),
            sides=6,
            bevel=0.1,
            hidden='foot',
        )

    upper = Part('upper', (0, 9.6, 16.6))
    upper.turned(
        [(3.0, -3.6), (4.4, -2.2), (4.2, 0.8), (1.2, 3.6)],
        PLATE,
        (0, 9.8, 16.4),
        way=(0, 0.4, 1),
        sides=8,
        hidden='foot',
    )
    upper.turned([(2.4, 0), (3.0, 7)], CLOTH, (0, 10.6, 7.6), sides=7, hidden='foot top')

    lower = Part('lower', (0, 10.6, 8.2))
    lower.turned([(1.9, 0), (3.0, 7.4), (2.6, 8.8)], LEATHER, (0, 10.6, 0), sides=8, hidden='foot')
    lower.block((-1.6, 9.0, -3.6), (2.0, 12.2, 0.8), LEATHER, taper=(1.1, 1.0), bevel=0.6)

    # What it holds looks the same whichever gun it is.
    gun = Part('tool', (0, 10.6, -1.8))
    gun.turned(
        [(1.4, 0), (2.0, 0.6), (2.0, 7.4), (1.3, 8.4)], BLUED, (-3.4, 10.6, 0.6), way=(1, 0, 0), sides=7, bevel=0.15
    )
    gun.turned(
        [(1.0, 0), (0.95, 13), (1.4, 13.4), (1.4, 15.2)],
        IRON,
        (4.6, 10.6, 0.8),
        way=(1, 0, 0),
        sides=6,
        bevel=0.1,
        hidden='foot',
    )
    gun.turned([(1.4, 0), (1.4, 4.8)], WOOD, (8.4, 10.6, -0.9), way=(1, 0, 0), sides=6, bevel=0.1)
    gun.block((-9.8, 9.8, -2.6), (-2.6, 11.4, 0.8), WOOD, taper=(1.0, 0.8), bevel=0.3, turn=0.16)

    thigh = Part('thigh', (0, 4.0, -0.6))
    thigh.turned([(2.8, 0), (3.8, 4), (4.0, 11.6)], CLOTH, (0, 4.2, -12), sides=8, hidden='foot top')
    shin = Part('shin', (0, 4.2, -11.6))
    shin.turned([(2.4, 0), (3.1, 5), (3.0, 10.2)], LEATHER, (0, 4.2, -21.6), sides=8, hidden='foot top')
    shin.turned(
        [(2.4, 0), (1.9, 0.9), (0.6, 1.5)],
        PLATE,
        (2.2, 4.2, -12.2),
        way=(1, 0, 0.1),
        sides=7,
        bevel=0.15,
        hidden='foot',
    )
    foot = Part('foot', (0, 4.2, -20.8))
    foot.block((-3.6, 1.6, -24), (6.6, 6.8, -20.2), LEATHER, taper=(0.66, 0.8), bevel=0.5)
    foot.block((3.4, 1.4, -24), (7.2, 7.0, -21.4), IRON, taper=(0.7, 0.86), bevel=0.4)
    return [trunk, head, upper, lower, gun, thigh, shin, foot]


def armour():
    """A breastplate on a stand."""
    plate = Part('armour', (0, 0, 14))
    plate.turned(
        [(8.0, 0), (8.6, 0.6), (7.4, 4), (9.6, 12), (8.8, 17), (5.0, 20), (4.4, 20)],
        PLATE,
        (0, 0, 5),
        sides=12,
        squash=0.62,
        bevel=0.3,
    )
    plate.turned(
        [(4.6, 0), (5.6, 0.5), (5.2, 2.4), (4.2, 2.6)], BRASS, (0, 0, 24.4), sides=12, squash=0.72, bevel=0.2
    )
    plate.turned([(7.7, 0), (8.3, 0.3), (8.3, 2.0), (7.7, 2.3)], LEATHER, (0, 0, 8), sides=12, squash=0.64, bevel=0.1)
    for side in (-1, 1):
        plate.turned(
            [(3.2, -3), (4.4, -1.6), (4.2, 1), (1.4, 3.2)],
            PLATE,
            (0, side * 10.4, 20.6),
            way=(0, side * 0.5, 1),
            sides=9,
            bevel=0.25,
        )
        plate.rivets(
            [(5.0, side * 3.0, z) for z in (13, 16.4, 19.8)], way=(1, side * 0.4, 0), radius=0.6, material=BRASS
        )
    return [plate]


def scuttle():
    """What a machine leaves behind: its scuttle, with coal in it that still glows."""
    tin = Part('scuttle', (0, 0, 8))
    tin.turned(
        [(5.4, 0), (5.8, 0.8), (8.6, 11.6), (9.2, 12), (9.2, 13.2), (7.8, 13.2), (7.6, 11)],
        PLATE,
        (0, 0, 1),
        sides=14,
        bevel=0.2,
        hidden='top',
    )
    for low, radius in ((3.0, 6.9), (8.0, 8.1)):
        tin.turned(
            [(radius - 0.4, 0), (radius, 0.3), (radius + 0.3, 1.5), (radius - 0.1, 1.8)],
            BRASS,
            (0, 0, low),
            sides=14,
            bevel=0.1,
        )
    tin.rivets(around(8.9, 11.2, 14), radius=0.45, material=BRASS)
    # Its handle, lying over to one side.
    for side in (-1, 1):
        tin.turned(
            [(1.3, 0), (1.3, 1.0)], IRON, (0, side * 8.8, 11.6), way=(0, side, 0), sides=7, bevel=0.15, hidden='foot'
        )
        tin.limb((0, side * 9.4, 11.6), (5.4, side * 6.4, 20.2), 0.55, 0.55, IRON, sides=5)
    tin.turned(
        [(1.0, -6.6), (1.2, -3), (1.2, 3), (1.0, 6.6)], WOOD, (5.4, 0, 20.2), way=(0, 1, 0), sides=7, bevel=0.1
    )
    # Coal, heaped up.
    for x, y, z, size, material in (
        (0, 0, 11, 5.0, BLUED),
        (4, 2.6, 11.6, 3.2, BLUED),
        (-3.8, 2.8, 11.8, 3.0, BLUED),
        (-1.2, -4.4, 12, 3.2, BLUED),
        (3.6, -3.0, 12.2, 2.6, GLOW),
        (-4.4, -1.4, 12.4, 2.4, GLOW),
        (0.6, 2.6, 14.2, 2.4, BLUED),
        (0.8, 5.4, 12.2, 2.2, GLOW),
    ):
        tin.turned(
            [(size * 0.5, -size * 0.6), (size, 0), (size * 0.55, size * 0.7)],
            material,
            (x, y, z),
            way=(x + 1, y, 9),
            sides=5,
            bevel=0.1,
            hidden='foot',
        )
    return [tin]


ALL = (founder, armour, scuttle)
