# HANDS

This ROS 2 workspace contains packages for controlling a robot arm. Docker is used to standardize the development environment.

## Docker Workflow

### 1. Build the Docker image
From the root of this workspace, run:
```bash
cd robot_arm_workspace
docker build --build-arg ROS_DISTRO=jazzy -t ros2_rust_dev:jazzy -f Dockerfile .
```

### 2. Run the Docker container
Mount the current workspace to the container's /workspace directory:
```bash
docker run -it -v $(pwd):/workspace ros2_rust_dev:jazzy
```

### 3. Build the ROS packages
Inside the container, build all packages in the workspace:
```bash
colcon build
```

### 4. (Optional) Clean build artifacts
To completely rebuild from scratch:
```bash
rm -rf build/ install/ log/
```

### Next Steps
After building, you can:
- Source the setup file: `source install/setup.bash`
- Run individual nodes
- Develop additional packages
