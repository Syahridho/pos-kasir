export type EmployeeRole = "owner" | "cashier";
export type EmployeeStatus = "pending" | "active" | "inactive";

export type Employee = {
  id: string;
  name: string;
  email: string;
  phone: string;
  role: EmployeeRole;
  status: EmployeeStatus;
  avatarUrl: string;
  createdAt?: string;
};

export type AuthStatus = "memuat" | "belum-login" | "ditolak" | "siap";
