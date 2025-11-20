# Base ROS2 Jazzy Desktop Full image
FROM ros:jazzy AS ros2_base

# Set environment variables
ENV DEBIAN_FRONTEND=noninteractive
ENV ROS_DISTRO=jazzy
ENV LANG=en_US.UTF-8
ENV PYTHONIOENCODING=utf-8
ENV TERM=xterm-256color
ENV FORCE_COLOR=1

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
    python-is-python3 \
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





## Computer vision stage
FROM ros2_base AS ros2_cv

# Install apt packages
COPY apt-cv-packages /tmp/apt-cv-packages
RUN apt-get update && \
    apt-get install -y $(cut -d# -f1 </tmp/apt-cv-packages | envsubst) \
    && rm -rf /var/lib/apt/lists/* /tmp/apt-cv-packages

## Development stage
FROM ros2_cv AS ros2_dev

# Install apt packages
COPY apt-dev-packages /tmp/apt-dev-packages
RUN apt-get update && \
    apt-get install -y $(cut -d# -f1 </tmp/apt-dev-packages | envsubst) \
    && rm -rf /var/lib/apt/lists/* /tmp/apt-dev-packages

# Add user with same UID and GID as your host system, replace if one exists with same UID
ARG USER_NAME=ros2
ARG USER_ID
ARG GROUP_NAME
ARG GROUP_ID

RUN if getent group $GROUP_ID > /dev/null; then \
    OLD_GROUP_NAME=$(getent group $GROUP_ID |  cut -d: -f1); \
    groupmod --new-name $USER_NAME $OLD_GROUP_NAME; \
    else \
    groupadd --gid $GROUP_ID $USER_NAME; \
    fi \
    && if getent passwd $USER_ID > /dev/null; then \
    OLD_USER_NAME=$(getent passwd $USER_ID |  cut -d: -f1); \
    usermod -l $USER_NAME $OLD_USER_NAME; \
    usermod -d /home/$USER_NAME -m $USER_NAME; \
    else \
    useradd -s /bin/bash --uid $USER_ID --gid $GROUP_ID -m $USER_NAME; \
    fi \
    && apt-get update \
    && apt-get install -y sudo \
    && echo $USER_NAME ALL=\(root\) NOPASSWD:ALL > /etc/sudoers.d/$USER_NAME \
    && chmod 0440 /etc/sudoers.d/$USER_NAME

# Add user to video group to allow access to webcam
RUN sudo usermod --append --groups video $USER_NAME

RUN rosdep update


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
