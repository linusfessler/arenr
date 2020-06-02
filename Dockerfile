FROM barichello/godot-ci:3.2.1 as build
WORKDIR /usr/local/src/arenr
COPY . .
RUN mkdir -p build/web \
    && rm -rf build/web/* \
    && /usr/local/bin/godot --export "HTML5" build/web/index.html

FROM nginx:alpine
WORKDIR /usr/share/nginx/html
COPY --from=build /usr/local/src/arenr/build/web .
