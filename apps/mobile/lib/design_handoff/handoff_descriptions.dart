import 'package:muru_mobile/design_handoff/screen_catalog.dart';

/// Spanish blurbs for designer Ñata: qué hace, qué partes tiene, cómo diseñarla.
class HandoffDescriptions {
  HandoffDescriptions._();

  static String forEntry(ScreenCatalogEntry entry) {
    switch (entry.module) {
      case 'cimientos':
        return _cimientos(entry.state);
      case 'primer':
        return _primer(entry.state);
      case 'salud':
        return _salud(entry.state);
      case 'incidents':
        return _incidents(entry.state);
      case 'care_tasks':
        return _care(entry.state);
      case 'history':
        return _history(entry.state);
      case 'expenses':
        return _expenses(entry.state);
      case 'services':
        return _services(entry.state);
      case 'soft_gate':
        return _softGate(entry.state);
      case 'admin_login':
        return _adminLogin(entry.state);
      case 'catalog':
        return _adminCatalog(entry.state);
      default:
        return 'Pantalla ${entry.module} (${entry.state.name}).';
    }
  }

  static String _cimientos(HandoffStateKind state) {
    const base =
        'Qué es: pantalla base del hogar (Cimientos). Aquí el cuidador crea '
        'el hogar, ve el código de invitación y sincroniza. '
        'Partes: barra de título "Muru", franja de propósito, campo nombre del '
        'hogar, campo/código de invitación, botones Crear hogar / Mostrar código / '
        'Aceptar invitación / Sync, y barra inferior de navegación. '
        'Cómo diseñar: que se note "esto es el hogar", no un perfil de mascota; '
        'CTAs grandes y claros. Escenario: Ana crea "Casa Luna" e invita a su hermana.';
    return switch (state) {
      HandoffStateKind.empty =>
        '$base Estado vacío: aún no hay hogar; mensaje + CTA Crear hogar.',
      HandoffStateKind.error =>
        '$base ERROR: falló la sincronización con el servidor. '
            'Mostrar tarjeta de error con el mensaje "No se pudo sincronizar el hogar" '
            'y botones Reintentar / Cerrar. El usuario puede reintentar Sync o cerrar el aviso.',
      _ => '$base Estado feliz: hogar creado y código visible (ej. AB12CD).',
    };
  }

  static String _primer(HandoffStateKind state) {
    const base =
        'Qué es: Primer producto — perfil de la mascota, comida, calendario y documentos. '
        'Partes: título "Muru - Primer producto", sección Perfil (Nombre, Especie/raza, '
        'Guardar perfil), sección Comida y calendario (Registrar comida, Vincular calendario), '
        'sección Documentos (lista de archivos + Guardar documento), nav inferior. '
        'Cómo diseñar: se debe distinguir de Incidencias (aquí es ficha/comida/docs, no vómito). '
        'Escenario: Ana guarda a Luna (perro mestizo) y sube vacuna.pdf.';
    return switch (state) {
      HandoffStateKind.empty =>
        '$base Estado vacío: campos vacíos y lista "(sin documentos)".',
      HandoffStateKind.error =>
        '$base ERROR: se excedió la cuota de archivo/documentos. '
            'Tarjeta: "No se pudo guardar el documento — cuota llena" + Reintentar / Cerrar. '
            'El usuario puede liberar espacio o cerrar el aviso.',
      _ => '$base Estado feliz: Luna + vacuna.pdf visibles.',
    };
  }

  static String _salud(HandoffStateKind state) {
    const base =
        'Qué es: Salud completa — peso, notas clínicas y vault de archivos de salud. '
        'Nunca diagnostica. Partes: título Salud, aviso anti-diagnóstico, Abrir mascota, '
        'campos Peso y Nota, Guardar peso, lista del vault, Subir a vault, nav. '
        'Cómo diseñar: look de ficha clínica ligera; separar claramente de Incidencias. '
        'Escenario: Ana registra 12.4 kg y un lab en el vault.';
    return switch (state) {
      HandoffStateKind.empty =>
        '$base Estado vacío: sin mascota/vault vacío; CTA Abrir mascota.',
      HandoffStateKind.error =>
        '$base ERROR: Salud quedó en solo lectura (sin permiso de escritura). '
            'Tarjeta: "No puedes editar Salud ahora (solo lectura)" + Reintentar / Cerrar. '
            'El usuario puede pedir permiso al dueño o cerrar.',
      _ => '$base Estado feliz: peso y archivos de vault visibles.',
    };
  }

