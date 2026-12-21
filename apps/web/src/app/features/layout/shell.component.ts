import { Component, computed, inject, signal } from '@angular/core';
import { Router, RouterLink, RouterLinkActive, RouterOutlet } from '@angular/router';
import { AuthService } from '../../core/auth/auth.service';
import { MENU_ITEMS } from '../../shared/menu';

@Component({
  selector: 'app-shell',
  imports: [RouterOutlet, RouterLink, RouterLinkActive],
  templateUrl: './shell.component.html',
})
export class ShellComponent {
  private readonly auth = inject(AuthService);
  private readonly router = inject(Router);

  readonly nombre = this.auth.nombreCompleto;
  readonly rol = this.auth.currentRol;
  readonly collapsed = signal(false);

  readonly menu = computed(() =>
    MENU_ITEMS.filter((item) => {
      const rol = this.auth.currentRol();
      return rol ? item.roles.includes(rol) : false;
    }),
  );

  toggleSidebar(): void {
    this.collapsed.update((v) => !v);
  }

  async logout(): Promise<void> {
    this.auth.logout();
    await this.router.navigate(['/login']);
  }
}
