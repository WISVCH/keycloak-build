FROM quay.io/keycloak/keycloak:26.8.4@sha256:2fb894a2f22d48cecaf538fa7c552e6cbd8958dbd4f39f5c2718fbdf37778b17 AS keycloak-base

FROM keycloak-base AS builder
ENV KC_HEALTH_ENABLED=true
ENV KC_DB=postgres
WORKDIR /opt/keycloak
# for demonstration purposes only, please make sure to use proper certificates in production instead
# RUN keytool -genkeypair -storepass password -storetype PKCS12 -keyalg RSA -keysize 2048 -dname "CN=server" -alias server -ext "SAN:c=DNS:localhost,IP:127.0.0.1" -keystore conf/server.keystore
COPY --chown=keycloak:keycloak --chmod=644 ./target/keycloak-wisvch-custom-providers.jar /opt/keycloak/providers/keycloak-wisvch-custom-providers.jar
RUN /opt/keycloak/bin/kc.sh build

FROM keycloak-base
COPY --from=builder /opt/keycloak/ /opt/keycloak/
COPY ./themes /opt/keycloak/themes

# change these values to point to a running postgres instance
ENTRYPOINT ["/opt/keycloak/bin/kc.sh"]
