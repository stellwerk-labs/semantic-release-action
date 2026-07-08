FROM node:25.9.0-alpine

RUN apk add --no-cache git

WORKDIR /action

COPY ./action/package.json ./action/package-lock.json /action/

RUN npm ci

COPY ./action /action/

ENTRYPOINT ["/action/entrypoint.sh"]
