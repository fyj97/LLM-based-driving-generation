# Scenario Description
# The ego-vehicle encounters an obstacle on the road and must perform an emergency brake or an avoidance maneuver.

## SET MAP AND MODEL (i.e. definitions of all referenceable vehicle types, road library, etc)
param map = localPath('../../../tests/formats/opendrive/maps/CARLA/Town01.xodr')  # or other CARLA map that definitely works
param carla_map = 'Town01'
model scenic.simulators.carla.model

## CONSTANTS
EGO_MODEL = "vehicle.lincoln.mkz_2017"
EGO_SPEED = 10
THRESHOLD = 18
BRAKE_ACTION = 1.0
SAFETY_DISTANCE = 10

## DEFINING BEHAVIORS
behavior EgoBehavior():
    try:
        do FollowLaneBehavior(EGO_SPEED)

    interrupt when withinDistanceToObjsInLane(self, SAFETY_DISTANCE):
        take SetBrakeAction(BRAKE_ACTION)

## DEFINING SPATIAL RELATIONS
# make sure to put '*' to uniformly randomly select from all elements of the list, 'lanes'
lane = Uniform(*network.lanes)

obstacle = Trash on lane.centerline

start = OrientedPoint on lane.centerline
ego = Car at start, with blueprint EGO_MODEL, with behavior EgoBehavior()

require (distance to intersection) > 50
terminate when (distance from obstacle to ego) > 10 and (distance to start) > 50