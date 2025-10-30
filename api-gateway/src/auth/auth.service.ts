import { Injectable } from '@nestjs/common';
import { HttpService } from '@nestjs/axios';
import { firstValueFrom } from 'rxjs';

@Injectable()
export class AuthService {
  private readonly authServiceUrl = process.env.AUTH_SERVICE_URL || 'http://localhost:3002';

  constructor(private readonly httpService: HttpService) {}

  async login(email: string, password: string) {
    try {
      const response = await firstValueFrom(
        this.httpService.post(`${this.authServiceUrl}/auth/login`, {
          email,
          password,
        }),
      );
      return response.data;
    } catch (error) {
      throw new Error('Error al conectar con el servicio de autenticación');
    }
  }

  async register(name: string, email: string, password: string) {
    try {
      const response = await firstValueFrom(
        this.httpService.post(`${this.authServiceUrl}/auth/register`, {
          name,
          email,
          password,
        }),
      );
      return response.data;
    } catch (error) {
      throw new Error('Error al conectar con el servicio de autenticación');
    }
  }
}




