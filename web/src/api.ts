// src/api.ts
import { createClient } from "@connectrpc/connect";
import { createConnectTransport } from "@connectrpc/connect-web";
import { ProductService } from "./gen/pos/v1/product_pb";
import { SaleService } from "./gen/pos/v1/sale_pb";

const transport = createConnectTransport({ baseUrl: "/" });

export const productClient = createClient(ProductService, transport);
export const saleClient = createClient(SaleService, transport);
