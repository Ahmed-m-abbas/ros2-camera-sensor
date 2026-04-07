#!/bin/bash
# Open RViz with the camera + lidar config
source /opt/ros/jazzy/setup.bash
rviz2 -d $(dirname "$0")/config/robot.rviz
