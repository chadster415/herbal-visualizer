/** Common name plus plant part, skipping the part when the name already says it ("Wolfberry Fruit", not "Wolfberry Fruit (fruit)"). */
export function nameWithPart(name: string, part: string | null | undefined): string {
  const p = (part ?? '').trim().toLowerCase();
  return p && !name.toLowerCase().includes(p) ? `${name} (${p})` : name;
}
