import {
  createContext,
  createElement,
  useCallback,
  useContext,
  useEffect,
  useState,
  type ReactNode,
} from "react";

import { getStockFeatureSetting } from "@/api";
import { useAuth } from "@/hooks/useAuth";

type StockFeatureContextValue = {
  stockFeatureEnabled: boolean;
  isStockFeatureLoading: boolean;
  setStockFeatureEnabled: (enabled: boolean) => void;
  reloadStockFeature: () => Promise<void>;
};

const StockFeatureContext = createContext<StockFeatureContextValue>({
  stockFeatureEnabled: false,
  isStockFeatureLoading: true,
  setStockFeatureEnabled: () => {},
  reloadStockFeature: async () => {},
});

export function StockFeatureProvider({ children }: { children: ReactNode }) {
  const { status } = useAuth();
  const [stockFeatureEnabled, setStockFeatureEnabled] = useState(false);
  const [loaded, setLoaded] = useState(false);
  const [fetching, setFetching] = useState(false);

  const reloadStockFeature = useCallback(async () => {
    setFetching(true);
    try {
      const enabled = await getStockFeatureSetting();
      setStockFeatureEnabled(enabled);
    } catch {
      // Fallback aman: biarkan nilai terakhir / false jika gagal memuat.
    } finally {
      setLoaded(true);
      setFetching(false);
    }
  }, []);

  useEffect(() => {
    if (status === "siap") {
      void reloadStockFeature();
    } else if (status === "belum-login" || status === "ditolak") {
      setStockFeatureEnabled(false);
      setLoaded(false);
      setFetching(false);
    }
  }, [status, reloadStockFeature]);

  const isStockFeatureLoading =
    status === "memuat" || (status === "siap" && (!loaded || fetching));

  return createElement(
    StockFeatureContext.Provider,
    {
      value: {
        stockFeatureEnabled,
        isStockFeatureLoading,
        setStockFeatureEnabled,
        reloadStockFeature,
      },
    },
    children,
  );
}

export function useStockFeature() {
  return useContext(StockFeatureContext);
}
