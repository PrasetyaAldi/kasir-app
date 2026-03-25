FROM ghcr.io/cirruslabs/flutter:stable

# Enable web support
RUN flutter config --enable-web

# Install x86_64 libraries needed to run Android SDK tools (AAPT2, NDK clang)
# via QEMU emulation on ARM64 hosts (e.g. Apple Silicon Mac)
RUN dpkg --add-architecture amd64 \
    && cat > /etc/apt/sources.list.d/amd64.sources <<'EOF'
Types: deb
Architectures: amd64
URIs: http://archive.ubuntu.com/ubuntu/
Suites: noble noble-updates noble-backports
Components: main restricted universe multiverse

Types: deb
Architectures: amd64
URIs: http://security.ubuntu.com/ubuntu/
Suites: noble-security
Components: main restricted universe multiverse
EOF
RUN sed -i '/^Types: deb/{/Architectures/!{N;s/\(Types: deb\n\)\(URIs: http:\/\/ports\)/\1Architectures: arm64\n\2/}}' \
      /etc/apt/sources.list.d/ubuntu.sources 2>/dev/null || true \
    && apt-get update -qq \
    && apt-get install -y --no-install-recommends \
       libc6:amd64 libstdc++6:amd64 zlib1g:amd64 \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Cache pub dependencies as a separate layer
COPY pubspec.yaml pubspec.lock* ./
RUN flutter pub get

COPY . .

EXPOSE 4000

CMD ["flutter", "run", "-d", "web-server", "--web-port", "4000", "--web-hostname", "0.0.0.0"]
