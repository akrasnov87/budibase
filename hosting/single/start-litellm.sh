#!/bin/bash
# pm2 injects NODE_CHANNEL_FD / NODE_CHANNEL_SERIALIZATION_MODE (its pmx IPC
# channel) into the app environment. Node grandchild processes spawned by the
# Prisma CLI inherit the channel fd and crash with a libuv assertion
# (uv__io_poll: errno == EEXIST), which puts LiteLLM into a crash loop.
# Strip the channel variables before exec'ing LiteLLM.
unset NODE_CHANNEL_FD
unset NODE_CHANNEL_SERIALIZATION_MODE
exec /opt/venv/litellm/bin/litellm "$@"
