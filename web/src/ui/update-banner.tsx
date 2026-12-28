import { ArrowsClockwise } from "@phosphor-icons/react";
import { X } from "lucide-react";
import { useEffect, useState } from "react";

/** On start, quietly ask whether a newer release exists; if so, show a small banner.
 *  Dismissing it hides that version for good; a later release shows again. */
export function UpdateBanner({ onOpen }: { onOpen: () => void }) {
  const [latest, setLatest] = useState<string | null>(null);
  useEffect(() => {
    const t = setTimeout(async () => {
      try {
        const r = await fetch("/api/update-check");
        if (!r.ok) return;
        const i = await r.json() as { latest: string | null; newer: boolean };
        if (i.newer && i.latest && localStorage.getItem("update-dismissed") !== i.latest) setLatest(i.latest);
      } catch { /* offline: say nothing */ }
    }, 4000);
    return () => clearTimeout(t);
  }, []);
  if (!latest) return null;
  const dismiss = () => { localStorage.setItem("update-dismissed", latest); setLatest(null); };
  return (
    <div role="status" className="fixed bottom-4 right-4 z-50 flex items-center gap-3 rounded-xl border border-accent/40 bg-card px-4 py-2.5 text-[13px] shadow-lg">
      <ArrowsClockwise size={16} className="text-accent" />
      <span><b>{latest}</b> is available</span>
      <button className="font-semibold text-accent hover:underline" onClick={() => { onOpen(); dismiss(); }}>See what's new</button>
      <button aria-label="Dismiss" className="text-ink2 hover:text-ink" onClick={dismiss}><X size={14} /></button>
    </div>
  );
}
