# OAuth2 Demo with Spring Boot and Keycloak

This project demonstrates OAuth2 integration with Spring Boot backend, Keycloak identity provider, and Angular frontend, including user registration, 2FA, and RBAC.

## Components
- **Backend**: Spring Boot 3.x with PostgreSQL
- **Identity Provider**: Keycloak 26 with PostgreSQL
- **Frontend**: Angular 17 with OAuth2 OIDC

## Setup Instructions

### 1. Start Infrastructure
```bash
docker-compose up -d
```

This starts PostgreSQL and Keycloak.

### 2. Configure Keycloak
1. Access Keycloak admin console: http://localhost:8085
2. Login with admin/admin
3. Create realm: `oauth2demo`
4. In realm settings:
   - Enable user registration
   - Enable email as username (optional)
5. Create roles: `USER`, `ADMIN`
6. Create clients:
   - **spring-boot-client**:
     - Client type: OpenID Connect
     - Authentication flow: Standard flow
     - Valid redirect URIs: `http://localhost:8080/*`
     - Web origins: `http://localhost:8080`
     - Client authentication: On
     - Note the client secret (set to "your-client-secret" or update application.yml)
   - **angular-client**:
     - Client type: OpenID Connect
     - Authentication flow: Standard flow
     - Valid redirect URIs: `http://localhost:4200/*`
     - Web origins: `http://localhost:4200`
     - Client authentication: Off (public client)
7. Enable 2FA:
   - Go to Authentication > Flows > Browser
   - Add execution: OTP Form, set to Required
   - Configure OTP policy (TOTP, 6 digits)
8. Create users and assign roles

### 3. Configure Environment
Set the Keycloak client secret in `backend/src/main/resources/application.yml`:
```yaml
spring:
  security:
    oauth2:
      client:
        registration:
          keycloak:
            client-secret: YOUR_CLIENT_SECRET_HERE
```

### 4. Run Applications
```bash
# Backend
cd backend
mvn spring-boot:run

# Frontend
cd frontend/oauth2-frontend
npm start
```

### 5. Test
- Frontend: http://localhost:4200
- Register/login via Keycloak
- Test role-based endpoints

## Features
- OAuth2/OIDC authentication
- User self-registration
- 2FA with TOTP
- RBAC (USER/ADMIN roles)
- Permission-based access control (e.g., read:admin permission)
- JWT token validation
- REST API with role and permission-based access