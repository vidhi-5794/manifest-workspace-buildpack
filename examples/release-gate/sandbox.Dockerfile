ARG WORKSPACE_IMAGE=cnb-rebase-before:local
FROM ${WORKSPACE_IMAGE}

USER root
RUN groupmod -n agent heroku && usermod -l agent -d /home/agent -m heroku

ENV HOME=/home/agent
ENV PATH=/layers/examples_mise-sandbox-toolchain/tools/bin:$PATH
USER agent
WORKDIR /home/agent
ENTRYPOINT ["/bin/bash"]
