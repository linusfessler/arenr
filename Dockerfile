# Builder
FROM barichello/godot-ci:3.2.1 as build
WORKDIR /usr/local/src/arenr
COPY . .
RUN mkdir -p build/web \
    && rm -rf build/web/* \
    && /usr/local/bin/godot --export "HTML5" build/web/index.html

# Server
FROM nginx:alpine

COPY nginx.conf /etc/nginx/nginx.conf
COPY default.conf.template /etc/nginx/conf.d/default.conf.template
RUN envsubst < /etc/nginx/conf.d/default.conf.template > /etc/nginx/conf.d/default.conf

COPY --from=build /usr/local/src/arenr/build/web /usr/share/nginx/html