// Teacup icon drawn to match @heroicons/react/24/outline (24px grid, 1.5 stroke, round caps).
// Heroicons has no cup/teacup icon, so the Tea Builder uses this one.
export function TeacupIcon({ className }: { className?: string }) {
  return (
    <svg
      xmlns="http://www.w3.org/2000/svg"
      fill="none"
      viewBox="0 0 24 24"
      strokeWidth={1.5}
      stroke="currentColor"
      aria-hidden="true"
      className={className}
    >
      {/* steam */}
      <path strokeLinecap="round" strokeLinejoin="round" d="M8 3.5c-.6.7-.6 1.6 0 2.3.6.7.6 1.6 0 2.3M11.5 3.5c-.6.7-.6 1.6 0 2.3.6.7.6 1.6 0 2.3" />
      {/* cup body */}
      <path strokeLinecap="round" strokeLinejoin="round" d="M4 11h11.5v3.25A4.75 4.75 0 0 1 10.75 19h-2A4.75 4.75 0 0 1 4 14.25V11Z" />
      {/* handle */}
      <path strokeLinecap="round" strokeLinejoin="round" d="M15.5 12h1.25a2.25 2.25 0 0 1 0 4.5H15" />
      {/* saucer */}
      <path strokeLinecap="round" strokeLinejoin="round" d="M3 21h14.5" />
    </svg>
  );
}
