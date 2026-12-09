import { formatRupiah } from "@/lib/format";

type MoneyProps = {
  value: number | bigint;
  className?: string;
};

export function Money({ value, className }: MoneyProps) {
  return <span className={className}>{formatRupiah(value)}</span>;
}
