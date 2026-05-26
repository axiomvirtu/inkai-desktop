/**
 * Helper utility functions for INKAI Desktop Application
 */

/**
 * Returns Hex color code for given belt (sabuk) name
 */
export const getSabukColor = (sabuk: string): string => {
  switch (sabuk.toLowerCase()) {
    case "putih":
      return "#FFFFFF";
    case "kuning":
      return "#FFD700";
    case "hijau":
      return "#228B22";
    case "biru":
      return "#1E90FF";
    case "coklat":
      return "#8B4513";
    case "hitam":
      return "#000000";
    default:
      return "#808080";
  }
};

/**
 * Returns belt rank label (e.g. Kyu 8 for White belt)
 */
export const getSabukLabel = (sabuk: string): string => {
  switch (sabuk.toLowerCase()) {
    case "putih":
      return "Kyu 8";
    case "kuning":
      return "Kyu 7";
    case "hijau":
      return "Kyu 5";
    case "biru":
      return "Kyu 4";
    case "coklat":
      return "Kyu 3";
    case "hitam":
      return "Dan 1";
    default:
      return "Kyu -";
  }
};

/**
 * Returns Indonesian name of day for given Date string
 */
export const getDayName = (dateStr: string): string => {
  const dayNames = ["Minggu", "Senin", "Selasa", "Rabu", "Kamis", "Jumat", "Sabtu"];
  try {
    const d = new Date(dateStr);
    if (isNaN(d.getTime())) return "Senin";
    return dayNames[d.getDay()];
  } catch {
    return "Senin";
  }
};
