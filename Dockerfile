FROM barichello/godot-ci:3.2.1

ENV BUILD_DIR = "~/arenr/builds/web"

RUN mkdir -p ${BUILD_DIR} \
    && chmod +x /root/.local/share/godot/templates/${GODOT_VERSION}.stable \
    && /root/.local/share/godot/templates/${GODOT_VERSION}.stable --export "HTML5" ${BUILD_DIR} \
    && mv ~${BUILD_DIR}/arenr.html ${BUILD_DIR}/index.html

CMD python -m http.server 443 --directory ${BUILD_DIR}
