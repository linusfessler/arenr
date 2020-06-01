FROM barichello/godot-ci:3.2.1

COPY . "~/arenr"

ENV BUILD_DIR = "~/arenr/builds/web"

RUN mkdir -p ${BUILD_DIR} \
    && /usr/local/bin/godot --path "~/arenr" --export "HTML5" ${BUILD_DIR}

CMD python -m http.server 443 --directory ${BUILD_DIR}
