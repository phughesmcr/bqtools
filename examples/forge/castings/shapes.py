"""What cast.py casts: the five automata of the foundry, and the gun that the player begins with."""
import math

from mathutils import Vector

from part import BLUED, BRASS, COPPER, FACE, GLOW, IRON, PLATE, WOOD, Part, around, bar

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

    shovel = Part('tool', (0, 16.4, -2.4))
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


def tongs():
    """What comes running for whatever is hot: a wound-up barrel on four legs, with a pair of tongs in front. Low as a dog."""
    trunk = Part('trunk', (-3, 0, -8))
    trunk.turned([(3.4, 0), (6.4, 1.6), (7.6, 8), (7.6, 18), (6.0, 24)], PLATE, (-16, 0, -8), way=(1, 0, 0), sides=12)
    for x in (-12.2, 3.4):
        trunk.turned([(7.4, 0), (8.0, 0.3), (8.0, 1.9), (7.4, 2.2)], IRON, (x, 0, -8), way=(1, 0, 0), sides=12, bevel=0.2, only_fine=True)
    # Its fire shows through a slot in each flank.
    for side in (-1, 1):
        trunk.block((-8, side * 7.1 - 0.7, -8.4), (2, side * 7.1 + 0.7, -5.4), GLOW, bevel=0.0)
        for x in (-5.5, -3.0, -0.5):
            trunk.add(bar((x, side * 7.9, -9), (x, side * 7.7, -4.8), 0.4), IRON, only_fine=True)
        trunk.block((-9.2, side * 7.2 - 0.9, -5.4), (3.2, side * 7.2 + 0.9, -4.2), IRON, bevel=0.25)

    head = Part('head', (8, 0, -7))
    head.turned([(6.2, 0), (6.4, 2.5), (5.2, 6), (3.2, 7.8)], IRON, (7, 0, -7), way=(1, 0, 0.12), sides=10, hidden='foot')
    head.turned([(3.2, 0), (3.2, 1.6), (2.4, 1.6), (2.2, 0.9)], BRASS, (14.2, 0, -5.9), way=(1, 0, 0.12), sides=10, bevel=0.2, hidden='foot top')
    head.turned([(2.4, 0), (2.4, 0.9)], GLOW, (14.2, 0, -5.9), way=(1, 0, 0.12), sides=8, bevel=0.0, hidden='foot')

    # The key that winds it up. It turns as it runs down.
    key = Part('tool', (-6, 0, 0))
    key.turned([(1.8, 0), (1.8, 1.4), (0.9, 1.8), (0.9, 6)], BRASS, (-6, 0, -1.2), sides=7, bevel=0.15, hidden='foot')
    for side in (-1, 1):
        key.block((-6.7, min(side * 0.6, side * 7), 3.4), (-5.3, max(side * 0.6, side * 7), 10.2), BRASS, taper=(1.0, 0.8), bevel=0.4)

    # Half of the tongs: out, forward, and in again to a point.
    jaw = Part('jaw', (12, 5, -9))
    jaw.turned([(2.6, -2.4), (3.0, -1.8), (3.0, 1.8), (2.6, 2.4)], BRASS, (12, 5, -9), sides=8, bevel=0.2)
    jaw.limb((12, 5, -9), (23, 12.5, -9.5), 2.0, 2.4, IRON)
    jaw.limb((22, 12, -9.5), (34, 7.5, -9.5), 2.6, 1.9, IRON)
    jaw.limb((33.2, 7.8, -9.5), (40, 1.0, -9.5), 2.0, 0.8, BLUED)
    jaw.rivets([(23, 12.3, -7.0), (33.4, 7.6, -7.4)], way=(0, 0, 1), radius=0.9, material=BRASS)

    legs = []
    for name, x, ahead in (('front', 5, 5), ('hind', -12, -6)):
        leg = Part(name, (x, 6, -8))
        leg.turned([(1.8, -2), (2.7, -1.4), (2.7, 1.4), (1.8, 2)], BRASS, (x, 7, -8), way=(0, 1, 0), sides=7, bevel=0.2)
        leg.limb((x, 7, -8), (x + ahead * 0.6, 14.5, -1), 1.9, 1.5, IRON)
        leg.turned([(1.2, -1.8), (2.2, -1.2), (2.2, 1.2), (1.2, 1.8)], PLATE, (x + ahead * 0.6, 14.5, -1), way=(1, 0, 0), sides=7, bevel=0.2)
        leg.limb((x + ahead * 0.6, 14.5, -1), (x + ahead, 17.5, -22), 1.7, 0.9, IRON)
        leg.turned([(2.4, 0), (1.9, 1.2), (0.9, 2.4)], PLATE, (x + ahead, 17.6, -24), sides=7, bevel=0.15, hidden='top')
        legs.append(leg)
    return [trunk, head, key, jaw] + legs


