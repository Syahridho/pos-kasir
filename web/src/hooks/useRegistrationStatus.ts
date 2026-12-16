import { useEffect, useState } from "react";

import { getRegistrationStatus } from "@/api";

export function useRegistrationStatus() {
  const [open, setOpen] = useState(false);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    let active = true;
    getRegistrationStatus()
      .then((isOpen) => {
        if (active) setOpen(isOpen);
      })
      .catch(() => {
        if (active) setOpen(false);
      })
      .finally(() => {
        if (active) setLoading(false);
      });
    return () => {
      active = false;
    };
  }, []);

  return { registrationOpen: open, isCheckingRegistration: loading };
}
