/* eslint-disable react-refresh/only-export-components */
import type { ReactNode } from "react"
import { Button as ButtonPrimitive } from "@base-ui/react/button"
import { cva, type VariantProps } from "class-variance-authority"
import { Loader2 } from "lucide-react"
import { cn } from "cn"

const chunkyBase =
  "border-2 border-b-4 active:not-aria-[haspopup]:translate-y-[2px] active:not-aria-[haspopup]:border-b-2"

const buttonVariants = cva(
  "group/button inline-flex shrink-0 items-center justify-center rounded-[var(--radius-md)] border border-transparent bg-clip-padding text-sm font-semibold whitespace-nowrap transition-[transform,background-color,border-color,color,box-shadow] duration-150 outline-none select-none focus-visible:border-ring focus-visible:ring-3 focus-visible:ring-ring/35 disabled:pointer-events-none disabled:opacity-50 aria-invalid:border-destructive aria-invalid:ring-3 aria-invalid:ring-destructive/20 [&_svg]:pointer-events-none [&_svg]:shrink-0 [&_svg:not([class*='size-'])]:size-4",
  {
    variants: {
      variant: {
        default: cn(
          chunkyBase,
          "border-primary-active bg-primary text-primary-foreground hover:bg-primary-hover"
        ),
        primary: cn(
          chunkyBase,
          "border-primary-active bg-primary text-primary-foreground hover:bg-primary-hover"
        ),
        outline: cn(
          chunkyBase,
          "border-border bg-surface text-foreground hover:bg-surface-muted aria-expanded:bg-surface-muted"
        ),
        secondary: cn(
          chunkyBase,
          "border-border bg-secondary text-secondary-foreground hover:bg-surface-muted aria-expanded:bg-surface-muted"
        ),
        ghost:
          "border-transparent hover:bg-surface-muted hover:text-foreground aria-expanded:bg-surface-muted",
        destructive: cn(
          chunkyBase,
          "border-danger/80 bg-danger-soft text-danger-soft-foreground hover:bg-danger/15"
        ),
        danger: cn(
          chunkyBase,
          "border-danger/90 bg-danger text-danger-foreground hover:bg-danger/90"
        ),
        link: "border-transparent text-primary underline-offset-4 hover:underline",
      },
      size: {
        default: "h-10 gap-2 px-4",
        md: "h-10 gap-2 px-4",
        xs: "h-7 gap-1 rounded-[var(--radius-sm)] px-2.5 text-xs [&_svg:not([class*='size-'])]:size-3",
        sm: "h-9 gap-1.5 rounded-[var(--radius-sm)] px-3 text-xs [&_svg:not([class*='size-'])]:size-3.5",
        lg: "h-11 gap-2 rounded-[var(--radius-md)] px-5 text-sm",
        icon: "size-10",
        "icon-xs": "size-7 rounded-[var(--radius-sm)] [&_svg:not([class*='size-'])]:size-3",
        "icon-sm": "size-8 rounded-[var(--radius-sm)]",
        "icon-lg": "size-11",
      },
    },
    defaultVariants: {
      variant: "default",
      size: "default",
    },
  }
)

function Button({
  className,
  variant = "default",
  size = "default",
  loading = false,
  leftIcon,
  rightIcon,
  disabled,
  children,
  ...props
}: ButtonPrimitive.Props &
  VariantProps<typeof buttonVariants> & {
    loading?: boolean
    leftIcon?: ReactNode
    rightIcon?: ReactNode
  }) {
  return (
    <ButtonPrimitive
      data-slot="button"
      disabled={disabled || loading}
      className={cn(buttonVariants({ variant, size, className }))}
      {...props}
    >
      {loading ? (
        <Loader2 className="size-4 animate-spin" aria-hidden="true" />
      ) : (
        leftIcon
      )}
      {children}
      {!loading ? rightIcon : null}
    </ButtonPrimitive>
  )
}

export { Button, buttonVariants }
