import { useCallback, useEffect, useState } from "react";

import { createEmployee, listEmployees, removeEmployee } from "@/api";
import type { Employee, LoginMethod } from "@/lib/auth";
import { errorText } from "@/lib/pos";

const EMP_STALE_MS = 60_000;
let memEmployees: Employee[] | null = null;
let memEmployeesAt = 0;
let inFlightEmployees: Promise<Employee[]> | null = null;

function fetchEmployeesDedup(force = false): Promise<Employee[]> {
  if (!force && inFlightEmployees) return inFlightEmployees;
  inFlightEmployees = listEmployees()
    .then((list) => {
      memEmployees = list;
      memEmployeesAt = Date.now();
      return list;
    })
    .finally(() => {
      inFlightEmployees = null;
    });
  return inFlightEmployees;
}

export function useEmployees() {
  const [employees, setEmployees] = useState<Employee[]>(
    () => memEmployees ?? [],
  );
  const [isLoading, setIsLoading] = useState(
    () => !(memEmployees !== null && Date.now() - memEmployeesAt < EMP_STALE_MS),
  );
  const [error, setError] = useState<string | null>(null);
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [removingId, setRemovingId] = useState<string | null>(null);

  const load = useCallback(async () => {
    const list = await fetchEmployeesDedup(true);
    setEmployees(list);
    setError(null);
  }, []);

  useEffect(() => {
    let active = true;
    if (memEmployees !== null && Date.now() - memEmployeesAt < EMP_STALE_MS) {
      return () => {
        active = false;
      };
    }

    fetchEmployeesDedup(false)
      .then((list) => {
        if (!active) return;
        setEmployees(list);
        setError(null);
      })
      .catch((e: unknown) => {
        if (active) setError(errorText(e));
      })
      .finally(() => {
        if (active) setIsLoading(false);
      });
    return () => {
      active = false;
    };
  }, []);

  const addEmployee = useCallback(
    async (
      email: string,
      name?: string,
      loginMethod: LoginMethod = "google",
      password?: string,
    ) => {
      setIsSubmitting(true);
      try {
        const created = await createEmployee({
          email,
          name,
          role: "cashier",
          loginMethod,
          password,
        });
        await load();
        return created;
      } finally {
        setIsSubmitting(false);
      }
    },
    [load],
  );

  const deleteEmployee = useCallback(
    async (id: string) => {
      setRemovingId(id);
      try {
        const removed = await removeEmployee(id);
        await load();
        return removed;
      } finally {
        setRemovingId(null);
      }
    },
    [load],
  );

  const retryLoad = useCallback(async () => {
    setIsLoading(true);
    try {
      await load();
    } catch (e) {
      setError(errorText(e));
    } finally {
      setIsLoading(false);
    }
  }, [load]);

  return {
    employees,
    isLoading,
    error,
    isSubmitting,
    removingId,
    addEmployee,
    deleteEmployee,
    retryLoad,
  };
}
