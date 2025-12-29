#!/bin/bash

# Wait for Keycloak to be ready
echo "Waiting for Keycloak to start..."
until curl -s http://localhost:8085/realms/master >/dev/null; do
  sleep 5
done

echo "Keycloak is ready. Configuring..."

# Get admin token
ADMIN_TOKEN=$(curl -s -X POST http://localhost:8085/realms/master/protocol/openid-connect/token \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "username=admin&password=admin&grant_type=password&client_id=admin-cli" | jq -r '.access_token')

# Create realm
curl -X POST http://localhost:8085/admin/realms \
  -H "Authorization: Bearer $ADMIN_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "realm": "oauth2demo",
    "enabled": true,
    "registrationAllowed": true,
    "resetPasswordAllowed": true,
    "emailAsUsername": false
  }'

# Create roles
curl -X POST http://localhost:8085/admin/realms/oauth2demo/roles \
  -H "Authorization: Bearer $ADMIN_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"name": "USER"}'

curl -X POST http://localhost:8085/admin/realms/oauth2demo/roles \
  -H "Authorization: Bearer $ADMIN_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"name": "ADMIN"}'

# Create Spring Boot client
curl -X POST http://localhost:8085/admin/realms/oauth2demo/clients \
  -H "Authorization: Bearer $ADMIN_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "clientId": "spring-boot-client",
    "enabled": true,
    "clientAuthenticatorType": "client-secret",
    "secret": "your-client-secret",
    "directAccessGrantsEnabled": true,
    "serviceAccountsEnabled": true,
    "implicitFlowEnabled": false,
    "standardFlowEnabled": true,
    "publicClient": false,
    "protocol": "openid-connect",
    "attributes": {
      "saml.assertion.signature": "false",
      "saml.multivalued.roles": "false",
      "saml.force.post.binding": "false",
      "saml.encrypt": "false",
      "saml.server.signature": "false",
      "saml.server.signature.keyinfo.ext": "false",
      "exclude.session.state.from.auth.response": "false",
      "saml_force_name_id_format": "false",
      "saml.client.signature": "false",
      "tls.client.certificate.bound.access.tokens": "false",
      "saml.authnstatement": "false",
      "display.on.consent.screen": "false",
      "saml.onetimeuse.condition": "false"
    },
    "authenticationFlowBindingOverrides": {},
    "fullScopeAllowed": true,
    "nodeReRegistrationTimeout": -1,
    "protocolMappers": [
      {
        "name": "realm roles",
        "protocol": "openid-connect",
        "protocolMapper": "oidc-usermodel-realm-role-mapper",
        "consentRequired": false,
        "config": {
          "user.attribute": "foo",
          "access.token.claim": "true",
          "claim.name": "realm_access.roles",
          "jsonType.label": "String",
          "multivalued": "true"
        }
      }
    ],
    "defaultClientScopes": ["web-origins", "role_list", "roles", "profile", "email"],
    "optionalClientScopes": ["address", "phone", "offline_access", "microprofile-jwt"],
    "access": {
      "view": true,
      "configure": true,
      "manage": true
    },
    "redirectUris": ["http://localhost:8080/*"],
    "webOrigins": ["http://localhost:8080"]
  }'

# Create Angular client
curl -X POST http://localhost:8085/admin/realms/oauth2demo/clients \
  -H "Authorization: Bearer $ADMIN_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "clientId": "angular-client",
    "enabled": true,
    "clientAuthenticatorType": "client-secret",
    "directAccessGrantsEnabled": false,
    "serviceAccountsEnabled": false,
    "implicitFlowEnabled": false,
    "standardFlowEnabled": true,
    "publicClient": true,
    "protocol": "openid-connect",
    "attributes": {
      "saml.assertion.signature": "false",
      "saml.multivalued.roles": "false",
      "saml.force.post.binding": "false",
      "saml.encrypt": "false",
      "saml.server.signature": "false",
      "saml.server.signature.keyinfo.ext": "false",
      "exclude.session.state.from.auth.response": "false",
      "saml_force_name_id_format": "false",
      "saml.client.signature": "false",
      "tls.client.certificate.bound.access.tokens": "false",
      "saml.authnstatement": "false",
      "display.on.consent.screen": "false",
      "saml.onetimeuse.condition": "false"
    },
    "authenticationFlowBindingOverrides": {},
    "fullScopeAllowed": true,
    "nodeReRegistrationTimeout": -1,
    "protocolMappers": [],
    "defaultClientScopes": ["web-origins", "role_list", "roles", "profile", "email"],
    "optionalClientScopes": ["address", "phone", "offline_access", "microprofile-jwt"],
    "access": {
      "view": true,
      "configure": true,
      "manage": true
    },
    "redirectUris": ["http://localhost:4200/*"],
    "webOrigins": ["http://localhost:4200"]
  }'

# Enable OTP in browser flow
BROWSER_FLOW_ID=$(curl -s http://localhost:8085/admin/realms/oauth2demo/authentication/flows \
  -H "Authorization: Bearer $ADMIN_TOKEN" | jq -r '.[] | select(.alias == "browser") | .id')

# Get executions
EXECUTIONS=$(curl -s http://localhost:8085/admin/realms/oauth2demo/authentication/flows/$BROWSER_FLOW_ID/executions \
  -H "Authorization: Bearer $ADMIN_TOKEN")

# Add OTP execution
curl -X POST http://localhost:8085/admin/realms/oauth2demo/authentication/executions \
  -H "Authorization: Bearer $ADMIN_TOKEN" \
  -H "Content-Type: application/json" \
  -d "{
    \"parentFlow\": \"$BROWSER_FLOW_ID\",
    \"provider\": \"auth-otp-form\",
    \"requirement\": \"REQUIRED\"
  }"

echo "Keycloak configuration completed!"