import type { ReactNode } from 'react';
import type { Preparation } from '@/lib/inventory';

// Small line icons for each preparation form. Shapes are shared between related
// forms (dropper bottle, bottle, jar, drop) and told apart by color.

const DROPPER = (
  <>
    <rect x="10" y="2" width="4" height="4" rx="1.5" />
    <path d="M9 8h6" />
    <rect x="7" y="8" width="10" height="13" rx="2" />
    <path d="M7 14h10" />
  </>
);

const BOTTLE = (
  <>
    <path d="M10 2h4" />
    <path d="M10.5 2v4.5L8 10v10a1 1 0 0 0 1 1h6a1 1 0 0 0 1-1V10l-2.5-3.5V2" />
    <path d="M8 14h8" />
  </>
);

const JAR = (
  <>
    <rect x="6" y="3" width="12" height="3" rx="1" />
    <path d="M7 6h10v13a2 2 0 0 1-2 2H9a2 2 0 0 1-2-2z" />
    <path d="M7 11h10" />
  </>
);

const TIN = (
  <>
    <ellipse cx="12" cy="9" rx="8" ry="3" />
    <path d="M4 9v6c0 1.7 3.6 3 8 3s8-1.3 8-3V9" />
  </>
);

const DROP = <path d="M12 3c3 4 6 7.5 6 11a6 6 0 0 1-12 0c0-3.5 3-7 6-11z" />;

const SPARKLE_DROP = (
  <>
    <path d="M10 6c2.5 3.3 5 6.2 5 9.2a5 5 0 0 1-10 0c0-3 2.5-5.9 5-9.2z" />
    <path d="M18 3v4M16 5h4" />
  </>
);

const SPRAY = (
  <>
    <rect x="6" y="10" width="9" height="11" rx="2" />
    <path d="M8 10V6h5v4" />
    <path d="M13 7h3" />
    <path d="M18.5 5.5h.01M20 7h.01M18.5 8.5h.01" strokeWidth="2.5" />
  </>
);

const LEAF = (
  <>
    <path d="M20 4C11 4 5 9 5 16c0 1.5.3 2.8.8 4C12.8 20 20 15 20 4z" />
    <path d="M5 20l9-9" />
  </>
);

const CAPSULE = (
  <>
    <rect x="3" y="8.5" width="18" height="7" rx="3.5" transform="rotate(-45 12 12)" />
    <path d="M9.5 9.5l5 5" />
  </>
);

const OTHER = (
  <>
    <circle cx="12" cy="12" r="8" />
    <path d="M8.5 12h.01M12 12h.01M15.5 12h.01" strokeWidth="2.5" />
  </>
);

const ICONS: Record<Preparation, { shape: ReactNode; color: string }> = {
  tincture:        { shape: DROPPER,      color: 'text-amber-700' },
  glycerite:       { shape: DROPPER,      color: 'text-violet-600' },
  essence:         { shape: DROPPER,      color: 'text-pink-500' },
  vinegar:         { shape: BOTTLE,       color: 'text-rose-700' },
  oxymel:          { shape: BOTTLE,       color: 'text-orange-600' },
  syrup:           { shape: BOTTLE,       color: 'text-fuchsia-700' },
  cordial:         { shape: BOTTLE,       color: 'text-red-600' },
  honey:           { shape: JAR,          color: 'text-yellow-600' },
  salve:           { shape: TIN,          color: 'text-teal-600' },
  oil:             { shape: DROP,         color: 'text-lime-600' },
  'essential-oil': { shape: SPARKLE_DROP, color: 'text-cyan-600' },
  spray:           { shape: SPRAY,        color: 'text-sky-600' },
  dried:           { shape: LEAF,         color: 'text-green-700' },
  capsule:         { shape: CAPSULE,      color: 'text-indigo-600' },
  other:           { shape: OTHER,        color: 'text-gray-500' },
};

export function PrepIcon({ preparation, className = 'h-3.5 w-3.5' }: { preparation: Preparation; className?: string }) {
  const icon = ICONS[preparation] ?? ICONS.other;
  return (
    <svg
      viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth={1.75}
      strokeLinecap="round" strokeLinejoin="round" aria-hidden="true"
      className={`inline-block shrink-0 ${icon.color} ${className}`}
    >
      {icon.shape}
    </svg>
  );
}

/** Herb thumbnail, or a sprout icon when the herb has no uploaded image */
export function HerbThumb({ url, className = 'h-10 w-10' }: { url?: string; className?: string }) {
  if (url) {
    return <img src={url} alt="" loading="lazy" className={`${className} shrink-0 rounded-md object-cover border border-green-200 bg-white`} />;
  }
  return (
    <span className={`${className} shrink-0 rounded-md border border-green-200 bg-green-100/70 flex items-center justify-center text-green-600`}>
      <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth={1.75} strokeLinecap="round" strokeLinejoin="round" className="h-1/2 w-1/2" aria-hidden="true">
        <path d="M12 21v-9" />
        <path d="M12 12C12 8 9 5 4 5c0 4 3 7 8 7z" />
        <path d="M12 14c0-3.5 2.5-6.5 8-6.5 0 3.5-2.5 6.5-8 6.5z" />
        <path d="M8 21h8" />
      </svg>
    </span>
  );
}
