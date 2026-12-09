import { AlertCircle, CheckCircle2 } from "lucide-react";

import {
  Alert,
  AlertDescription,
  AlertTitle,
} from "@/components/ui/alert";
import type { Notice } from "@/lib/pos";

type NoticeAlertProps = {
  notice: Notice;
};

export function NoticeAlert({ notice }: NoticeAlertProps) {
  return (
    <Alert variant={notice.type === "error" ? "destructive" : "default"}>
      {notice.type === "error" ? (
        <AlertCircle className="size-4" />
      ) : (
        <CheckCircle2 className="size-4" />
      )}
      <AlertTitle>{notice.type === "error" ? "Gagal" : "Sukses"}</AlertTitle>
      <AlertDescription>{notice.text}</AlertDescription>
    </Alert>
  );
}
