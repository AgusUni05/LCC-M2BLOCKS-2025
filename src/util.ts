export function numberToColor(num: number) {
    switch (num) {
        case 2: return "#0083bb";
        case 4: return "#fc7f40";
        case 8: return "#e6538a";
        case 16: return "#058555";
        case 32: return "#b82bfa";
        case 64: return "#a24e78";
        case 128: return "#b9c508";
        case 256: return "#ff5733";
        case 512: return "#33ff57";
        case 1024: return "#3357ff";
        case 2048: return "#ff33a1";
        case 4096: return "#a133ff";
        case 8192: return "#33fff5";
        case 16384: return "#549080";
        case 32768: return "#ff8c33";
        case 65536: return "#8cff33";
        case 131072: return "#338cff";
        case 262144: return "#ff33d4";
        default: return "black";
    }
}

export function delay(milliseconds: number) {
    return new Promise(resolve => setTimeout(resolve, milliseconds));
}