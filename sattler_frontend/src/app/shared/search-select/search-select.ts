import { Component, ElementRef, HostListener, computed, input, output, signal, viewChild } from '@angular/core';

/** Ein Eintrag in der Auswahl, [detail] steht klein darunter (z. B. E-Mail oder Rasse) und wird mit durchsucht. */
export interface SearchSelectOption {
  id: string;
  label: string;
  detail?: string;
}

let nextId = 0;

/**
 * Auswahlfeld mit Suche: das Feld selbst ist die Suche. Zu zeigt es die Auswahl, beim Antippen wird es
 * leer und die Liste darunter wird beim Tippen gefiltert. Bedienbar mit Maus und Tastatur (↑ ↓ Enter Esc).
 */
@Component({
  selector: 'app-search-select',
  standalone: true,
  templateUrl: './search-select.html',
  styleUrl: './search-select.scss',
})
export class SearchSelectComponent {
  readonly options = input.required<SearchSelectOption[]>();
  /** ID des gewählten Eintrags */
  readonly value = input<string | null>(null);
  readonly placeholder = input('Bitte auswählen');
  readonly searchPlaceholder = input('Suchen …');
  readonly disabled = input(false);
  /** Name des Felds für Screenreader, z. B. "Reiter:in" */
  readonly label = input('');
  readonly valueChange = output<string>();

  readonly open = signal(false);
  readonly query = signal('');
  /** Markierter Eintrag in der gefilterten Liste (Tastatur) */
  readonly activeIndex = signal(0);
  readonly listId = `search-select-list-${nextId++}`;

  private readonly host = viewChild.required<ElementRef<HTMLElement>>('host');
  private readonly searchInput = viewChild.required<ElementRef<HTMLInputElement>>('searchInput');
  private readonly listElement = viewChild<ElementRef<HTMLElement>>('list');

  readonly selected = computed(() => this.options().find(option => option.id === this.value()) ?? null);

  /** Treffer der Suche, ohne Unterschied bei Groß-/Kleinschreibung und Akzenten */
  readonly filtered = computed(() => {
    const words = normalize(this.query()).split(/\s+/).filter(Boolean);
    if (!words.length) return this.options();
    return this.options().filter(option => {
      const text = normalize(`${option.label} ${option.detail ?? ''}`);
      return words.every(word => text.includes(word));
    });
  });

  /** Öffnet die Liste, das Feld wird leer zum Tippen, der gewählte Eintrag ist markiert */
  openList(): void {
    if (this.disabled() || this.open()) return;
    this.query.set('');
    const index = this.options().findIndex(option => option.id === this.value());
    this.activeIndex.set(Math.max(index, 0));
    this.open.set(true);
    this.scrollActiveIntoView();
  }

  /** Pfeil rechts im Feld: öffnet bzw. schließt und setzt den Cursor ins Feld */
  toggle(): void {
    if (this.disabled()) return;
    if (this.open()) {
      this.close();
      return;
    }
    this.searchInput().nativeElement.focus();
    this.openList();
  }

  /** Schließt die Liste, das Feld zeigt wieder die Auswahl */
  close(): void {
    this.open.set(false);
    this.query.set('');
  }

  choose(option: SearchSelectOption): void {
    this.valueChange.emit(option.id);
    this.close();
  }

  onSearch(value: string): void {
    if (!this.open()) this.openList();
    this.query.set(value);
    this.activeIndex.set(0);
  }

  onKeydown(event: KeyboardEvent): void {
    // zu: Pfeil nach unten oder Enter öffnet die Liste
    if (!this.open()) {
      if (event.key === 'ArrowDown' || event.key === 'Enter') {
        event.preventDefault();
        this.openList();
      }
      return;
    }
    const count = this.filtered().length;
    switch (event.key) {
      case 'ArrowDown':
        event.preventDefault();
        if (count) this.activeIndex.set((this.activeIndex() + 1) % count);
        this.scrollActiveIntoView();
        break;
      case 'ArrowUp':
        event.preventDefault();
        if (count) this.activeIndex.set((this.activeIndex() - 1 + count) % count);
        this.scrollActiveIntoView();
        break;
      case 'Enter': {
        event.preventDefault();
        const option = this.filtered()[this.activeIndex()];
        if (option) this.choose(option);
        break;
      }
      case 'Escape':
        event.preventDefault();
        this.close();
        break;
      case 'Tab':
        this.close();
        break;
    }
  }

  optionId(index: number): string {
    return `${this.listId}-${index}`;
  }

  /** Klick außerhalb schließt die Liste */
  @HostListener('document:pointerdown', ['$event'])
  onDocumentPointerDown(event: PointerEvent): void {
    if (this.open() && !this.host().nativeElement.contains(event.target as Node)) this.close();
  }

  private scrollActiveIntoView(): void {
    queueMicrotask(() => {
      const item = this.listElement()?.nativeElement.querySelector<HTMLElement>('[data-active="true"]');
      item?.scrollIntoView({ block: 'nearest' });
    });
  }
}

function normalize(value: string): string {
  return value
    .toLocaleLowerCase('de')
    .normalize('NFD')
    .replace(/[̀-ͯ]/g, '')
    .replace(/ß/g, 'ss');
}