  static String _incidents(HandoffStateKind state) {
    const base =
        'Qué es: crear/registrar una incidencia rápida de la mascota (vómito, diarrea, '
        'no comió, etc.). Partes: título Incidencias, aviso anti-diagnóstico, botones de '
        'mascota, chips de tipo, severidad, duración, nota, checkbox También en Salud, '
        'Guardar rápido / Más información, nav. '
        'Cómo diseñar: que se lea "formulario de incidente", no perfil. Chips visibles. '
        'Escenario: Luna vomitó; Ana elige Vómito, severidad Leve y guarda.';
    return switch (state) {
      HandoffStateKind.empty =>
        '$base Estado vacío: falta mascota activa; mensaje + Abrir mascota activa.',
      HandoffStateKind.error =>
        '$base ERROR: eligió tipo "Otro" sin escribir la nota obligatoria. '
            'Tarjeta: "Falta la nota para Otro — no se guardó la incidencia" + '
            'Reintentar / Cerrar. El usuario completa el campo Nota y reintenta Guardar.',
      HandoffStateKind.prompt =>
        'Qué es: prompt de feeding "no comió" — preguntar si también anotar incidencia. '
            'Partes: título Incidencias, mensaje del prompt, Sí anotar / No gracias. '
            'Cómo diseñar: diálogo/bloque claro, no un form completo. '
            'Escenario: Ana marcó que Luna no comió y decide si crear incidencia.',
      _ => '$base Estado feliz: form completo con Vómito seleccionado y Guardar rápido.',
    };
  }

  static String _care(HandoffStateKind state) {
    const base =
        'Qué es: tareas de cuidado por mascota (medicación, paseo) con atribución. '
        'Partes: título Tareas, Abrir mascota, lista de tareas, Completar tarea, '
        'Atribuir cuidador, nav. Cómo diseñar: lista + CTA completar; no confundir con Historial. '
        'Escenario: Ana marca "Medicación mañana" como hecha.';
    return switch (state) {
      HandoffStateKind.empty =>
        '$base Estado vacío: "(sin tareas pendientes)".',
      HandoffStateKind.error =>
        '$base ERROR: tareas en solo lectura. '
            'Tarjeta: "No se pudo completar la tarea (solo lectura)" + Reintentar / Cerrar.',
      _ => '$base Estado feliz: dos tareas pendientes en la lista.',
    };
  }

  static String _history(HandoffStateKind state) {
    const base =
        'Qué es: historial del hogar (día a día + filtro clínico). '
        'Partes: título Historial, lista de eventos, Filtro clínico, Abrir peso / Abrir incidencia, nav. '
        'Cómo diseñar: feed cronológico; distinto de "crear incidencia". '
        'Escenario: Ana revisa vómito de hoy y el peso de ayer.';
    return switch (state) {
      HandoffStateKind.empty =>
        '$base Estado vacío: "(historial vacío)".',
      HandoffStateKind.error =>
        '$base ERROR: no aplica en catálogo (n/a).',
      _ => '$base Estado feliz: filas de vómito y peso.',
    };
  }

  static String _expenses(HandoffStateKind state) {
    const base =
        'Qué es: gastos compartidos del hogar sin doble conteo. '
        'Partes: título Gastos, moneda, monto, concepto, Guardar gasto, total, nav. '
        'Cómo diseñar: form de dinero; no clínico. Escenario: Ana carga 10 CRC de comida.';
    return switch (state) {
      HandoffStateKind.empty =>
        '$base Estado vacío: moneda sin elegir; mensaje para definir moneda.',
      HandoffStateKind.error =>
        '$base ERROR: intentó guardar sin moneda. '
            'Tarjeta: "Define la moneda del hogar antes de guardar" + Reintentar / Cerrar. '
            'El usuario elige CRC (u otra) y reintenta.',
      _ => '$base Estado feliz: CRC + monto 10.00 + total.',
    };
  }

