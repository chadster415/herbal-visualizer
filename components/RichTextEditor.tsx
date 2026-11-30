'use client';

// Ported from apothetracker/src/components/editor/RichTextEditor.tsx
// (shadcn Button / lucide icons swapped for plain buttons + heroicons)

import { useEditor, EditorContent, type Editor } from '@tiptap/react';
import StarterKit from '@tiptap/starter-kit';
import Link from '@tiptap/extension-link';
import Placeholder from '@tiptap/extension-placeholder';
import {
  BoldIcon, ItalicIcon, H2Icon, H3Icon, ListBulletIcon, NumberedListIcon,
  LinkIcon, ArrowUturnLeftIcon, ArrowUturnRightIcon,
} from '@heroicons/react/24/outline';

interface RichTextEditorProps {
  content: string;
  onChange: (html: string, text: string) => void;
  placeholder?: string;
  className?: string;
  autoFocus?: boolean;
}

function ToolbarBtn({ onClick, active, children, title }: {
  onClick: () => void;
  active?: boolean;
  children: React.ReactNode;
  title: string;
}) {
  return (
    <button
      type="button"
      title={title}
      onMouseDown={(e) => e.preventDefault()}
      onClick={onClick}
      className={`h-8 w-8 flex items-center justify-center rounded-md text-gray-500 hover:bg-gray-100 hover:text-gray-800 transition-colors ${active ? 'bg-gray-100 text-gray-900' : ''}`}
    >
      {children}
    </button>
  );
}

function Toolbar({ editor }: { editor: Editor }) {
  return (
    <div className="flex flex-wrap items-center gap-0.5 border-b border-gray-200 px-2 py-1">
      <ToolbarBtn title="Bold" active={editor.isActive('bold')} onClick={() => editor.chain().focus().toggleBold().run()}>
        <BoldIcon className="h-4 w-4" />
      </ToolbarBtn>
      <ToolbarBtn title="Italic" active={editor.isActive('italic')} onClick={() => editor.chain().focus().toggleItalic().run()}>
        <ItalicIcon className="h-4 w-4" />
      </ToolbarBtn>
      <ToolbarBtn title="Heading 2" active={editor.isActive('heading', { level: 2 })} onClick={() => editor.chain().focus().toggleHeading({ level: 2 }).run()}>
        <H2Icon className="h-4 w-4" />
      </ToolbarBtn>
      <ToolbarBtn title="Heading 3" active={editor.isActive('heading', { level: 3 })} onClick={() => editor.chain().focus().toggleHeading({ level: 3 }).run()}>
        <H3Icon className="h-4 w-4" />
      </ToolbarBtn>
      <ToolbarBtn title="Bullet list" active={editor.isActive('bulletList')} onClick={() => editor.chain().focus().toggleBulletList().run()}>
        <ListBulletIcon className="h-4 w-4" />
      </ToolbarBtn>
      <ToolbarBtn title="Numbered list" active={editor.isActive('orderedList')} onClick={() => editor.chain().focus().toggleOrderedList().run()}>
        <NumberedListIcon className="h-4 w-4" />
      </ToolbarBtn>
      <ToolbarBtn title="Blockquote" active={editor.isActive('blockquote')} onClick={() => editor.chain().focus().toggleBlockquote().run()}>
        <span className="text-lg leading-none font-serif">&ldquo;</span>
      </ToolbarBtn>
      <ToolbarBtn
        title="Link"
        active={editor.isActive('link')}
        onClick={() => {
          const url = window.prompt('URL');
          if (url) editor.chain().focus().setLink({ href: url }).run();
          else editor.chain().focus().unsetLink().run();
        }}
      >
        <LinkIcon className="h-4 w-4" />
      </ToolbarBtn>
      <div className="ml-auto flex gap-0.5">
        <ToolbarBtn title="Undo" onClick={() => editor.chain().focus().undo().run()}>
          <ArrowUturnLeftIcon className="h-4 w-4" />
        </ToolbarBtn>
        <ToolbarBtn title="Redo" onClick={() => editor.chain().focus().redo().run()}>
          <ArrowUturnRightIcon className="h-4 w-4" />
        </ToolbarBtn>
      </div>
    </div>
  );
}

export function RichTextEditor({ content, onChange, placeholder = 'Write something...', className = '', autoFocus }: RichTextEditorProps) {
  const editor = useEditor({
    immediatelyRender: false,
    autofocus: autoFocus ? 'end' : false,
    extensions: [
      StarterKit,
      Link.configure({ openOnClick: false, HTMLAttributes: { class: 'text-green-700 underline' } }),
      Placeholder.configure({ placeholder }),
    ],
    content,
    onUpdate: ({ editor }) => onChange(editor.getHTML(), editor.getText()),
    editorProps: {
      attributes: { class: 'focus:outline-none min-h-[180px] px-3 py-2' },
    },
  });

  if (!editor) return null;

  return (
    <div className={`rounded-md border border-gray-300 bg-white shadow-sm ${className}`}>
      <Toolbar editor={editor} />
      <div className="tiptap-editor">
        <EditorContent editor={editor} />
      </div>
    </div>
  );
}

/** Read-only render of saved editor HTML (goes through Tiptap's schema, so no raw innerHTML). */
export function RichTextViewer({ content, className = '' }: { content: string; className?: string }) {
  const editor = useEditor({
    immediatelyRender: false,
    editable: false,
    extensions: [
      StarterKit,
      Link.configure({ openOnClick: true, HTMLAttributes: { class: 'text-green-700 underline', target: '_blank', rel: 'noopener noreferrer' } }),
    ],
    content,
  }, [content]);

  if (!editor) return null;

  return (
    <div className={`tiptap-editor tiptap-readonly ${className}`}>
      <EditorContent editor={editor} />
    </div>
  );
}
