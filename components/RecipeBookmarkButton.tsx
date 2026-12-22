'use client';

// Bookmark toggle for a recipe (icon, plus a label when asked), used on the recipe page and on Tea Builder recipe cards.
// Bookmarks are listed under the Recipes tab of the Tea Builder's Saved panel.
import { BookmarkIcon } from '@heroicons/react/24/outline';
import { BookmarkIcon as BookmarkSolidIcon } from '@heroicons/react/24/solid';

interface Props {
  bookmarked: boolean;
  onToggle: () => void;
  className?: string;
  /** Show "Bookmark" / "Bookmarked" next to the icon */
  showLabel?: boolean;
}

export function RecipeBookmarkButton({ bookmarked, onToggle, className = '', showLabel = false }: Props) {
  const Icon = bookmarked ? BookmarkSolidIcon : BookmarkIcon;
  return (
    <button
      onClick={(e) => { e.stopPropagation(); onToggle(); }}
      title={bookmarked ? 'Remove bookmark' : 'Bookmark this recipe (listed under Saved > Recipes in the Tea Builder)'}
      aria-label={bookmarked ? 'Remove bookmark' : 'Bookmark recipe'}
      aria-pressed={bookmarked}
      className={`inline-flex items-center gap-1.5 p-1 rounded-md text-sm transition-colors ${bookmarked ? 'text-amber-600 hover:text-amber-700 dark:text-amber-400' : 'text-gray-400 hover:text-green-700 dark:hover:text-green-300'} ${className}`}
    >
      <Icon className="w-5 h-5" />
      {showLabel && (bookmarked ? 'Bookmarked' : 'Bookmark')}
    </button>
  );
}
