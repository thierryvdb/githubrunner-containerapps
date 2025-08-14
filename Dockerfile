# Use a recent Ubuntu LTS as the base image
FROM ubuntu:22.04

# Set environment variables to avoid interactive prompts during installation
ENV DEBIAN_FRONTEND=noninteractive
ENV RUNNER_VERSION="2.317.0"
ENV RUNNER_ARCH="x64"

# Install dependencies:
# - curl, tar, jq: for downloading and handling the runner
# - sudo: to allow the runner user to start apache
# - apache2: the web server
# - libicu-dev: dependency for the runner
RUN apt-get update && apt-get install -y \
    curl \
    tar \
    jq \
    sudo \
    apache2 \
    libicu-dev \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Create a simple Hello World page for Apache
RUN echo "<h1>Hello World from GitHub Runner Container!</h1>" > /var/www/html/index.html

# Create a non-root user to run the runner for security
RUN useradd -m runner
# Add the runner user to the sudo group and allow passwordless sudo to start apache
RUN usermod -aG sudo runner
RUN echo "runner ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# Switch to the runner user's home directory
WORKDIR /home/runner

# Download and extract the GitHub Actions runner
RUN curl -o actions-runner-linux-${RUNNER_ARCH}-${RUNNER_VERSION}.tar.gz -L https://github.com/actions/runner/releases/download/v${RUNNER_VERSION}/actions-runner-linux-${RUNNER_ARCH}-${RUNNER_VERSION}.tar.gz \
    && tar xzf ./actions-runner-linux-${RUNNER_ARCH}-${RUNNER_VERSION}.tar.gz \
    && rm ./actions-runner-linux-${RUNNER_ARCH}-${RUNNER_VERSION}.tar.gz

# Copy the entrypoint script
COPY entrypoint.sh /

# Set ownership and permissions for the runner user
RUN chown -R runner:runner /home/runner && chmod +x /entrypoint.sh

# Switch to the non-root user
USER runner

# Set the entrypoint to our script
ENTRYPOINT ["./entrypoint.sh"]s