def ladle():
    """A crane's ladle that needs no crane any more: it hangs from a governor, whose balls whirl, and drips."""
    trunk = Part('trunk', (0, 0, 2))
    trunk.turned([(3, -17), (8, -15.4), (11.6, -8), (13, 4), (14.2, 5), (14.2, 8), (12.4, 8), (12.0, 5)], PLATE, (0, 0, 0), sides=14, hidden='top')
    trunk.turned([(12.2, 5.0), (12.2, 5.9)], GLOW, (0, 0, 0), sides=14, bevel=0.0, hidden='foot')
    trunk.turned([(12.3, 0), (13.0, 0.3), (13.2, 2.3), (12.6, 2.6)], IRON, (0, 0, -4), sides=14, bevel=0.2, only_fine=True)
    trunk.rivets(around(14.2, 6.5, 18), radius=0.6)
    trunk.rivets(around(12.95, -2.8, 18, 1 / 36), radius=0.5)
    # The lip that it pours over.
    trunk.block((11.5, -4.2, 3.6), (18.5, 4.2, 7.6), IRON, taper=(1.12, 1.15), bevel=0.4)
    trunk.block((11.0, -2.6, 7.4), (18.6, 2.6, 7.95), GLOW, bevel=0.0)
    # One eye, where the slag is let out.
    look = (1, 0, -0.22)
    trunk.turned([(4.6, 0), (4.6, 2.2), (3.4, 2.6), (3.0, 1.6)], BRASS, (10.4, 0, -5.6), way=look, sides=10, bevel=0.25, hidden='foot top')
    trunk.turned([(3.1, 0), (3.1, 1.7)], GLOW, (10.4, 0, -5.6), way=look, sides=8, bevel=0.0, hidden='foot')

    # Half of the yoke that carries it.
    yoke = Part('yoke', (0, 14, 1))
    yoke.turned([(3.4, -1), (3.4, 2.4), (2.0, 3.2)], BRASS, (0, 13.4, 1), way=(0, 1, 0), sides=8, bevel=0.25, hidden='foot')
    yoke.limb((0, 16, 0), (0, 16, 20), 2.0, 1.6, IRON)
    yoke.limb((0, 16.2, 19.4), (0, 1, 28), 1.7, 1.9, IRON)
    yoke.rivets([(1.7, 16, 17.5)], way=(1, 0, 0), radius=0.8, material=BRASS)

    governor = Part('head', (0, 0, 28))
    governor.turned([(2.6, 0), (3.6, 1), (3.6, 3.4), (1.5, 4.4), (1.5, 9), (2.6, 9.8), (2.2, 12), (0.6, 13)], BRASS, (0, 0, 26.6), sides=8, bevel=0.2, hidden='foot')
    for i in range(3):
        turn = i * math.tau / 3
        out = Vector((math.cos(turn), math.sin(turn), 0))
        governor.limb(Vector((0, 0, 37.4)) + out * 1.4, Vector((0, 0, 31.4)) + out * 16, 0.9, 0.9, IRON, sides=5)
        governor.turned([(1.2, -3.2), (3.0, -1.6), (3.0, 1.6), (1.2, 3.2)], IRON, Vector((0, 0, 30.6)) + out * 17.6, sides=8, bevel=0.6)

    chain = Part('tool', (0, 0, -16))
    for i in range(4):
        wide, thin = (1.7, 0.7) if i % 2 else (0.7, 1.7)
        chain.block((-wide, -thin, -20.2 - i * 3), (wide, thin, -16.6 - i * 3), IRON, bevel=0.4)
    chain.limb((0, 0, -29), (2.6, 0, -33), 1.1, 1.0, BLUED, sides=5)
    chain.limb((2.6, 0, -33), (4.6, 0, -30), 1.0, 0.4, BLUED, sides=5)

    jet = Part('jet', (-3, 9, -9))
    jet.limb((-3, 8, -8), (-5, 13.5, -14), 2.1, 2.1, COPPER, sides=7)
    jet.turned([(2.1, 0), (3.3, 3.4), (2.6, 3.4), (2.2, 1.8)], COPPER, (-5, 13.5, -13.4), way=(-0.15, 0.2, -1), sides=8, bevel=0.15, hidden='foot top')
    jet.turned([(2.3, 0), (2.3, 1.9)], GLOW, (-5, 13.5, -13.4), way=(-0.15, 0.2, -1), sides=7, bevel=0.0, hidden='foot')
    return [trunk, governor, chain, yoke, jet]


