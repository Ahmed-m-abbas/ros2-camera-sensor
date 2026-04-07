#!/bin/bash
# Launch the robot + lidar + camera in Gazebo with the colourful world
source /opt/ros/jazzy/setup.bash
ros2 launch $(dirname "$0")/launch/robot_camera.launch.py