  static String _services(HandoffStateKind state) {
    const base =
        'Qué es: contactos y citas externas (vet, grooming) — sin marketplace in-app. '
        'Partes: título Servicios, Nombre/Teléfono, Guardar contacto, URL de cita, '
        'Guardar cita / Abrir URL, nav. Cómo diseñar: directorio + enlace externo. '
        'Escenario: Ana guarda Dr. Mora y abre el link de reserva.';
    return switch (state) {
      HandoffStateKind.empty =>
        '$base Estado vacío: sin contactos; campos vacíos.',
      HandoffStateKind.error =>
        '$base ERROR: falta la URL de reserva. '
            'Tarjeta: "No hay URL de reserva — no se puede abrir" + Reintentar / Cerrar. '
            'El usuario pega la URL y reintenta.',
      HandoffStateKind.stub =>
        'Qué es: stub sin marketplace — intento de reserva in-app rechazado. '
            'Partes: título, mensaje "sin marketplace", botón Intentar reserva, tarjeta de error. '
            'Cómo diseñar: dejar claro que Muru NO agenda in-app; solo contactos/URL. '
            'ERROR visible: "Reserva in-app no disponible" + Cerrar.',
      _ => '$base Estado feliz: Dr. Mora + URL de ejemplo.',
    };
  }

  static String _softGate(HandoffStateKind state) {
    const base =
        'Qué es: soft-gate de features de plan (AI / Plus). '
        'Partes: título soft-gate, lista de features, Entrar a AI / Abrir Plus / Sync, nav. '
        'Cómo diseñar: pantalla de permiso/upsell, no un form clínico. '
        'Escenario: Ana toca AI y el plan Free la detiene o la deja pasar.';
    return switch (state) {
      HandoffStateKind.empty =>
        '$base Estado idle: sin intento aún.',
      HandoffStateKind.error =>
        '$base ERROR: soft-gated-ai. '
            'Tarjeta: "AI no está en tu plan — actualiza para continuar" + '
            'Ver planes / Cerrar. El usuario puede ir a planes o cerrar.',
      _ => '$base Estado feliz: entró a AI (plan lo permite).',
    };
  }

  static String _adminLogin(HandoffStateKind state) {
    const base =
        'Qué es: login del admin web de catálogo de planes (ops, inglés OK). '
        'Partes: título admin, Email, Password, Login. '
        'Cómo diseñar: form de autenticación simple de ops.';
    return switch (state) {
      HandoffStateKind.empty =>
        '$base Estado vacío: campos vacíos (logout / listo para escribir).',
      HandoffStateKind.error =>
        '$base ERROR: credenciales inválidas. '
            'Tarjeta: "Login failed — check email or password" + Retry / Dismiss. '
            'El ops corrige y reintenta.',
      _ => '$base Estado feliz: sesión iniciada (ops@muru.local).',
    };
  }

  static String _adminCatalog(HandoffStateKind state) {
    const base =
        'Qué es: editor del catálogo de planes (free/family): flags AI/Plus y cupos. '
        'Partes: tarjetas por tier, switches ai/plusPermissions, maxSeats/maxPets/bytes, Save. '
        'Cómo diseñar: formulario de ops denso pero escaneable por tier.';
    return switch (state) {
      HandoffStateKind.empty =>
        '$base (n/a en captura si aplica).',
      HandoffStateKind.error =>
        '$base ERROR: falló al guardar el tier. '
            'Tarjeta: "Save tier failed — try again" + Retry / Dismiss. '
            'El ops revisa valores y reintenta Save.',
      _ => '$base Estado feliz: free y family editables con valores de ejemplo.',
    };
  }
}
