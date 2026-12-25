FROM docker.io/library/alpine:latest

ENV TZ=Asia/Shanghai

WORKDIR /app

ARG RUN_PRE_BUILD=false

COPY ./pre_build.sh /pre_build.sh
COPY ./app /app

RUN apk add --no-cache bash curl tzdata yq && \
    if [ "$RUN_PRE_BUILD" = "true" ]; then \
        cd / && bash /pre_build.sh; \
    fi && \
    rm -f /pre_build.sh

VOLUME [ "/config" ]

ENTRYPOINT ["bash", "/app/entrypoint.sh"]
