import React from "react";
import { AthleteModel } from "../types"; // adjust import path as needed

interface AthleteTableProps {
  athletes: AthleteModel[];
  onEdit?: (athlete: AthleteModel) => void;
  onDelete?: (id: string) => void;
}

export const AthleteTable: React.FC<AthleteTableProps> = ({ athletes, onEdit, onDelete }) => {
  return (
    <div className="overflow-auto rounded-lg shadow">
      <table className="min-w-full bg-white dark:bg-gray-800">
        <thead className="bg-gray-200 dark:bg-gray-700">
          <tr>
            <th className="px-4 py-2 text-left">Nama</th>
            <th className="px-4 py-2 text-left">Dojo</th>
            <th className="px-4 py-2 text-left">Sabuk</th>
            <th className="px-4 py-2 text-left">Status</th>
            <th className="px-4 py-2 text-left">Aksi</th>
          </tr>
        </thead>
        <tbody>
          {athletes.map((a) => (
            <tr key={a.id} className="border-b dark:border-gray-700">
              <td className="px-4 py-2">{a.name}</td>
              <td className="px-4 py-2">{a.dojo}</td>
              <td className="px-4 py-2">{a.sabuk}</td>
              <td className="px-4 py-2">{a.status}</td>
              <td className="px-4 py-2 space-x-2">
                {onEdit && (
                  <button
                    className="text-blue-600 hover:underline"
                    onClick={() => onEdit(a)}
                  >
                    Edit
                  </button>
                )}
                {onDelete && (
                  <button
                    className="text-red-600 hover:underline"
                    onClick={() => onDelete(a.id)}
                  >
                    Hapus
                  </button>
                )}
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
};
