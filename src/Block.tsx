import { numberToColor } from './util';

export type Position = [number, number];
interface BlockProps {
    value: number;
    position: Position;
}

/**
 * Formatea un número para mostrarlo de manera abreviada
 * - Números >= 1,000,000 se muestran como 1m,2m
 * - Números >= 10,000 se muestran como 10k, 20k
 * - Números menores se muestran normalmente
 */
function formatBlockValue(value: number): string {
    if (value === 0) return "";
    
    if (value >= 1000000) {
        const millions = Math.floor(value / 1000000);
        return `${millions}m`;
    }
    
    if (value >= 10000) {
        const thousands = Math.floor(value / 1000);
        return `${thousands}k`;
    }
    
    return value.toString();
}

function Block({ value, position }: BlockProps) {
    const [row, column] = position;
    return (
        <div
            className="block"
            style={{ backgroundColor: numberToColor(value), gridRow: row + 1, gridColumn: column + 1 }}
        >
            {formatBlockValue(value)}
        </div>
    );
}

export default Block;