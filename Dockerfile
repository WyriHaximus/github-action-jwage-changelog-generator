FROM wyrihaximusnet/php:8.6-nts-alpine-slim-dev-root AS install-dependencies
RUN mkdir /workdir
COPY ./composer.json /workdir
COPY ./composer.lock /workdir
WORKDIR /workdir
RUN composer install --ansi --no-progress --no-interaction --prefer-dist

## Compile runtime image
FROM wyrihaximusnet/php:8.6-nts-alpine-slim-root AS runtime
RUN mkdir /workdir
WORKDIR /workdir
COPY ./entrypoint.sh ./composer.* /workdir/
COPY --from=install-dependencies /workdir/vendor/ /workdir/vendor/
RUN ls -lasth ./
ENTRYPOINT ["/workdir/entrypoint.sh"]
