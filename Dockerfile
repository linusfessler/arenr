# Builder
FROM barichello/godot-ci:3.2.1 as build
WORKDIR /usr/local/src/arenr
COPY . .
RUN mkdir -p build/web \
    && rm -rf build/web/* \
    && /usr/local/bin/godot --export "HTML5" build/web/index.html

# Server
FROM nginx:alpine

COPY default.conf.template /etc/nginx/conf.d/default.conf.template
COPY nginx.conf /etc/nginx/nginx.conf

WORKDIR /usr/share/nginx/html
COPY --from=build /usr/local/src/arenr/build/web .

CMD /bin/bash -c envsubst "\$PORT" < /etc/nginx/conf.d/default.conf.template > /etc/nginx/conf.d/default.conf \
    && nginx -g "daemon off;"