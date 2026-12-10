import { BrowserRouter } from "react-router-dom";

import { Toaster } from "@/components/ui/sonner";
import { AuthProvider } from "@/hooks/AuthProvider";
import { StockFeatureProvider } from "@/hooks/useStockFeature";
import { ThemeProvider } from "@/hooks/useTheme";
import { RootPage } from "@/pages/RootPage";

export default function App() {
  return (
    <ThemeProvider>
      <BrowserRouter>
        <AuthProvider>
          <StockFeatureProvider>
            <RootPage />
            <Toaster richColors position="top-right" />
          </StockFeatureProvider>
        </AuthProvider>
      </BrowserRouter>
    </ThemeProvider>
  );
}
