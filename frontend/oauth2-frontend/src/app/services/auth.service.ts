import { Injectable } from '@angular/core';
import { OAuthService } from 'angular-oauth2-oidc';
import { filter } from 'rxjs/operators';

@Injectable({
  providedIn: 'root'
})
export class AuthService {

  constructor(private oauthService: OAuthService) {
    this.configure();
  }

  private configure() {
    this.oauthService.configure({
      issuer: 'http://localhost:8085/realms/oauth2demo',
      redirectUri: window.location.origin,
      clientId: 'angular-client',
      responseType: 'code',
      scope: 'openid profile email',
      showDebugInformation: true,
      requireHttps: false
    });
    this.oauthService.loadDiscoveryDocumentAndTryLogin();

    this.oauthService.events
      .pipe(filter(e => e.type === 'token_received'))
      .subscribe(_ => {
        console.debug('state', this.oauthService.state);
      });
  }

  public login() {
    this.oauthService.initCodeFlow();
  }

  public logout() {
    this.oauthService.logOut();
  }

  public get identityClaims() {
    return this.oauthService.getIdentityClaims();
  }

  public get isLoggedIn() {
    return this.oauthService.hasValidAccessToken();
  }

  public get token() {
    return this.oauthService.getAccessToken();
  }

  public hasRole(role: string): boolean {
    const token = this.oauthService.getAccessToken();
    if (!token) return false;
    const payload = JSON.parse(atob(token.split('.')[1]));
    const roles = payload.realm_access?.roles || [];
    return roles.includes(role);
  }
}