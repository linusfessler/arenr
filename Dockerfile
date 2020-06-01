FROM barichello/godot-ci:3.2.1

RUN mkdir -p /var/builds/arenr/web \
    && /root/.local/share/godot/templates/${GODOT_VERSION}.stable --export "HTML5" /var/builds/arenr/web \
    && mv /var/builds/arenr/web/arenr.html /var/builds/arenr/web/index.html

CMD python -m http.server 443 --directory /var/builds/arenr/web/index.html
