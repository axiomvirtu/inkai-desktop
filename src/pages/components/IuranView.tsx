import React from "react";
import type { PaymentModel } from "../types";

interface IuranViewProps {
  payments: PaymentModel[];
  onVerify: (id: string) => void;
  triggerNotification: (msg: string) => void;
}

export const IuranView: React.FC<IuranViewProps> = ({
  payments,
  onVerify,
  triggerNotification,
}) => {
  return (
    <div className="dp-feature-view">
      <div className="dp-view-header">
        <div>
          <h1 className="dp-view-title">Pencatatan Iuran Bulanan</h1>
          <p className="dp-view-subtitle">Keuangan › Iuran & Pembayaran</p>
        </div>
        <button
          className="dp-primary-btn"
          onClick={() => triggerNotification("Tagihan iuran bulan ini berhasil dipicu untuk semua anggota!")}
        >
          <span>Picu Tagihan Bulanan</span>
        </button>
      </div>

      <div className="dp-table-container">
        <table className="dp-data-table">
          <thead>
            <tr>
              <th>Nama Atlet</th>
              <th>Dojo Asal</th>
              <th>Bulan Tagihan</th>
              <th>Jumlah Tagihan</th>
              <th>Tanggal Pembayaran</th>
              <th>Status Bayar</th>
              <th>Aksi Verifikasi</th>
            </tr>
          </thead>
          <tbody>
            {payments.map((pay) => (
              <tr key={pay.id}>
                <td>
                  <strong>{pay.atletName}</strong>
                </td>
                <td>{pay.dojo}</td>
                <td>{pay.bulan}</td>
                <td>{pay.jumlah}</td>
                <td>{pay.tanggal}</td>
                <td>
                  <span className={`dp-status-pill ${pay.status.toLowerCase().replace(" ", "")}`}>
                    {pay.status}
                  </span>
                </td>
                <td>
                  {pay.status === "Pending" ? (
                    <button className="dp-primary-btn mini green" onClick={() => onVerify(pay.id)}>
                      Verifikasi Lunas
                    </button>
                  ) : pay.status === "Lunas" ? (
                    <span className="text-green font-bold" style={{ color: "#27AE60", fontWeight: "700" }}>
                      Terverifikasi
                    </span>
                  ) : (
                    <button
                      className="dp-primary-btn mini warning"
                      onClick={() => triggerNotification("Pemberitahuan tagihan dikirim ke WhatsApp Orang Tua!")}
                    >
                      Tagih WA
                    </button>
                  )}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
};

export default IuranView;
