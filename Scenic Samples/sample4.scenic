# Scenario Description
# The ego-vehicle encounters a slow-moving vehicle ahead and must change lanes to overtake it while ensuring safety from oncoming traffic.

## SET MAP AND MODEL (i.e. definitions of all referenceable vehicle types, road library, etc)
param map = localPath('../../../tests/formats/opendrive/maps/CARLA/Town05.xodr')  # or other CARLA map that definitely works
param carla_map = 'Town05'
model scenic.domains.driving.model

## CONSTANTS
EGO_SPEED = 10
SLOW_CAR_SPEED = 6
DIST_THRESHOLD = 15
SAFETY_DISTANCE = 10

## DEFINING BEHAVIORS
behavior EgoBehavior(leftpath, origpath=[]):
    laneChangeCompleted = False

    try:
        do FollowLaneBehavior(EGO_SPEED)

    interrupt when withinDistanceToAnyObjs(self, DIST_THRESHOLD) and not laneChangeCompleted:
        if ego can see oncomingCar and (distance to oncomingCar) < SAFETY_DISTANCE:
            wait
        else:
            do LaneChangeBehavior(laneSectionToSwitch=leftpath, target_speed=EGO_SPEED)
            laneChangeCompleted = True

behavior SlowCarBehavior():
    do FollowLaneBehavior(SLOW_CAR_SPEED)

behavior OncomingCarBehavior():
    do FollowLaneBehavior(EGO_SPEED)

## DEFINING SPATIAL RELATIONS
# Identify lane sections with an adjacent left lane
laneSecsWithLeftLane = []
for lane in network.lanes:
    for laneSec in lane.sections:
        if laneSec._laneToLeft is not None:
            if laneSec._laneToLeft.isForward is not laneSec.isForward:
                laneSecsWithLeftLane.append(laneSec)

assert len(laneSecsWithLeftLane) > 0, 'No lane sections with adjacent left lane with opposing traffic direction in network.'

# Select initial lane section and corresponding left lane section
initLaneSec = Uniform(*laneSecsWithLeftLane)
leftLaneSec = initLaneSec._laneToLeft

# Place vehicles on the map
spawnPt = OrientedPoint on initLaneSec.centerline
ego = Car at spawnPt, with behavior EgoBehavior(leftLaneSec)
slowCar = Car following roadDirection from ego for Range(10, 20), with behavior SlowCarBehavior()
oncomingCar = Car on leftLaneSec.centerline, with behavior OncomingCarBehavior()

# Ensure proper placement and visibility constraints
require (distance from ego to intersection) > 30
require (distance from slowCar to intersection) > 30
require (distance from oncomingCar to intersection) > 30
require ego can see slowCar
require oncomingCar can see ego