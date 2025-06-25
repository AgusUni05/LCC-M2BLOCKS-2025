/**
 * Convierte un número en un color hexadecimal
 * - Usa colores predefinidos para los valores comunes del juego
 * - Genera colores determinísticos para cualquier otro número
 * - Mantiene consistencia entre reinicios de la aplicación
 */
export function numberToColor(num: number): string {
    // Colores predefinidos
    const colorMap: {[key: number]: string} = {
        2: "#0083bb",
        4: "#fc7f40",
        8: "#e6538a",
        16: "#058555",
        32: "#b82bfa",
        64: "#a24e78",
        128: "#b9c508",
        256: "#ff5733",
        512: "#33ff57",
        1024: "#3357ff",
        2048: "#ff33a1",
        4096: "#a133ff",
        8192: "#33fff5",
        16384: "#549080",
        32768: "#ff8c33",
        65536: "#8cff33",
        131072: "#338cff",
        262144: "#ff33d4"
    };
    
    // Si el número está en el mapa, devuelve el color predefinido
    if (colorMap[num]) {
        return colorMap[num];
    }
    
    // Para cualquier otro número, generamos un color determinístico
    // basado en técnicas de hashing para garantizar consistencia
    
    // Determina el matiz (hue) basado en el número
    // Usamos una función de hash simple para distribuir los colores uniformemente
    const hashValue = hashNumber(num);
    const hue = hashValue % 360; // Valores entre 0-359 para cubrir todo el espectro
    
    // Saturación y brillo fijos para asegurar colores visibles
    const saturation = 65 + (hashValue % 20); // Rango 65-84%
    const lightness = 45 + (hashValue % 10);  // Rango 45-54%
    
    // Convertimos de HSL a hexadecimal
    return hslToHex(hue, saturation, lightness);
}

/**
 * Función de hash simple para generar un valor numérico a partir de otro número
 */
function hashNumber(num: number): number {
    // Multiplicamos por un número primo grande y tomamos módulo 2^24
    // para obtener una distribución uniforme
    return ((num * 2654435761) % 16777216);
}

/**
 * Convierte un color de formato HSL a hexadecimal
 */
function hslToHex(h: number, s: number, l: number): string {
    s /= 100;
    l /= 100;
    
    const c = (1 - Math.abs(2 * l - 1)) * s;
    const x = c * (1 - Math.abs((h / 60) % 2 - 1));
    const m = l - c / 2;
    
    let r = 0, g = 0, b = 0;
    
    if (0 <= h && h < 60) {
        r = c; g = x; b = 0;
    } else if (60 <= h && h < 120) {
        r = x; g = c; b = 0;
    } else if (120 <= h && h < 180) {
        r = 0; g = c; b = x;
    } else if (180 <= h && h < 240) {
        r = 0; g = x; b = c;
    } else if (240 <= h && h < 300) {
        r = x; g = 0; b = c;
    } else {
        r = c; g = 0; b = x;
    }
    
    // Convertir a hexadecimal
    const toHex = (value: number): string => {
        const hex = Math.round((value + m) * 255).toString(16);
        return hex.length === 1 ? '0' + hex : hex;
    };
    
    return `#${toHex(r)}${toHex(g)}${toHex(b)}`;
}

export function delay(milliseconds: number) {
    return new Promise(resolve => setTimeout(resolve, milliseconds));
}