# Throwaway spike (task 1.1): the fork's development image with the
# source and gems baked in, so no bind mounts or gem volumes are needed.
# Build context: a checkout of ivlo11/canvas-lms.
ARG BASE=canvas-spike-base
FROM ${BASE}

USER docker
COPY --chown=docker:docker . /usr/src/app/

RUN cp docker-compose/config/*.yml config/ \
  && bundle install --jobs "$(nproc)" \
  && rm -rf "$GEM_HOME/cache"
