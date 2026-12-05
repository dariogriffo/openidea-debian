FROM debian:bookworm

ARG openidea_VERSION
ARG BUILD_VERSION
ARG FULL_VERSION
ARG ARCH
ARG OPENIDEA_RELEASE
ARG OPENIDEA_DEPENDS

RUN mkdir -p /output/DEBIAN

# Upstream's .deb, verified and extracted by build_debian.sh: usr/bin/openidea,
# its GStreamer asset plugin in usr/lib/OpenIDEA, icons and the .desktop file
COPY ${OPENIDEA_RELEASE}/usr /output/usr/
# Upstream files it under Development only; IDE puts it with the other IDEs
RUN sed -i -e "s/^Categories=.*/Categories=Development;IDE;/" \
           /output/usr/share/applications/OpenIDEA.desktop
RUN mkdir -p /output/usr/share/doc/open-idea

COPY output/DEBIAN/control /output/DEBIAN/
COPY output/DEBIAN/postinst /output/DEBIAN/postinst
COPY output/copyright /output/usr/share/doc/open-idea/
COPY output/changelog.Debian /output/usr/share/doc/open-idea/
COPY output/README.md /output/usr/share/doc/open-idea/

RUN sed -i "s/FULL_VERSION/$FULL_VERSION/" /output/usr/share/doc/open-idea/changelog.Debian
RUN sed -i "s/openidea_VERSION/$openidea_VERSION/" /output/DEBIAN/control
RUN sed -i "s/BUILD_VERSION/$BUILD_VERSION/" /output/DEBIAN/control
RUN sed -i "s/SUPPORTED_ARCHITECTURES/$ARCH/" /output/DEBIAN/control
RUN sed -i "s/OPENIDEA_DEPENDS/$OPENIDEA_DEPENDS/" /output/DEBIAN/control

# COPY keeps the host's file modes (a 002 umask gives group-writable files)
RUN chmod -R u=rwX,go=rX /output \
    && chmod 755 /output/usr/bin/openidea /output/DEBIAN/postinst

RUN dpkg-deb -Zxz --build /output /open-idea_${FULL_VERSION}.deb