def caster():
    """It bears a crucible on its back, bent under that, and throws what's in it. Its fists nearly reach the ground."""
    trunk = Part('trunk', (-2, 0, 4))
    bent = Vector((0.5, 0, 1)).normalized()
    trunk.turned([(9, 0), (15.5, 5), (18.5, 15), (17.5, 25), (11, 32), (6, 33)], PLATE, (-8, 0, 2), way=bent, sides=14, hidden='foot')
    for along, radius in ((7, 16.8), (21, 18.2)):
        ring = Vector((-8, 0, 2)) + bent * along
        trunk.turned([(radius - 0.4, 0), (radius + 0.6, 0.4), (radius + 0.6, 2.8), (radius - 0.4, 3.2)], IRON, ring, way=bent, sides=14, bevel=0.25, only_fine=True)
        side = Vector((0, 1, 0)).cross(bent)
        for i in range(18):
            out = side * math.cos(i * math.tau / 18) + Vector((0, 1, 0)) * math.sin(i * math.tau / 18)
            trunk.rivets([ring + bent * 1.6 + out * (radius + 0.6)], way=out, radius=0.8)
    trunk.turned([(9, -3), (11.5, 0), (11.5, 5), (9, 7)], IRON, (-5, 0, -1), sides=12)
    # Its fire is low in its belly, behind bars.
    trunk.block((8, -8, 3), (15.6, 8, 13), IRON, taper=(1.25, 1.0), bevel=0.6)
    trunk.block((15.0, -6, 4.8), (16.3, 6, 11.4), GLOW, taper=(1.2, 1.0), bevel=0.0)
    for y in (-4.5, -1.5, 1.5, 4.5):
        trunk.add(bar((16.3, y, 3.8), (17.0, y, 12.4), 0.55), IRON, only_fine=True)
    # The cradle of the crucible.
    for side in (-1, 1):
        trunk.limb((-4, side * 13, 22), (-13, side * 16.5, 43), 2.6, 2.0, IRON)

    pot = Part('tool', (-13, 0, 43))
    pot.turned([(5, -13), (9.6, -11), (12.4, -2), (13.6, 7), (14.8, 8), (14.8, 11), (12.8, 11), (12.4, 8)], IRON, (-13, 0, 43), sides=14, hidden='top')
    pot.turned([(12.6, 8), (12.6, 9)], GLOW, (-13, 0, 43), sides=14, bevel=0.0, hidden='foot')
    pot.turned([(12.7, 0), (13.4, 0.3), (13.7, 2.6), (13.2, 3)], BLUED, (-13, 0, 42), sides=14, bevel=0.2, only_fine=True)
    pot.rivets([(x, y, 52.6) for x, y, _ in around(14.8, 0, 16, 0, (-13, 0))], radius=0.7)
    pot.turned([(2.6, -18.4), (2.6, 18.4)], BRASS, (-13, 0, 43), way=(0, 1, 0), sides=8, bevel=0.4)

    head = Part('head', (12, 0, 29))
    head.turned([(7.6, 0), (7.4, 3), (6.0, 8), (3.2, 11)], PLATE, (10, 0, 28), way=(0.9, 0, 0.4), sides=10, hidden='foot')
    head.block((16.2, -4.6, 29.4), (20.4, 4.6, 31.2), GLOW, bevel=0.0)
    head.block((13.5, -6.0, 31.2), (21.6, 6.0, 33.2), IRON, taper=(0.8, 0.85), bevel=0.4, turn=0.12)
    head.block((13.5, -5.4, 24.6), (21.6, 5.4, 28.8), IRON, taper=(0.9, 1.05), bevel=0.5, turn=0.12)
    head.rivets([(20.9, y, 26.6) for y in (-3.6, -1.2, 1.2, 3.6)], way=(1, 0, 0), radius=0.55)

    upper = Part('upper', (2, 20, 27))
    upper.turned([(4, -8.4), (8.2, -5), (9.4, 0), (7.4, 5.6), (3, 8)], PLATE, (2, 20.5, 27), way=(0, 0.45, 1), sides=11)
    upper.limb((2, 21.5, 24), (3, 24, 8), 4.4, 4.0, IRON, sides=8)

    lower = Part('lower', (3, 24, 8))
    lower.turned([(3.4, -5), (5.0, -4), (5.0, 4), (3.4, 5)], BRASS, (3, 24, 8), way=(0, 1, 0), sides=9)
    lower.turned([(5.6, 0), (7.4, 2.4), (7.0, 13), (5.0, 17)], PLATE, (4, 24, -10), sides=10, hidden='top')
    lower.rivets([(x, y, -7.2) for x, y, _ in around(7.4, 0, 12, 0, (4, 24))], radius=0.6)
    lower.block((-1.5, 18, -19), (10.5, 29, -9.4), IRON, taper=(0.95, 0.95), bevel=0.8)
    for y in (20.6, 23.5, 26.4):
        lower.block((9.6, y - 1.2, -18.6), (12.2, y + 1.2, -12), BLUED, bevel=0.4)

    thigh = Part('thigh', (-5, 9.5, 1))
    thigh.turned([(3.6, -4.6), (5.2, -3.6), (5.2, 3.6), (3.6, 4.6)], BRASS, (-5, 9.5, 1), way=(0, 1, 0), sides=9)
    thigh.turned([(4.4, 0), (5.6, 2.6), (5.4, 10)], PLATE, (-5, 9.5, -9), sides=9, hidden='foot top')
    shin = Part('shin', (-5, 9.5, -9.5))
    shin.turned([(3.2, -4.2), (4.6, -3.2), (4.6, 3.2), (3.2, 4.2)], IRON, (-5, 9.5, -9.5), way=(0, 1, 0), sides=9)
    shin.turned([(6.4, 0), (5.2, 4), (4.2, 9)], PLATE, (-5, 9.5, -20), sides=9, hidden='top')
    foot = Part('foot', (-5, 9.5, -19.4))
    foot.block((-12, 3, -24), (6.5, 16, -18.6), IRON, taper=(0.74, 0.84), bevel=0.7)
    return [trunk, head, pot, upper, lower, thigh, shin, foot]


