import { Component, OnInit } from '@angular/core';
import { RouterOutlet } from '@angular/router';
import { CommonModule } from '@angular/common';
import { AuthService } from './services/auth.service';
import { HttpClient, HttpHeaders } from '@angular/common/http';

@Component({
  selector: 'app-root',
  imports: [RouterOutlet, CommonModule],
  templateUrl: './app.html',
  styleUrl: './app.css'
})
export class App implements OnInit {
  protected readonly title = 'OAuth2 Demo Frontend';
  response: string = '';

  constructor(public authService: AuthService, private http: HttpClient) {}

  ngOnInit() {
    // Auto-login if code in URL
  }

  login() {
    this.authService.login();
  }

  logout() {
    this.authService.logout();
  }

  getUserName() {
    const claims = this.authService.identityClaims;
    return claims ? claims['preferred_username'] : '';
  }

  private getHeaders() {
    return new HttpHeaders({
      'Authorization': 'Bearer ' + this.authService.token
    });
  }

  callPublic() {
    this.http.get('http://localhost:8080/public', { responseType: 'text' }).subscribe(
      data => this.response = data,
      error => this.response = 'Error: ' + error.message
    );
  }

  callUser() {
    this.http.get('http://localhost:8080/user', { responseType: 'text', headers: this.getHeaders() }).subscribe(
      data => this.response = data,
      error => this.response = 'Error: ' + error.message
    );
  }

  callAdmin() {
    this.http.get('http://localhost:8080/admin', { responseType: 'text', headers: this.getHeaders() }).subscribe(
      data => this.response = data,
      error => this.response = 'Error: ' + error.message
    );
  }

  callAdminPermission() {
    this.http.get('http://localhost:8080/admin/permission', { responseType: 'text', headers: this.getHeaders() }).subscribe(
      data => this.response = data,
      error => this.response = 'Error: ' + error.message
    );
  }
}
