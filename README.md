# Seguimiento Albacora · versión colaborativa (Supabase + GitHub)

Web estática (index.html) que guarda respuestas, acciones y preguntas nuevas en Supabase.
Todos los cambios se ven en tiempo real en los navegadores del equipo.

## 1. Supabase
1. Crea un proyecto en supabase.com (región UE, p. ej. Frankfurt).
2. SQL Editor → ejecuta `supabase/schema.sql` (antes, edita los correos del bloque 6).
3. SQL Editor → ejecuta `supabase/seed.sql` (carga los 16 puntos actuales).
4. Authentication → Sign In / Providers → Email activado.
5. Authentication → URL Configuration → Site URL y Redirect URLs = URL de GitHub Pages
   (p. ej. `https://TU-USUARIO.github.io/albacora-seguimiento/`).
   Recomendado: desactiva "Allow new users to sign up" o mantén la lista `miembros` (sin estar en ella no se ve nada).
6. Project Settings → API → copia Project URL y anon/publishable key en `config.js`.

## 2. GitHub
1. Crea un repositorio (privado si tienes plan que permita Pages privado; si es público, el código es visible pero los DATOS siguen protegidos por RLS).
2. Sube el contenido de esta carpeta (`git init && git add . && git commit -m "init" && git push`).
3. Settings → Pages → Source: **GitHub Actions**. El workflow incluido publica en cada push a `main`.

## 3. Equipo
- Añadir persona: `insert into public.miembros(email) values ('nombre@stratesys-ts.com');`
- Quitar persona: `delete from public.miembros where email='...';`
- Cada cambio registra fecha y autor (`updated_at`, `updated_by`).

## Notas
- Nunca pongas la `service_role` key en el repositorio; solo la anon/publishable.
- Edición simultánea del mismo campo: gana el último que guarda. El campo que estás escribiendo no se sobrescribe mientras tiene el foco.
- Copias de seguridad: botón "Exportar a Excel (CSV)" o Database → Backups en Supabase.
