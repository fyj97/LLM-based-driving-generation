# Scenario Description
# The ego-vehicle encounters an obstacle / unexpected entity on the road and must perform an emergency brake or an avoidance maneuver.

## SET MAP AND MODEL (i.e. definitions of all referenceable vehicle types, road library, etc)
param map = localPath('../../../tests/formats/opendrive/maps/CARLA/Town01.xodr')  # or other CARLA map that definitely works
param carla_map = 'Town01'
model scenic.simulators.carla.model

## CONSTANTS
EGO_MODEL = "vehicle.lincoln.mkz_2017"
BICYCLE_MIN_SPEED = 1.5
THRESHOLD = 8  # Reduced from 18 to make bicycle start crossing sooner
BRAKE_ACTION = 1.0
SAFETY_DISTANCE = 5  # Reduced from 10 to allow closer encounters

## DEFINING BEHAVIORS
behavior EgoBehavior(trajectory):
    try:
        do FollowTrajectoryBehavior(trajectory = trajectory)

    interrupt when withinDistanceToObjsInLane(self, SAFETY_DISTANCE):
        take SetBrakeAction(BRAKE_ACTION)

behavior BicycleBehavior(speed=3, threshold=15):
    do CrossingBehavior(ego, speed, threshold)

## DEFINING SPATIAL RELATIONS
intersec = Uniform(*network.intersections)
startLane = Uniform(*intersec.incomingLanes)
maneuver = Uniform(*startLane.maneuvers)
ego_trajectory = [maneuver.startLane, maneuver.connectingLane, maneuver.endLane]

spot = OrientedPoint in maneuver.startLane.centerline
ego = Car at spot, with blueprint EGO_MODEL, with behavior EgoBehavior(trajectory = ego_trajectory)

spotBicycle = OrientedPoint in maneuver.endLane.centerline, facing roadDirection
bicycle = Bicycle at spotBicycle offset by 1.5@0, with heading 90 deg relative to spotBicycle.heading, with behavior BicycleBehavior(BICYCLE_MIN_SPEED, THRESHOLD), with regionContainedIn None

require 5 <= (distance to intersec) <= 10  # Reduced from 10-15 to position ego closer to intersection
require 3 <= (distance from bicycle to intersec) <= 8  # Reduced from 10-15 to position bicycle closer to intersection
terminate when (distance to spot) > 50