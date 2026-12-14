# canvas-lms for CI: the fork's own development image (BASE, built from
# the fork's Dockerfile) with the source, configs and gems baked in, so a
# container needs no bind mounts or gem volumes. No assets are compiled:
# the API, db:initial_setup and doc:openapi don't need them.
#
# Build context: a checkout of the canvas-lms repository at the lock
# file's commit. Built by scripts/ci/build_canvas.sh.
ARG BASE
FROM ${BASE}

USER docker
COPY --chown=docker:docker . /usr/src/app/

# The fork's example configs for its Docker setup; they read the database
# password and encryption key from the environment
RUN cp docker-compose/config/*.yml config/ \
  && bundle install --jobs "$(nproc)" \
  && rm -rf "$GEM_HOME/cache"
