# asic-tools: the simulators and the layout checker that rSVsim and rMagic can run in
# Docker: Verilator, Icarus Verilog, ngspice, IRSIM and Netgen.
#
#   docker build -t asic-tools .
#
# To update a tool, change its version here, build, and run the test (see README.md).

ARG VERILATOR=v5.054
ARG IVERILOG=v13_0
ARG NGSPICE=ngspice-47
ARG IRSIM=9.7.121
ARG NETGEN=1.5.337

# Everything needed to compile; none of it is in the final image.
FROM ubuntu:24.04 AS build
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      ca-certificates git build-essential autoconf automake libtool flex bison gperf help2man \
      python3 perl libfl-dev zlib1g-dev libreadline-dev libfftw3-dev \
      m4 tcl-dev tk-dev libx11-dev libxt-dev
RUN git config --global advice.detachedHead false

FROM build AS verilator
ARG VERILATOR
RUN git clone --depth 1 -b $VERILATOR https://github.com/verilator/verilator /src
RUN cd /src && autoconf && ./configure --prefix=/opt/verilator && make -j"$(nproc)" \
      && make install && strip /opt/verilator/bin/verilator_bin \
      && rm -f /opt/verilator/bin/*_dbg && rm -rf /opt/verilator/share/man
RUN mkdir -p /opt/licenses/verilator && cp -r /src/LICENSE* /opt/licenses/verilator/

FROM build AS iverilog
ARG IVERILOG
RUN git clone --depth 1 -b $IVERILOG https://github.com/steveicarus/iverilog /src
RUN cd /src && sh autoconf.sh && ./configure --prefix=/opt/iverilog && make -j"$(nproc)" \
      && make install \
      && (find /opt/iverilog -type f -perm -u+x -exec strip {} + 2>/dev/null || true)
RUN mkdir -p /opt/licenses/iverilog && cp -r /src/COPYING /opt/licenses/iverilog/

FROM build AS ngspice
ARG NGSPICE
RUN git clone --depth 1 -b $NGSPICE https://git.code.sf.net/p/ngspice/ngspice /src
RUN cd /src && ./autogen.sh && ./configure --prefix=/opt/ngspice --without-x --enable-xspice \
      --enable-cider --enable-osdi --with-readline=yes --disable-debug CFLAGS=-O2 \
      && make -j"$(nproc)" && make install-strip
RUN mkdir -p /opt/licenses/ngspice && cp -r /src/COPYING /opt/licenses/ngspice/

# IRSIM without Tcl/Tk: plain commands on standard input, no window.
FROM build AS irsim
ARG IRSIM
RUN git clone --depth 1 -b $IRSIM https://github.com/RTimothyEdwards/irsim /src
RUN cd /src && ./configure --prefix=/opt/irsim --with-tcl=no && make && make install
RUN mkdir -p /opt/licenses/irsim && cp -r /src/COPYRIGHT /opt/licenses/irsim/

FROM build AS netgen
ARG NETGEN
RUN git clone --depth 1 -b $NETGEN https://github.com/RTimothyEdwards/netgen /src
RUN cd /src && ./configure --prefix=/opt/netgen && make && make install
RUN mkdir -p /opt/licenses/netgen && cp -r /src/Copying /opt/licenses/netgen/

FROM ubuntu:24.04
ARG VERILATOR
ARG IVERILOG
ARG NGSPICE
ARG IRSIM
ARG NETGEN
# g++, make, perl, zlib and lz4 (FST traces): Verilator and its simulations; tk: Netgen's library is linked to it
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      g++ make perl python3-minimal zlib1g-dev liblz4-dev libfl2 libreadline8t64 \
      libfftw3-double3 libgomp1 tcl tk libx11-6 libxt6t64 && rm -rf /var/lib/apt/lists/*
COPY --from=verilator /opt /opt
COPY --from=iverilog /opt /opt
COPY --from=ngspice /opt /opt
COPY --from=irsim /opt /opt
COPY --from=netgen /opt /opt
# in /usr/local/bin, so the tools are found whatever PATH the caller sets
RUN for t in verilator iverilog ngspice irsim netgen; do \
      for f in /opt/$t/bin/*; do ln -s "$f" /usr/local/bin/; done; done; \
    printf '%s\n' \
      "verilator $VERILATOR https://github.com/verilator/verilator" \
      "iverilog $IVERILOG https://github.com/steveicarus/iverilog" \
      "ngspice $NGSPICE https://git.code.sf.net/p/ngspice/ngspice" \
      "irsim $IRSIM https://github.com/RTimothyEdwards/irsim" \
      "netgen $NETGEN https://github.com/RTimothyEdwards/netgen" > /opt/versions.txt
COPY test /opt/test
LABEL org.opencontainers.image.source=https://github.com/GalaxyGroot/ASIC-TOOLS
WORKDIR /work
CMD ["bash"]
