FROM debian:bookworm-slim
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    wine64 xvfb xauth unzip python3 python3-websockets python3-pymysql ca-certificates \
    && rm -rf /var/lib/apt/lists/*
COPY vendor/jre8-windows.zip /tmp/jre.zip
RUN echo '24c1162da5716dc261a57544a9a97ab302f5b3bd425ebea68769a39a29af3efe  /tmp/jre.zip' | sha256sum -c - \
    && unzip -q /tmp/jre.zip -d /opt/java \
    && mv /opt/java/* /opt/jre && rm /tmp/jre.zip
RUN chmod -R a+rX /opt/jre \
    && useradd -u 1000 -m game && mkdir /runtime && chown game:game /runtime
USER game
ENV WINEARCH=win64 WINEPREFIX=/runtime/wine WINEDEBUG=-all
WORKDIR /runtime/app/bin
ENTRYPOINT ["sh", "/repo/tools/local/entrypoint.sh"]