def hammer():
    """The drop-hammer of the forge, which has walked out of its bed. Its face is the ram, and slides between two columns."""
    trunk = Part('trunk', (0, 0, 14))
    trunk.block((-9, -15, 8), (10, 15, 19), IRON, taper=(1.1, 1.15), bevel=0.8)
    trunk.rivets([(9.9, y, 13) for y in (-12, -8, -4, 0, 4, 8, 12)], way=(1, 0, 0), radius=0.9)
    for side in (-1, 1):
        trunk.turned([(7.4, 0), (7.4, 3), (6.0, 4.6), (6.0, 27), (7.4, 29), (7.4, 32)], PLATE, (0, side * 14, 18), sides=10, hidden='foot top')
        for z in (26, 38):
            trunk.turned([(5.9, 0), (6.7, 0.3), (6.7, 2.2), (5.9, 2.5)], IRON, (0, side * 14, z), sides=10, bevel=0.2, only_fine=True)
    # The billet that lies ready under the ram, and its anvil.
    trunk.block((-6, -8, 18.5), (8, 8, 21), BLUED, bevel=0.4)
    trunk.block((-4, -6, 20.8), (7, 6, 25), GLOW, bevel=0.0)
    trunk.block((-10, -24, 49), (10, 24, 59), PLATE, taper=(0.8, 0.86), bevel=1.0)
    trunk.rivets([(9.8, y, 52) for y in range(-21, 22, 6)], way=(1, 0, 0.2), radius=0.9)
    trunk.turned([(8, 0), (8, 8), (6.4, 9.6), (3, 10), (3, 13), (1.6, 14)], IRON, (0, 0, 58), sides=12, hidden='foot')
    trunk.turned([(8.0, 0), (8.8, 0.3), (8.8, 2), (8.0, 2.3)], BRASS, (0, 0, 60.5), sides=12, bevel=0.2, only_fine=True)

    ram = Part('head', (0, 0, 40))
    ram.turned([(3.4, 0), (3.4, 14)], BLUED, (0, 0, 45), sides=9, bevel=0.0, hidden='foot top')
    ram.block((-8, -8.4, 28.5), (11, 8.4, 47), IRON, taper=(0.86, 0.94), bevel=1.0)
    ram.block((8.4, -6, 38.6), (11.3, 6, 40.8), GLOW, bevel=0.0)
    ram.block((7.4, -7.2, 40.8), (12.8, 7.2, 43.2), IRON, taper=(0.75, 0.95), bevel=0.5)
    ram.rivets([(10.9, y, z) for y in (-6, 6) for z in (31.6, 35.6)], way=(1, 0, 0), radius=0.9)

    flue = Part('tool', (-12, 0, 40))
    for side in (-1, 1):
        flue.turned([(3.4, 0), (3.4, 26), (4.4, 26), (4.4, 29), (3.2, 29), (3.2, 26)], COPPER, (-13, side * 6, 36), way=(-0.18, side * 0.06, 1), sides=8, bevel=0.25, hidden='top')

    upper = Part('upper', (0, 27, 51))
    upper.turned([(4, -10), (9, -7), (11, 0), (9, 7), (4, 10)], PLATE, (0, 28, 51), way=(0, 0.3, 1), sides=11)
    upper.limb((0, 29, 48), (0, 31, 27), 4.6, 4.6, BLUED, sides=9)

    lower = Part('lower', (0, 31, 27))
    lower.turned([(4.2, -6.4), (6.2, -5), (6.2, 5), (4.2, 6.4)], BRASS, (0, 31, 27), way=(0, 1, 0), sides=10)
    lower.turned([(6.0, 0), (7.6, 1.6), (7.6, 15), (6, 18)], PLATE, (0, 31, 5), sides=10, hidden='foot top')
    lower.block((-13, 22.5, -13), (13, 39.5, 6), IRON, taper=(0.9, 0.9), bevel=1.2)
    lower.block((-13.8, 21.7, -13.6), (13.8, 40.3, -8.6), BLUED, bevel=0.8)
    lower.rivets([(12.3, y, 0) for y in (26, 31, 36)], way=(1, 0, 0), radius=1.0)

    thigh = Part('thigh', (0, 10.5, 9))
    thigh.turned([(4.6, -6), (6.8, -4.8), (6.8, 4.8), (4.6, 6)], BRASS, (0, 10.5, 9), way=(0, 1, 0), sides=10)
    thigh.turned([(5.4, 0), (6.8, 3), (6.6, 13)], PLATE, (0, 10.5, -5), sides=10, hidden='foot top')
    shin = Part('shin', (0, 10.5, -5.5))
    shin.turned([(4.2, -5.6), (6.0, -4.4), (6.0, 4.4), (4.2, 5.6)], IRON, (0, 10.5, -5.5), way=(0, 1, 0), sides=10)
    shin.turned([(8.4, 0), (6.8, 5), (5.4, 13)], PLATE, (0, 10.5, -19.5), sides=10, hidden='top')
    foot = Part('foot', (0, 10.5, -18.6))
    foot.block((-10.5, 1.4, -24), (14, 19.6, -17.6), IRON, taper=(0.76, 0.86), bevel=0.9)
    foot.rivets([(10, y, -18.8) for y in (5, 10.5, 16)], way=(0.5, 0, 1), radius=0.8)
    return [trunk, ram, flue, upper, lower, thigh, shin, foot]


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
    body.turned([(1.75, -2.2), (1.75, 0.35), (1.55, 0.6), (1.25, 0.6), (1.25, 0.3)], BRASS, door, way=back, sides=22, bevel=0.1, hidden='foot top')
    body.turned([(2.15, -2.0), (2.15, 0.1), (1.7, 0.25)], BLUED, door, way=back, sides=22, bevel=0.1, hidden='foot top')
    body.turned([(1.27, 0.1), (1.27, 0.32)], GLOW, door, way=back, sides=14, bevel=0.0, hidden='foot')
    across = Vector((0, 1, 0)).cross(back)
    for off in (-0.6, 0.0, 0.6):
        middle = door + back * 0.5 + Vector((0, off, 0))
        body.add(bar(middle - across * 1.3, middle + across * 1.3, 0.13), IRON, only_fine=True)
    # A dial on a short pipe, turned to whoever holds the gun.
    look = Vector((-0.72, 0.1, 0.68)).normalized()
    dial = Vector((19.6, 3.2, -8.0))
    body.turned([(0.5, 0), (0.5, 1.6)], COPPER, (20.4, 2.3, -9.9), way=(0, 0.45, 1), sides=6, bevel=0.0, hidden='foot top')
    body.turned([(1.0, -0.7), (1.5, -0.2), (1.5, 0.35), (1.25, 0.35), (1.25, 0.15)], BRASS, dial, way=look, sides=20, bevel=0.08, hidden='top')
    body.turned([(1.26, 0.0), (1.26, 0.17)], FACE, dial, way=look, sides=12, bevel=0.0, hidden='foot')
    needle = Vector((0.3, 0.8, 0.35))
    needle = (needle - look * needle.dot(look)).normalized()
    body.add(bar(dial + look * 0.2 - needle * 0.3, dial + look * 0.2 + needle * 1.0, 0.1), IRON, only_fine=True)
    # The lever that lets the steam go, worn bright by a hand.
    body.turned([(0.9, 0), (0.9, 1.4)], IRON, (19.4, -3.2, -11.2), way=(0, -1, 0), sides=8, bevel=0.15, hidden='foot')
    body.turned([(0.42, 0), (0.34, 5.0)], IRON, (19.4, -4.1, -11.2), way=(-0.45, -0.22, 1), sides=6, bevel=0.0, hidden='foot top')
    body.turned([(0.4, 0), (0.85, 0.5), (0.85, 1.1), (0.4, 1.6)], BRASS, (17.3, -5.1, -6.6), way=(-0.45, -0.22, 1), sides=14, bevel=0.15)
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
