# Add a Camera Sensor & View in RViz (ROS2 + Gazebo)

Build on the lidar robot from the previous video and bolt a virtual camera onto the front. The image stream is bridged into ROS2 and shown live in RViz alongside the lidar scan.

This is a proper ROS2 ament_python package — build it with `colcon`, source the workspace, and launch.

## How it works
1. A new `camera_link` is added to the URDF, mounted on the front of `base_link`
2. A child `camera_link_optical` frame applies the standard ROS optical convention (x-right, y-down, z-forward) so the image lines up with TF correctly
3. A Gazebo `camera` sensor publishes a 640×480 RGB image at 30 Hz on the `camera/image` topic, plus calibration on `camera/camera_info`
4. A custom Gazebo world places bright primary-coloured objects in front of the robot so the camera image is unmistakable
5. The launch file bridges the new `/camera/image` and `/camera/camera_info` topics into ROS2
6. The RViz config adds an Image display so you can see the camera feed live as the robot drives around

## Camera specs (in URDF)
- 640×480 RGB image
- ~80° horizontal field of view
- 30 Hz update rate
- Small Gaussian noise so it feels like a real sensor
- ROS-compatible optical frame (`camera_link_optical`)

## Requirements
- Ubuntu 24.04 + ROS 2 Jazzy
- Gazebo (gz-sim, ships with `ros-jazzy-ros-gz`)
- The following ROS packages:
  ```bash
  sudo apt update
  sudo apt install -y \
      ros-jazzy-ros-gz \
      ros-jazzy-robot-state-publisher \
      ros-jazzy-rviz2 \
      ros-jazzy-teleop-twist-keyboard
  ```

## Build (colcon)

```bash
# 1. Create a workspace
mkdir -p ~/ros2_ws/src
cd ~/ros2_ws/src

# 2. Clone this repo
git clone https://github.com/Ahmed-m-abbas/ros2-camera-sensor.git

# 3. Build the package
cd ~/ros2_ws
source /opt/ros/jazzy/setup.bash
colcon build --packages-select ros2_camera_sensor --symlink-install

# 4. Source the workspace overlay
source ~/ros2_ws/install/setup.bash
```

## Run

You need three terminals. **Source the workspace in every terminal first**:

```bash
source /opt/ros/jazzy/setup.bash
source ~/ros2_ws/install/setup.bash
```

**Terminal 1** — robot + Gazebo + bridge:
```bash
ros2 launch ros2_camera_sensor robot_camera.launch.py
```

**Terminal 2** — RViz with the camera + lidar config:
```bash
rviz2 -d $(ros2 pkg prefix ros2_camera_sensor)/share/ros2_camera_sensor/config/robot.rviz
```

**Terminal 3** — drive the robot with the keyboard:
```bash
ros2 run teleop_twist_keyboard teleop_twist_keyboard
```

In RViz you should see:
- The robot model
- The TF tree
- A red point cloud from `/scan`
- A live **Camera** image panel showing the colourful objects from the robot's point of view

> If RViz shows nothing, set **Global Options → Fixed Frame** to `base_link`.

## Verify the topics

```bash
ros2 topic list
ros2 topic hz /camera/image      # should report ~30 Hz
ros2 topic hz /camera/camera_info
ros2 topic echo /camera/camera_info --once
```

## Project layout
```
ros2_camera_sensor/
├── package.xml                        # ament_python manifest
├── setup.py                           # colcon build entry point
├── setup.cfg
├── resource/ros2_camera_sensor        # ament resource marker
├── urdf/my_robot.urdf                 # robot + lidar + camera_link + camera sensor
├── worlds/camera_world.sdf            # custom world with colourful objects
├── launch/robot_camera.launch.py      # robot_state_publisher + Gazebo + spawn + bridge
└── config/robot.rviz                  # RobotModel + TF + LaserScan + Image
```

## Tech
- ROS 2 Jazzy
- URDF
- Gazebo (gz-sim) + `camera` sensor
- ros_gz_bridge (Image + CameraInfo + LaserScan)
- RViz2

## License
MIT
