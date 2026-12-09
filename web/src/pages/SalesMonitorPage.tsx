import { useSalesStream } from "@/hooks/useSalesStream";
import { SalesMonitorView } from "@/views/SalesMonitorView";

export function SalesMonitorPage() {
  const stream = useSalesStream();

  return (
    <SalesMonitorView
      summary={stream.summary}
      feed={stream.feed}
      isLoading={stream.isLoading}
      loadError={stream.loadError}
      connection={stream.connection}
      latestSaleId={stream.latestSaleId}
      soundEnabled={stream.soundEnabled}
      onToggleSound={stream.onToggleSound}
      onRetryLoad={stream.onRetryLoad}
    />
  );
}
