import React from "react";
import type { DojoModel } from "../types"; // adjust path as needed

interface DojoTableProps {
  dojos: DojoModel[];
  onEdit?: (dojo: DojoModel) => void;
  onDelete?: (id: string) => void;
}

export const DojoTable: React.FC<DojoTableProps> = ({ dojos, onEdit, onDelete }) => {
  return (
    <div className="overflow-x-auto rounded-lg shadow">
      <table className="min-w-full bg-white dark:bg-gray-800">
        <thead className="bg-gray-100 dark:bg-gray-700">
          <tr>
            <th className="px-4 py-2 text-left">Nama Dojo</th>
            <th className="px-4 py-2 text-left">Kota</th>
            <th className="px-4 py-2 text-left">Pengurus</th>
            <th className="px-4 py-2 text-left">Aksi</th>
          </tr>
        </thead>
        <tbody>
          {dojos.map((dojo) => (
            <tr key={dojo.id} className="border-t dark:border-gray-600">
              <td className="px-4 py-2">{dojo.name}</td>
              <td className="px-4 py-2">{dojo.kota}</td>
              <td className="px-4 py-2">{dojo.pengurus}</td>
              <td className="px-4 py-2 space-x-2">
                {onEdit && (
                  <button
                    className="text-blue-600 hover:underline"
                    onClick={() => onEdit(dojo)}
                  >
                    Edit
                  </button>
                )}
                {onDelete && (
                  <button
                    className="text-red-600 hover:underline"
                    onClick={() => onDelete(dojo.id)}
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

export default DojoTable;
