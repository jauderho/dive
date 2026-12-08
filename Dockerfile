FROM alpine:3.25.0@sha256:69447917796609cfd4bc55d0e4989e311549510ca3c5ee4eb768e25dce5f78bc AS docker-cli

ARG DOCKER_CLI_VERSION=${DOCKER_CLI_VERSION}
# curl is used instead of busybox wget because busybox wget cannot be told to refuse a
# redirect that downgrades to plain HTTP. --proto/--proto-redir pin both the initial
# request and any redirect it follows to HTTPS.
RUN apk add --no-cache curl && \
    curl --proto '=https' --proto-redir '=https' -fsSL \
      "https://download.docker.com/linux/static/stable/$(uname -m)/docker-${DOCKER_CLI_VERSION}.tgz" | \
    tar -xzf - docker/docker --strip-component=1 -C /usr/local/bin


FROM alpine:3.25.0@sha256:69447917796609cfd4bc55d0e4989e311549510ca3c5ee4eb768e25dce5f78bc AS base

# fetched in a separate stage so that curl and its apk metadata stay out of the published image
COPY --from=docker-cli /usr/local/bin/docker /usr/local/bin/docker

COPY dive /usr/local/bin/

# though we could make this a multi-stage image and copy the binary to scratch, this image is small enough
# and users are expecting to be able to exec into it
ENTRYPOINT ["/usr/local/bin/dive"]
