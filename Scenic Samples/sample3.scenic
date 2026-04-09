# Scenario Description
# The ego-vehicle must navigate around a static obstacle by changing lanes and ensuring safe distance from oncoming traffic.

## SET MAP AND MODEL (i.e. definitions of all referenceable vehicle types, road library, etc)
param map = localPath('../../../tests/formats/opendrive/maps/CARLA/Town05.xodr')  # or other CARLA map that definitely works
param carla_map = 'Town05'
model scenic.domains.driving.model

## CONSTANTS
EGO_SPEED = 10
OBSTACLE_DIST = Range(15, 20)
DIST_THRESHOLD = 13
YIELD_THRESHOLD = 5
BYPASS_DIST = 5
DIST_BTW_OBSTACLE_ONCOMING_CARS = 10
DIST_TO_INTERSECTION = 15

## DEFINING BEHAVIORS
behavior EgoBehavior(path):
    current_lane = network.laneAt(self)
    laneChangeCompleted = False
    bypassed = False

    try:
        do FollowLaneBehavior(EGO_SPEED, laneToFollow=current_lane)

    interrupt when (distance to obstacle) < DIST_THRESHOLD and not laneChangeCompleted:
        if ego can see oncomingCar:
            take SetBrakeAction(0.8)
        elif (distance to oncomingCar) > YIELD_THRESHOLD:
            do LaneChangeBehavior(path, is_oppositeTraffic=True, target_speed=EGO_SPEED)
            do FollowLaneBehavior(EGO_SPEED, is_oppositeTraffic=True) until (distance to obstacle) > BYPASS_DIST
            laneChangeCompleted = True
        else:
            wait

    interrupt when (obstacle can see ego) and (distance to obstacle) > BYPASS_DIST and not bypassed:
        current_laneSection = network.laneSectionAt(self)
        rightLaneSec = current_laneSection._laneToLeft
        do LaneChangeBehavior(rightLaneSec, is_oppositeTraffic=False, target_speed=EGO_SPEED)
        bypassed = True

behavior OncomingCarBehavior(path = []):
    do FollowLaneBehavior(10)

## DEFINING SPATIAL RELATIONS
laneSecsWithLeftLane = []
for lane in network.lanes:
    for laneSec in lane.sections:
        if laneSec._laneToLeft is not None:
            if laneSec._laneToLeft.isForward is not laneSec.isForward:
                laneSecsWithLeftLane.append(laneSec)

assert len(laneSecsWithLeftLane) > 0, 'No lane sections with adjacent left lane with opposing traffic direction in network.'

initLaneSec = Uniform(*laneSecsWithLeftLane)
leftLaneSec = initLaneSec._laneToLeft

spawnPt = OrientedPoint on initLaneSec.centerline
oncomingCar = Car on leftLaneSec.centerline, with behavior OncomingCarBehavior()
ego = Car at spawnPt, with behavior EgoBehavior(leftLaneSec)
obstacle = StaticObstacle following roadDirection from ego for OBSTACLE_DIST, with viewAngle 90 deg

# Ensure the oncoming car is at a visible section of the lane
require obstacle can see oncomingCar
require (distance from obstacle to oncomingCar) < DIST_BTW_OBSTACLE_ONCOMING_CARS
require (distance from obstacle to intersection) > DIST_TO_INTERSECTION