# Base ROS2 Jazzy Desktop Full image
FROM ros:jazzy AS base

# Set environment variables
ENV DEBIAN_FRONTEND=noninteractive
ENV ROS_DISTRO=jazzy
ENV LANG=en_US.UTF-8
ENV PYTHONIOENCODING=utf-8

# Update and install essential packages
RUN apt-get update && apt-get install -y \
    build-essential \
    cmake \
    git \
    wget \
    curl \
    libclang-dev \
    python3-pip \
    python3-colcon-common-extensions \
    python3-rosdep \
    python3-vcstool \
    ros-${ROS_DISTRO}-ament-cmake \
    ros-${ROS_DISTRO}-ament-cmake-clang-format \
    ros-${ROS_DISTRO}-ament-lint \
    vim \
    tmux \
    screen \
    htop \
    net-tools \
    && rm -rf /var/lib/apt/lists/*

# Initialize rosdep
RUN rosdep update

# Rust additions
RUN curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- --default-toolchain 1.75.0 -y
ENV PATH=/root/.cargo/bin:$PATH

COPY docker/install_colcon_plugins.sh /
RUN ./install_colcon_plugins.sh

COPY docker/rosidl_rust_setup.sh /
RUN ./rosidl_rust_setup.sh

# Create workspace directory
RUN mkdir -p /workspace/src

# Set working directory
WORKDIR /workspace

# Source ROS2 setup in bashrc
RUN echo "source /opt/ros/${ROS_DISTRO}/setup.bash" >> /root/.bashrc && \
    echo "if [ -f /workspace/install/setup.bash ]; then source /workspace/install/setup.bash; fi" >> /root/.bashrc

COPY docker/rosidl_rust_entrypoint.sh /
ENTRYPOINT ["/rosidl_rust_entrypoint.sh"]
# Set default command
CMD ["/bin/bash"]
RUN echo "Don't forget to source the setup.bash file!" >> /root/.bashrc
