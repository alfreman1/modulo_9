import { Injectable } from '@nestjs/common';
import { HttpService } from '@nestjs/axios';
import { firstValueFrom } from 'rxjs';

@Injectable()
export class ProductsService {
  private readonly productServiceUrl = process.env.PRODUCT_SERVICE_URL || 'http://localhost:3003';

  constructor(private readonly httpService: HttpService) {}

  async findAll() {
    try {
      const response = await firstValueFrom(
        this.httpService.get(`${this.productServiceUrl}/products`),
      );
      return response.data;
    } catch (error) {
      throw new Error('Error al conectar con el servicio de productos');
    }
  }

  async findOne(id: string) {
    try {
      const response = await firstValueFrom(
        this.httpService.get(`${this.productServiceUrl}/products/${id}`),
      );
      return response.data;
    } catch (error) {
      throw new Error('Error al conectar con el servicio de productos');
    }
  }

  async create(createProductDto: any) {
    try {
      const response = await firstValueFrom(
        this.httpService.post(`${this.productServiceUrl}/products`, createProductDto),
      );
      return response.data;
    } catch (error) {
      throw new Error('Error al conectar con el servicio de productos');
    }
  }

  async update(id: string, updateProductDto: any) {
    try {
      const response = await firstValueFrom(
        this.httpService.put(`${this.productServiceUrl}/products/${id}`, updateProductDto),
      );
      return response.data;
    } catch (error) {
      throw new Error('Error al conectar con el servicio de productos');
    }
  }

  async remove(id: string) {
    try {
      const response = await firstValueFrom(
        this.httpService.delete(`${this.productServiceUrl}/products/${id}`),
      );
      return response.data;
    } catch (error) {
      throw new Error('Error al conectar con el servicio de productos');
    }
  }
}




