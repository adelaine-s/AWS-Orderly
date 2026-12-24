FROM jenkins/inbound-agent

USER root

RUN apt-get update && apt-get install -y curl unzip ca-certificates python3 \
      && mkdir -p /var/jenkins_home/.local/bin \
      && chown -R jenkins:jenkins /var/jenkins_home \
      && rm -rf /var/lib/apt/lists/*

ENV HOME=/var/jenkins_home
ENV PATH=/var/jenkins_home/.local/bin:${PATH}

USER jenkins
WORKDIR /var/jenkins_home

RUN curl -LsSf https://astral.sh/uv/install.sh | sh

RUN curl -fsSLo /tmp/terraform.zip https://releases.hashicorp.com/terraform/1.9.8/terraform_1.9.8_linux_arm64.zip \
      && unzip -o /tmp/terraform.zip -d /var/jenkins_home/.local/bin \
      && rm /tmp/terraform.zip

RUN curl -fsSL -o /tmp/docker.tgz https://download.docker.com/linux/static/stable/aarch64/docker-27.3.1.tgz \
      && tar -xzf /tmp/docker.tgz -C /tmp \
      && mv /tmp/docker/docker /var/jenkins_home/.local/bin/ \
      && rm -rf /tmp/docker /tmp/docker.tgz

RUN curl -fsSLo /tmp/awscliv2.zip https://awscli.amazonaws.com/awscli-exe-linux-aarch64.zip \
      && cd /tmp \
      && unzip -q awscliv2.zip \
      && ./aws/install -i /var/jenkins_home/.local/aws-cli -b /var/jenkins_home/.local/bin \
      && rm -rf /tmp/aws /tmp/awscliv2.zip