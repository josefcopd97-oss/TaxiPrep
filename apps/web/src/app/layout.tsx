import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "TaxiPrep — Preparación para el examen municipal de taxi",
  description:
    "Plataforma de preparación para el certificado municipal de conductor de taxi. Proyecto piloto en Málaga.",
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="es">
      <body>{children}</body>
    </html>
  );
}
